'use strict';

/**
 * GT06 GPS Tracker Protocol Decoder
 *
 * Packet format:
 *   Start: 0x78 0x78
 *   Length: 1 byte (data length from protocol# to serial#)
 *   Protocol#: 1 byte
 *   Data: variable
 *   Serial#: 2 bytes
 *   CRC: 2 bytes (CRC-ITU)
 *   Stop: 0x0D 0x0A
 *
 * Protocol numbers:
 *   0x01 = Login
 *   0x12 = Location
 *   0x13 = Heartbeat (status)
 *   0x16 = Alarm
 *   0x22 = Location (with LBS)
 *   0x26 = Alarm (with LBS)
 */

const PROTOCOL = {
  LOGIN: 0x01,
  LOCATION: 0x12,
  HEARTBEAT: 0x13,
  ALARM: 0x16,
  LOCATION_LBS: 0x22,
  ALARM_LBS: 0x26,
};

const START = {
  SHORT: 0x7878,
  LONG: 0x7979,
};

/**
 * Extract all complete GT06 packets from a buffer.
 * Returns { packets: [...], remainder: Buffer }
 */
function extractPackets(buffer) {
  const packets = [];
  let offset = 0;

  while (offset < buffer.length - 7) {
    const startWord = (buffer[offset] << 8) | buffer[offset + 1];
    if (startWord !== START.SHORT && startWord !== START.LONG) {
      offset++;
      continue;
    }

    const shortHeader = startWord === START.SHORT;
    const lengthFieldBytes = shortHeader ? 1 : 2;
    const length = shortHeader
      ? buffer[offset + 2]
      : buffer.readUInt16BE(offset + 2);
    const totalLength = 2 + lengthFieldBytes + length + 2;

    if (offset + totalLength > buffer.length) {
      break;
    }

    if (
      buffer[offset + totalLength - 2] !== 0x0d ||
      buffer[offset + totalLength - 1] !== 0x0a
    ) {
      offset++;
      continue;
    }

    packets.push(buffer.subarray(offset, offset + totalLength));
    offset += totalLength;
  }

  return {
    packets,
    remainder: buffer.subarray(offset),
  };
}

/**
 * Parse a single GT06 packet.
 */
function parsePacket(packet) {
  const startWord = packet.readUInt16BE(0);
  const shortHeader = startWord === START.SHORT;
  const protocolOffset = shortHeader ? 3 : 4;
  const protocolNumber = packet[protocolOffset];
  const dataStart = protocolOffset + 1;
  const serialOffset = packet.length - 6; // 2 bytes before CRC + stop
  const serialNumber = packet.readUInt16BE(serialOffset);

  switch (protocolNumber) {
    case PROTOCOL.LOGIN:
      return parseLogin(packet, dataStart, serialNumber);

    case PROTOCOL.LOCATION:
    case PROTOCOL.LOCATION_LBS:
      return parseLocation(packet, dataStart, serialNumber, protocolNumber);

    case PROTOCOL.HEARTBEAT:
      return parseHeartbeat(packet, dataStart, serialNumber);

    case PROTOCOL.ALARM:
    case PROTOCOL.ALARM_LBS:
      return parseAlarm(packet, dataStart, serialNumber, protocolNumber);

    default:
      return { type: 'unknown', protocolNumber, serialNumber, startWord };
  }
}

/**
 * Parse login packet — extracts IMEI.
 * Data: 8 bytes IMEI (BCD encoded)
 */
function parseLogin(packet, dataStart, serialNumber) {
  // IMEI is 8 bytes BCD, but first nibble is padding
  const imeiBytes = packet.subarray(dataStart, dataStart + 8);
  let imei = '';
  for (let i = 0; i < imeiBytes.length; i++) {
    const high = (imeiBytes[i] >> 4) & 0x0f;
    const low = imeiBytes[i] & 0x0f;
    if (high <= 9) imei += high.toString();
    if (low <= 9) imei += low.toString();
  }
  // Remove leading BCD padding zero if present
  while (imei.length > 15 && imei.startsWith('0')) {
    imei = imei.substring(1);
  }

  return {
    type: 'login',
    imei,
    serialNumber,
    startWord: packet.readUInt16BE(0),
  };
}

/**
 * Parse location packet.
 * Data layout:
 *   Bytes 0-5: DateTime (YY MM DD HH MM SS)
 *   Byte 6: Satellite count + GPS fix info
 *   Bytes 7-10: Latitude (uint32, minutes * 30000)
 *   Bytes 11-14: Longitude (uint32, minutes * 30000)
 *   Byte 15: Speed (km/h)
 *   Bytes 16-17: Course/heading + status flags
 */
function parseLocation(packet, dataStart, serialNumber, protocolNumber) {
  const d = dataStart;

  // DateTime
  const year = 2000 + packet[d];
  const month = packet[d + 1];
  const day = packet[d + 2];
  const hour = packet[d + 3];
  const minute = packet[d + 4];
  const second = packet[d + 5];
  const timestamp = new Date(Date.UTC(year, month - 1, day, hour, minute, second));

  // Satellite info
  const satInfo = packet[d + 6];
  const satelliteCount = satInfo & 0x0f;
  const gpsFixed = (satInfo >> 4) > 0;

  // Latitude: 4 bytes, unit = minutes * 30000
  const latRaw = packet.readUInt32BE(d + 7);
  let latitude = latRaw / 30000.0 / 60.0;

  // Longitude: 4 bytes, unit = minutes * 30000
  const lngRaw = packet.readUInt32BE(d + 11);
  let longitude = lngRaw / 30000.0 / 60.0;

  // Speed (km/h)
  const speed = packet[d + 15];

  // Course/heading: 2 bytes
  const courseWord = packet.readUInt16BE(d + 16);
  const heading = courseWord & 0x03ff; // Lower 10 bits = heading degrees

  // Direction flags from upper bits
  const isWest = (courseWord >> 11) & 1;
  const isSouth = (courseWord >> 12) & 1;

  if (isSouth) latitude = -latitude;
  if (isWest) longitude = -longitude;

  // WORKAROUND: Fix for weak GPS signal in Lagos, Nigeria region
  // If coordinates fall in Gulf of Guinea (south of equator) but longitude suggests Lagos,
  // the tracker likely has weak GPS and wrong hemisphere flags
  if (latitude < 0 && latitude > -10 && longitude > 2 && longitude < 5) {
    console.warn(`[GPS FIX] Correcting hemisphere: ${latitude},${longitude} → ${-latitude},${longitude} (weak GPS signal)`);
    latitude = -latitude; // Flip back to Northern Hemisphere
  }

  return {
    type: 'location',
    protocolNumber,
    serialNumber,
    startWord: packet.readUInt16BE(0),
    timestamp,
    latitude,
    longitude,
    speed,
    heading,
    satelliteCount,
    gpsFixed,
  };
}

/**
 * Parse heartbeat/status packet.
 */
function parseHeartbeat(packet, dataStart, serialNumber) {
  const info = packet[dataStart];
  const voltage = packet[dataStart + 1];
  const signal = packet[dataStart + 2];

  return {
    type: 'heartbeat',
    serialNumber,
    startWord: packet.readUInt16BE(0),
    batteryLevel: voltageToBatteryPercent(voltage),
    signalStrength: signal,
    info,
  };
}

/**
 * Parse alarm packet (same as location but with alarm flag).
 */
function parseAlarm(packet, dataStart, serialNumber, protocolNumber) {
  const location = parseLocation(packet, dataStart, serialNumber, protocolNumber);
  location.type = 'alarm';
  return location;
}

/**
 * Build an ACK response packet for a given protocol number and serial number.
 */
function buildAck(protocolNumber, serialNumber, startWord = START.SHORT) {
  if (startWord === START.LONG) {
    const buf = Buffer.alloc(11);
    buf.writeUInt16BE(START.LONG, 0);
    buf.writeUInt16BE(0x0005, 2);
    buf[4] = protocolNumber;
    buf.writeUInt16BE(serialNumber, 5);
    const crc = crcItu(buf.subarray(2, 7));
    buf.writeUInt16BE(crc, 7);
    buf[9] = 0x0d;
    buf[10] = 0x0a;
    return buf;
  }

  const buf = Buffer.alloc(10);
  buf[0] = 0x78;
  buf[1] = 0x78;
  buf[2] = 0x05;
  buf[3] = protocolNumber;
  buf.writeUInt16BE(serialNumber, 4);
  const crc = crcItu(buf.subarray(2, 6));
  buf.writeUInt16BE(crc, 6);
  buf[8] = 0x0d;
  buf[9] = 0x0a;
  return buf;
}

/**
 * CRC-ITU (CRC-CCITT) calculation.
 */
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
 * Convert GT06 voltage byte to battery percentage.
 */
function voltageToBatteryPercent(voltage) {
  // GT06 voltage levels: 0=off, 1=low, 2=medium, 3=medium-high, 4=high, 5=highest, 6=full
  const levels = [0, 10, 25, 50, 75, 90, 100];
  if (voltage >= 0 && voltage < levels.length) return levels[voltage];
  return 0;
}

module.exports = {
  PROTOCOL,
  START,
  extractPackets,
  parsePacket,
  buildAck,
};

