'use strict';

const { FieldValue } = require('firebase-admin/firestore');
const TripSessionManager = require('./trip-session-manager');

/**
 * Location Writer — writes decoded GPS data to Firestore.
 * Now with intelligent trip session management!
 */

class LocationWriter {
  constructor(firestore) {
    this.db = firestore;
    this.tripManager = new TripSessionManager(firestore);
  }

  /**
   * Process a location update from a tracker device.
   * @param {Object} device - { imei, userId, vehicleId }
   * @param {Object} location - Decoded location packet
   */
  async writeLocation(device, location) {
    const { userId, vehicleId, imei } = device;
    const { latitude, longitude, speed, heading, timestamp, satelliteCount, gpsFixed } = location;

    // Log GPS fix status
    const gpsStatus = gpsFixed ? 'FIXED' : 'NOT FIXED';
    console.log(
      `[GPS] ${imei} → Sats: ${satelliteCount || 0} | Status: ${gpsStatus} | Coords: ${latitude.toFixed(6)}, ${longitude.toFixed(6)}`
    );

    // Validate coordinates
    if (!isFinite(latitude) || !isFinite(longitude)) {
      console.warn(`[LOCATION] Invalid coordinates from ${imei}: ${latitude}, ${longitude}`);
      return;
    }

    if (latitude === 0 && longitude === 0) {
      console.warn(`[LOCATION] Zero coordinates from ${imei} — GPS not fixed, skipping`);
      return;
    }

    // Warn if GPS not properly fixed
    if (!gpsFixed || satelliteCount < 4) {
      console.warn(`[LOCATION] Weak GPS signal from ${imei} — ${satelliteCount} satellites, coordinates may be inaccurate`);
    }

    // Use trip session manager for intelligent tracking
    await this.tripManager.processLocation(device, location);

    // Also keep historical record for analytics
    const historyRef = this.db
      .collection('users')
      .doc(userId)
      .collection('vehicle_history');

    try {
      await historyRef.add({
        vehicleId,
        latitude,
        longitude,
        speed,
        heading,
        timestamp: timestamp || new Date(),
        eventType: 'location_update',
      });

      console.log(
        `[LOCATION] ${imei} → ${latitude.toFixed(6)}, ${longitude.toFixed(6)} | ${speed} km/h | ${heading}°`
      );
    } catch (err) {
      console.error(`[LOCATION] History write error for ${imei}:`, err.message);
    }
  }

  /**
   * Process a heartbeat (status) update.
   */
  async writeHeartbeat(device, heartbeat) {
    const { userId, vehicleId, imei } = device;

    try {
      await this.db
        .collection('users')
        .doc(userId)
        .collection('vehicles')
        .doc(vehicleId)
        .update({
          batteryLevel: heartbeat.batteryLevel,
          trackerStatus: 'connected',
          lastTrackerUpdate: FieldValue.serverTimestamp(),
        });

      console.log(`[HEARTBEAT] ${imei} → battery: ${heartbeat.batteryLevel}%`);
    } catch (err) {
      console.error(`[HEARTBEAT] Write error for ${imei}:`, err.message);
    }
  }
}

module.exports = LocationWriter;
