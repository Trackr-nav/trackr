'use strict';

const net = require('net');
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { extractPackets, parsePacket, buildAck, PROTOCOL } = require('./gt06-decoder');
const DeviceManager = require('./device-manager');
const LocationWriter = require('./location-writer');
const HaloAlertService = require('./halo-alert-service');

// --- Configuration ---
// Railway TCP proxy uses RAILWAY_TCP_APPLICATION_PORT; fall back to TCP_PORT or PORT
const TCP_PORT = parseInt(process.env.RAILWAY_TCP_APPLICATION_PORT || process.env.TCP_PORT || process.env.PORT || '6006', 10);

// --- Firebase Init ---
function initFirebase() {
  let credential;

  // Option 1: Base64-encoded service account (Railway / Fly.io secrets)
  if (process.env.FIREBASE_SERVICE_ACCOUNT_BASE64) {
    const json = Buffer.from(process.env.FIREBASE_SERVICE_ACCOUNT_BASE64, 'base64').toString('utf8');
    credential = cert(JSON.parse(json));
  }
  // Option 2: File path (local development)
  else if (process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
    credential = cert(require(require('path').resolve(process.env.FIREBASE_SERVICE_ACCOUNT_PATH)));
  }
  // Option 3: Default credentials (GCP environments)
  else {
    try {
      credential = cert(require('../firebase-service-account.json'));
    } catch {
      console.error('[INIT] No Firebase credentials found. Set FIREBASE_SERVICE_ACCOUNT_BASE64 or FIREBASE_SERVICE_ACCOUNT_PATH');
      process.exit(1);
    }
  }

  initializeApp({
    credential,
    projectId: process.env.FIREBASE_PROJECT_ID || 'trackr-fdd84',
  });

  return getFirestore();
}

// --- Main ---
function main() {
  console.log('[INIT] Starting Trackr GPS Server...');

  const db = initFirebase();
  const deviceManager = new DeviceManager(db);
  const locationWriter = new LocationWriter(db);
  const haloAlertService = new HaloAlertService();

  console.log('[INIT] Firebase connected');

  // Start Halo Alert notification service
  haloAlertService.start();
  console.log('[INIT] Halo Alert service started');

  const server = net.createServer((socket) => {
    const addr = `${socket.remoteAddress}:${socket.remotePort}`;
    console.log(`[TCP] New connection from ${addr}`);

    let buffer = Buffer.alloc(0);

    socket.on('data', async (data) => {
      console.log(`[TCP] Raw data from ${addr}: ${data.toString('hex')} (${data.length} bytes)`);

      // Append to buffer
      buffer = Buffer.concat([buffer, data]);

      // Extract complete packets
      const { packets, remainder } = extractPackets(buffer);
      buffer = remainder;

      if (packets.length === 0 && buffer.length > 0) {
        console.log(`[TCP] No complete packets yet, buffered ${buffer.length} bytes`);
      }

      for (const rawPacket of packets) {
        try {
          const parsed = parsePacket(rawPacket);
          console.log(`[TCP] Parsed packet: type=${parsed.type} proto=0x${(parsed.protocolNumber || 0).toString(16)}`);
          await handlePacket(socket, parsed, deviceManager, locationWriter);
        } catch (err) {
          console.error(`[TCP] Packet parse error from ${addr}:`, err.message);
        }
      }
    });

    socket.on('close', () => {
      console.log(`[TCP] Connection closed: ${addr}`);
      deviceManager.removeSocket(socket);
    });

    socket.on('error', (err) => {
      console.error(`[TCP] Socket error (${addr}):`, err.message);
      deviceManager.removeSocket(socket);
    });

    // TCP keep-alive
    socket.setKeepAlive(true, 60000);

    // Timeout after 5 minutes of inactivity
    socket.setTimeout(300000);
    socket.on('timeout', () => {
      console.log(`[TCP] Timeout: ${addr}`);
      socket.destroy();
    });
  });

  server.listen(TCP_PORT, '0.0.0.0', () => {
    console.log(`[TCP] Listening on port ${TCP_PORT}`);
    console.log('[INIT] Trackr GPS Server ready. Waiting for tracker connections...');
  });

  server.on('error', (err) => {
    console.error('[TCP] Server error:', err.message);
    process.exit(1);
  });

  // Graceful shutdown
  const shutdown = () => {
    console.log('\n[SHUTDOWN] Closing server...');
    haloAlertService.stop();
    server.close(() => {
      console.log('[SHUTDOWN] Server closed');
      process.exit(0);
    });
    // Force close after 5s
    setTimeout(() => process.exit(0), 5000);
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);

  // Log connected device count every 60 seconds
  setInterval(() => {
    const count = deviceManager.connectedCount;
    if (count > 0) {
      console.log(`[STATUS] ${count} device(s) connected`);
    }
  }, 60000);
}

/**
 * Handle a parsed GT06 packet.
 */
async function handlePacket(socket, parsed, deviceManager, locationWriter) {
  switch (parsed.type) {
    case 'login': {
      const device = await deviceManager.authenticate(parsed.imei);
      if (device) {
        deviceManager.registerSocket(socket, device);
        // Send login ACK
        const ack = buildAck(PROTOCOL.LOGIN, parsed.serialNumber, parsed.startWord);
        socket.write(ack);
        console.log(`[LOGIN] IMEI ${parsed.imei} authenticated — ACK sent`);
      } else {
        console.log(`[LOGIN] IMEI ${parsed.imei} rejected — unknown device`);
        socket.destroy();
      }
      break;
    }

    case 'location': {
      const device = deviceManager.getDevice(socket);
      if (!device) {
        console.warn('[LOCATION] Data from unauthenticated socket — ignoring');
        return;
      }
      await locationWriter.writeLocation(device, parsed);
      // Send location ACK
      const ack = buildAck(
        parsed.protocolNumber,
        parsed.serialNumber,
        parsed.startWord
      );
      socket.write(ack);
      break;
    }

    case 'heartbeat': {
      const device = deviceManager.getDevice(socket);
      if (!device) return;
      await locationWriter.writeHeartbeat(device, parsed);
      // Send heartbeat ACK
      const ack = buildAck(
        PROTOCOL.HEARTBEAT,
        parsed.serialNumber,
        parsed.startWord
      );
      socket.write(ack);
      break;
    }

    case 'alarm': {
      const device = deviceManager.getDevice(socket);
      if (!device) return;
      // Alarms are location updates with alarm flag — write location
      await locationWriter.writeLocation(device, parsed);
      const ack = buildAck(
        parsed.protocolNumber,
        parsed.serialNumber,
        parsed.startWord
      );
      socket.write(ack);
      console.log(`[ALARM] ${device.imei} triggered alarm at ${parsed.latitude}, ${parsed.longitude}`);
      break;
    }

    default:
      console.log(`[TCP] Unknown packet type: ${parsed.type} (protocol 0x${parsed.protocolNumber?.toString(16)})`);
  }
}

main();
