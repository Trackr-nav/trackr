'use strict';

/**
 * GT06 Tracker Simulator
 *
 * Simulates a GT06 GPS tracker device connecting to the TCP server.
 * Sends login packet, then periodic location updates with randomized movement.
 *
 * Usage:
 *   node test/simulator.js [IMEI] [HOST] [PORT]
 *
 * Defaults:
 *   IMEI:  123456789012345
 *   HOST:  localhost
 *   PORT:  6006
 */

const net = require('net');

const IMEI = process.argv[2] || '123456789012345';
const HOST = process.argv[3] || 'localhost';
const PORT = parseInt(process.argv[4] || '6006', 10);

// Starting position: Lagos, Nigeria
let latitude = 6.5244;
let longitude = 3.3792;
let speed = 0;
let heading = 0;
let serialCounter = 1;

// Movement simulation
const SEND_INTERVAL_MS = 10000; // 10 seconds between location updates

function crcItu(data) {
  let crc = 0xffff;
  for (let i = 0; i < data.length; i++) {
    crc ^= data[i] << 8;
    for (let j = 0; j < 8; j++) {
      if (crc & 0x8000) {
        crc = (crc << 1) ^ 0x1021;
      } else {
        crc = crc << 1;
      }
      crc &= 0xffff;
    }
  }
  return crc;
}

/**
 * Build a GT06 login packet.
 */
function buildLoginPacket(imei) {
  // IMEI to BCD: pad with leading 0 to make 16 digits, then BCD encode
  const padded = '0' + imei;
  const imeiBcd = Buffer.alloc(8);
  for (let i = 0; i < 8; i++) {
    const high = parseInt(padded[i * 2], 10);
    const low = parseInt(padded[i * 2 + 1], 10);
    imeiBcd[i] = (high << 4) | low;
  }

  const serial = serialCounter++;

  // GT06 login packet layout:
  // [0-1]  start:   0x78 0x78
  // [2]    length:  protocol(1) + imei(8) + serial(2) + crc(2) = 13
  // [3]    proto:   0x01
  // [4-11] imei:    8 bytes BCD
  // [12-13] serial: 2 bytes
  // [14-15] crc:    2 bytes (over bytes [2..13])
  // [16-17] stop:   0x0D 0x0A
  const packet = Buffer.alloc(18);
  packet[0] = 0x78;
  packet[1] = 0x78;
  packet[2] = 0x0d; // length = 13
  packet[3] = 0x01; // LOGIN protocol
  imeiBcd.copy(packet, 4);
  packet.writeUInt16BE(serial, 12);
  const crc = crcItu(packet.subarray(2, 14));
  packet.writeUInt16BE(crc, 14);
  packet[16] = 0x0d;
  packet[17] = 0x0a;

  return packet;
}

/**
 * Build a GT06 location packet.
 */
function buildLocationPacket(lat, lng, spd, hdg) {
  const now = new Date();

  // Determine hemisphere flags
  const isSouth = lat < 0 ? 1 : 0;
  const isWest = lng < 0 ? 1 : 0;
  const absLat = Math.abs(lat);
  const absLng = Math.abs(lng);

  // Convert to GT06 format: degrees * 60 * 30000 (minutes * 30000)
  const latRaw = Math.round(absLat * 60 * 30000);
  const lngRaw = Math.round(absLng * 60 * 30000);

  // Course word: heading (lower 10 bits) + flags
  const courseWord = (hdg & 0x03ff) | (isWest << 11) | (isSouth << 12) | (1 << 13); // bit 13 = GPS positioned

  const serial = serialCounter++;

  // Data: datetime(6) + satInfo(1) + lat(4) + lng(4) + speed(1) + course(2) = 18 bytes
  const dataLen = 18;
  const length = 1 + dataLen + 2; // protocol(1) + data + serial(2)

  const packet = Buffer.alloc(length + 5);
  packet[0] = 0x78;
  packet[1] = 0x78;
  packet[2] = length;
  packet[3] = 0x12; // LOCATION protocol

  // DateTime
  const d = 4;
  packet[d] = now.getUTCFullYear() - 2000;
  packet[d + 1] = now.getUTCMonth() + 1;
  packet[d + 2] = now.getUTCDate();
  packet[d + 3] = now.getUTCHours();
  packet[d + 4] = now.getUTCMinutes();
  packet[d + 5] = now.getUTCSeconds();

  // Satellite info (e.g., 8 satellites, GPS fixed)
  packet[d + 6] = 0x88; // High nibble > 0 = fixed, low nibble = sat count

  // Latitude & Longitude
  packet.writeUInt32BE(latRaw, d + 7);
  packet.writeUInt32BE(lngRaw, d + 11);

  // Speed
  packet[d + 15] = Math.min(Math.round(spd), 255);

  // Course
  packet.writeUInt16BE(courseWord, d + 16);

  // Serial
  const serialOffset = d + dataLen;
  packet.writeUInt16BE(serial, serialOffset);

  // CRC
  const crc = crcItu(packet.subarray(2, serialOffset + 2));
  packet.writeUInt16BE(crc, serialOffset + 2);

  // Stop bits
  packet[serialOffset + 4] = 0x0d;
  packet[serialOffset + 5] = 0x0a;

  return packet;
}

/**
 * Simulate random vehicle movement.
 */
function moveVehicle() {
  // Randomly change heading
  heading = (heading + (Math.random() * 30 - 15) + 360) % 360;

  // Randomly change speed (0-80 km/h)
  speed = Math.max(0, Math.min(80, speed + (Math.random() * 20 - 8)));

  // Move based on speed and heading
  const distKm = (speed / 3600) * (SEND_INTERVAL_MS / 1000); // distance in km
  const bearingRad = (heading * Math.PI) / 180;

  latitude += (distKm / 111.32) * Math.cos(bearingRad);
  longitude += (distKm / (111.32 * Math.cos((latitude * Math.PI) / 180))) * Math.sin(bearingRad);
}

// --- Main ---
console.log(`[SIM] Connecting to ${HOST}:${PORT} with IMEI: ${IMEI}`);

const client = new net.Socket();

client.connect(PORT, HOST, () => {
  console.log('[SIM] Connected. Sending login...');

  const loginPacket = buildLoginPacket(IMEI);
  console.log(`[SIM] Login packet: ${loginPacket.toString('hex')}`);
  client.write(loginPacket);

  // Wait for login ACK, then start sending locations
  setTimeout(() => {
    console.log(`[SIM] Starting location updates every ${SEND_INTERVAL_MS / 1000}s`);
    speed = 30; // Start moving

    const interval = setInterval(() => {
      moveVehicle();
      const locPacket = buildLocationPacket(latitude, longitude, speed, heading);
      client.write(locPacket);
      console.log(
        `[SIM] Sent: ${latitude.toFixed(6)}, ${longitude.toFixed(6)} | ${speed.toFixed(0)} km/h | ${heading.toFixed(0)}°`
      );
    }, SEND_INTERVAL_MS);

    client.on('close', () => {
      clearInterval(interval);
      console.log('[SIM] Disconnected');
      process.exit(0);
    });
  }, 2000);
});

client.on('data', (data) => {
  console.log(`[SIM] Received ACK: ${data.toString('hex')}`);
});

client.on('error', (err) => {
  console.error(`[SIM] Connection error: ${err.message}`);
  process.exit(1);
});
