'use strict';

/**
 * Device Manager — authenticates tracker devices via IMEI lookup in Firestore.
 * Manages the mapping between TCP sockets and authenticated device IMEIs.
 */

class DeviceManager {
  constructor(firestore) {
    this.db = firestore;
    // socket → { imei, userId, vehicleId }
    this.connections = new Map();
  }

  /**
   * Authenticate a device by IMEI.
   * Looks up the IMEI in the Firestore `devices` collection.
   * Returns the device document data if found, null if unknown.
   */
  async authenticate(imei) {
    try {
      const doc = await this.db.collection('devices').doc(imei).get();

      if (!doc.exists) {
        console.log(`[DEVICE] Unknown IMEI: ${imei} — rejecting`);
        return null;
      }

      const data = doc.data();

      // Update device status and last seen
      await doc.ref.update({
        status: 'active',
        lastSeen: new Date(),
      });

      console.log(`[DEVICE] Authenticated IMEI: ${imei} → user:${data.userId} vehicle:${data.vehicleId}`);
      return {
        imei,
        userId: data.userId,
        vehicleId: data.vehicleId,
      };
    } catch (err) {
      console.error(`[DEVICE] Auth error for IMEI ${imei}:`, err.message);
      return null;
    }
  }

  /**
   * Register a socket as an authenticated connection.
   */
  registerSocket(socket, deviceInfo) {
    this.connections.set(socket, deviceInfo);
  }

  /**
   * Get device info for a socket.
   */
  getDevice(socket) {
    return this.connections.get(socket) || null;
  }

  /**
   * Remove socket from connections (on disconnect).
   * Also updates tracker status to 'disconnected' in Firestore.
   */
  async removeSocket(socket) {
    const device = this.connections.get(socket);
    if (device) {
      this.connections.delete(socket);

      try {
        // Mark device as inactive
        await this.db.collection('devices').doc(device.imei).update({
          status: 'inactive',
          lastSeen: new Date(),
        });

        // Update vehicle tracker status
        await this.db
          .collection('users')
          .doc(device.userId)
          .collection('vehicles')
          .doc(device.vehicleId)
          .update({ trackerStatus: 'disconnected' });

        console.log(`[DEVICE] Disconnected IMEI: ${device.imei}`);
      } catch (err) {
        console.error(`[DEVICE] Cleanup error for ${device.imei}:`, err.message);
      }
    }
  }

  /**
   * Get count of currently connected devices.
   */
  get connectedCount() {
    return this.connections.size;
  }
}

module.exports = DeviceManager;
