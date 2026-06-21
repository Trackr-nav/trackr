'use strict';

const { getMessaging } = require('firebase-admin/messaging');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

/**
 * Halo Alert Notification Service
 *
 * Polls Firestore for new unprocessed alerts and sends FCM push notifications
 * to vehicle owners when their stolen vehicle is spotted.
 *
 * This runs on Railway server to enable notifications even when the app is fully closed.
 */
class HaloAlertService {
  constructor() {
    this.db = getFirestore();
    this.messaging = getMessaging();
    this.isRunning = false;
    this.pollInterval = null;
    this.lastCheckTime = new Date();
  }

  /**
   * Start polling for new alerts
   */
  start() {
    if (this.isRunning) {
      console.log('[HALO] Alert service already running');
      return;
    }

    this.isRunning = true;
    this.lastCheckTime = new Date();
    console.log('[HALO] Starting Halo Alert notification service...');

    // Poll every 10 seconds
    this.pollInterval = setInterval(() => {
      this.checkForNewAlerts();
    }, 10000);

    // Also check immediately
    this.checkForNewAlerts();

    console.log('[HALO] Alert service started (polling every 10s)');
  }

  /**
   * Stop polling for alerts
   */
  stop() {
    if (this.pollInterval) {
      clearInterval(this.pollInterval);
      this.pollInterval = null;
    }
    this.isRunning = false;
    console.log('[HALO] Alert service stopped');
  }

  /**
   * Check for new unprocessed alerts in Firestore
   */
  async checkForNewAlerts() {
    try {
      // Query all alerts that are:
      // 1. Not yet processed
      // 2. Created in the last 30 seconds (avoid processing old alerts on startup)
      const cutoffTime = new Date(Date.now() - 30000);

      const snapshot = await this.db
        .collectionGroup('alerts')
        .where('processed', '==', false)
        .where('timestamp', '>', cutoffTime)
        .limit(50)
        .get();

      if (snapshot.empty) {
        // No new alerts
        return;
      }

      console.log(`[HALO] Found ${snapshot.size} unprocessed alert(s)`);

      for (const doc of snapshot.docs) {
        await this.processAlert(doc);
      }
    } catch (error) {
      console.error('[HALO] Error checking for alerts:', error.message);
    }
  }

  /**
   * Process a single alert and send notification
   */
  async processAlert(alertDoc) {
    try {
      const alert = alertDoc.data();
      const alertType = alert.type;

      // Extract user ID from path: users/{userId}/alerts/{alertId}
      const pathParts = alertDoc.ref.path.split('/');
      const userId = pathParts[1];

      console.log(`[HALO] Processing ${alertType} alert for user ${userId}`);

      // Get user's FCM token
      const tokenDoc = await this.db
        .collection('fcm_tokens')
        .doc(userId)
        .get();

      if (!tokenDoc.exists) {
        console.log(`[HALO] No FCM token found for user ${userId} - skipping`);
        // Mark as processed anyway to avoid retry loops
        await alertDoc.ref.update({ processed: true });
        return;
      }

      const fcmToken = tokenDoc.data().token;

      // Send notification based on alert type
      if (alertType === 'sighting') {
        await this.sendSightingNotification(fcmToken, alert);
      } else if (alertType === 'halo_alert') {
        await this.sendHaloAlertNotification(fcmToken, alert);
      }

      // Mark alert as processed
      await alertDoc.ref.update({
        processed: true,
        processedAt: FieldValue.serverTimestamp()
      });

      console.log(`[HALO] ✅ Notification sent to user ${userId}`);
    } catch (error) {
      console.error('[HALO] Error processing alert:', error.message);

      // If token is invalid, mark as processed to avoid retry loops
      if (error.code === 'messaging/invalid-registration-token' ||
          error.code === 'messaging/registration-token-not-registered') {
        await alertDoc.ref.update({
          processed: true,
          error: 'Invalid FCM token'
        });
      }
    }
  }

  /**
   * Send notification for stolen vehicle sighting (to vehicle owner)
   */
  async sendSightingNotification(fcmToken, alert) {
    const message = {
      token: fcmToken,
      notification: {
        title: '🚨 Your Stolen Vehicle Was Spotted!',
        body: `${alert.licensePlate || 'Vehicle'} • ${alert.make || ''} ${alert.model || ''} detected by community member`
      },
      data: {
        type: 'sighting',
        vehicleId: alert.vehicleId || '',
        licensePlate: alert.licensePlate || '',
        make: alert.make || '',
        model: alert.model || '',
        alertId: alert.vehicleId || ''
      },
      android: {
        priority: 'high',
        notification: {
          sound: 'default',
          channelId: 'halo_alerts',
          color: '#FFB300', // Halo gold
          priority: 'high',
          defaultSound: true,
          defaultVibrateTimings: true
        }
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
            contentAvailable: true,
            category: 'HALO_ALERT'
          }
        }
      }
    };

    const response = await this.messaging.send(message);
    console.log(`[HALO] Sighting notification sent:`, response);
    return response;
  }

  /**
   * Send Halo Alert notification (proximity alert to witness)
   */
  async sendHaloAlertNotification(fcmToken, alert) {
    const distance = Math.round(alert.distance || 0);

    const message = {
      token: fcmToken,
      notification: {
        title: '⚠️ HALO ALERT • STOLEN VEHICLE NEARBY',
        body: `${alert.licensePlate || 'Vehicle'} • ${alert.make || ''} ${alert.model || ''} • ${distance}m away`
      },
      data: {
        type: 'halo_alert',
        vehicleId: alert.vehicleId || '',
        vin: alert.vin || '',
        licensePlate: alert.licensePlate || '',
        make: alert.make || '',
        model: alert.model || '',
        color: alert.color || '',
        distance: distance.toString()
      },
      android: {
        priority: 'high',
        notification: {
          sound: 'default',
          channelId: 'halo_alerts',
          color: '#FFB300', // Halo gold
          priority: 'high',
          defaultSound: true,
          defaultVibrateTimings: true
        }
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
            contentAvailable: true,
            category: 'HALO_ALERT'
          }
        }
      }
    };

    const response = await this.messaging.send(message);
    console.log(`[HALO] Proximity alert sent:`, response);
    return response;
  }
}

module.exports = HaloAlertService;
