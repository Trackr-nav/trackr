'use strict';

const { FieldValue } = require('firebase-admin/firestore');

/**
 * Statuses the tracker is NOT allowed to overwrite on location pings.
 * These are set by humans (owner action, theft report, recovery, etc.)
 * and must win over tracker-derived "moving"/"Parked" state.
 */
const STICKY_STATUSES = new Set([
  'stolen',
  'alert',
  'recovered',
  'maintenance',
  'inactive',
  'for_sale',
  'sold',
]);

/**
 * Returns true if `current` is a sticky/human-controlled status and the
 * tracker should leave it alone.
 */
function isStickyStatus(current) {
  if (!current) return false;
  return STICKY_STATUSES.has(String(current).toLowerCase());
}

/**
 * Trip Session Manager
 *
 * Intelligently manages trip sessions similar to Uber, Lyft, and premium tracker apps.
 *
 * Features:
 * - Auto-detects trip start (vehicle starts moving)
 * - Auto-detects trip end (vehicle parked for >3 minutes)
 * - Clears old route when new trip starts
 * - Only shows current active trip on map
 * - Stores completed trips in history
 * - Handles GPS sampling at any frequency (real-time or 10 seconds)
 */
class TripSessionManager {
  constructor(firestore) {
    this.db = firestore;
    // Track active sessions per vehicle
    this.activeSessions = new Map(); // vehicleId -> sessionData
  }

  /**
   * Process a location update and manage trip sessions
   */
  async processLocation(device, location) {
    const { userId, vehicleId, imei } = device;
    const { latitude, longitude, speed, heading, timestamp } = location;

    const vehicleKey = `${userId}:${vehicleId}`;
    const currentSession = this.activeSessions.get(vehicleKey);

    // Determine if vehicle is moving (>5 km/h to avoid GPS drift)
    const isMoving = speed > 5;

    if (isMoving) {
      // Vehicle is moving
      if (!currentSession) {
        // Start new trip session
        await this.startTripSession(device, location);
      } else {
        // Continue existing trip
        await this.updateTripSession(device, location, currentSession);
      }
    } else {
      // Vehicle is stationary
      if (currentSession) {
        // Check if parked long enough to end trip (3 minutes)
        const parkingDuration = Date.now() - currentSession.lastMovingTime;
        const TRIP_END_THRESHOLD = 3 * 60 * 1000; // 3 minutes

        if (parkingDuration > TRIP_END_THRESHOLD) {
          // End trip session
          await this.endTripSession(device, location, currentSession);
        } else {
          // Still within parking grace period, continue updating
          await this.updateTripSession(device, location, currentSession);
        }
      } else {
        // Vehicle parked, no active trip - just update status
        await this.updateParkedStatus(device, location);
      }
    }
  }

  /**
   * Start a new trip session
   */
  async startTripSession(device, location) {
    const { userId, vehicleId, imei } = device;
    const { latitude, longitude, speed, heading, timestamp } = location;

    console.log(`[TRIP] 🚗 Starting new trip for ${imei}`);

    const sessionId = `trip_${Date.now()}_${vehicleId}`;
    const vehicleKey = `${userId}:${vehicleId}`;

    const sessionData = {
      sessionId,
      startTime: timestamp || new Date(),
      startLocation: { latitude, longitude },
      lastMovingTime: Date.now(),
      totalDistance: 0,
      maxSpeed: speed,
      points: [],
    };

    this.activeSessions.set(vehicleKey, sessionData);

    const vehicleRef = this.db
      .collection('users')
      .doc(userId)
      .collection('vehicles')
      .doc(vehicleId);

    try {
      // Check current status — don't overwrite stolen/recovered/etc.
      const currentDoc = await vehicleRef.get();
      const currentStatus = currentDoc.exists ? currentDoc.data().status : null;
      const sticky = isStickyStatus(currentStatus);

      const batch = this.db.batch();

      // Update vehicle with new session
      const vehicleUpdate = {
        latitude,
        longitude,
        currentSpeed: speed,
        heading,
        trackerStatus: 'connected',
        lastUpdated: FieldValue.serverTimestamp(),
        lastTrackerUpdate: FieldValue.serverTimestamp(),
        // Clear old route - new trip starting!
        currentTripId: sessionId,
        currentTripStartTime: timestamp || new Date(),
      };
      if (!sticky) {
        vehicleUpdate.status = 'moving';
      }
      batch.update(vehicleRef, vehicleUpdate);

      // Mirror public location (and status when not sticky) to public_vehicles
      const publicRef = this.db.collection('public_vehicles').doc(vehicleId);
      const publicUpdate = {
        lastKnownLocation: new (require('firebase-admin/firestore').GeoPoint)(latitude, longitude),
        updatedAt: FieldValue.serverTimestamp(),
      };
      if (!sticky) {
        publicUpdate.status = 'active';
      }
      batch.set(publicRef, publicUpdate, { merge: true });

      // Create first point in current route (this clears old route visually)
      const currentRouteRef = this.db
        .collection('users')
        .doc(userId)
        .collection('current_route');

      // Delete old route points first
      const oldPoints = await currentRouteRef.limit(500).get();
      oldPoints.docs.forEach(doc => {
        batch.delete(doc.ref);
      });

      // Add first point of new trip
      batch.create(currentRouteRef.doc(), {
        vehicleId,
        tripId: sessionId,
        latitude,
        longitude,
        speed,
        heading,
        timestamp: timestamp || new Date(),
        sequenceNumber: 0,
      });

      await batch.commit();

      console.log(`[TRIP] ✅ Trip ${sessionId} started`);
    } catch (err) {
      console.error(`[TRIP] Error starting session for ${imei}:`, err.message);
    }
  }

  /**
   * Update an ongoing trip session
   */
  async updateTripSession(device, location, sessionData) {
    const { userId, vehicleId, imei } = device;
    const { latitude, longitude, speed, heading, timestamp } = location;
    const { sessionId, points, totalDistance, maxSpeed } = sessionData;

    const vehicleKey = `${userId}:${vehicleId}`;
    const isMoving = speed > 5;

    // Update session tracking
    if (isMoving) {
      sessionData.lastMovingTime = Date.now();
    }

    // Calculate distance from last point
    let distanceDelta = 0;
    if (points.length > 0) {
      const lastPoint = points[points.length - 1];
      distanceDelta = this.calculateDistance(
        lastPoint.latitude,
        lastPoint.longitude,
        latitude,
        longitude
      );
    }

    sessionData.totalDistance += distanceDelta;
    sessionData.maxSpeed = Math.max(maxSpeed, speed);
    sessionData.points.push({ latitude, longitude, speed, timestamp });

    this.activeSessions.set(vehicleKey, sessionData);

    const vehicleRef = this.db
      .collection('users')
      .doc(userId)
      .collection('vehicles')
      .doc(vehicleId);

    const currentRouteRef = this.db
      .collection('users')
      .doc(userId)
      .collection('current_route');

    try {
      // Check current status — don't overwrite stolen/recovered/etc.
      const currentDoc = await vehicleRef.get();
      const currentStatus = currentDoc.exists ? currentDoc.data().status : null;
      const sticky = isStickyStatus(currentStatus);

      const batch = this.db.batch();

      // Update vehicle status
      const vehicleUpdate = {
        latitude,
        longitude,
        currentSpeed: speed,
        heading,
        trackerStatus: 'connected',
        lastUpdated: FieldValue.serverTimestamp(),
        lastTrackerUpdate: FieldValue.serverTimestamp(),
        currentTripDistance: sessionData.totalDistance,
      };
      if (!sticky) {
        vehicleUpdate.status = isMoving ? 'moving' : 'Parked';
      }
      batch.update(vehicleRef, vehicleUpdate);

      // Mirror to public_vehicles so cross-device and public search stay in sync.
      const publicRef = this.db.collection('public_vehicles').doc(vehicleId);
      const publicUpdate = {
        lastKnownLocation: new (require('firebase-admin/firestore').GeoPoint)(latitude, longitude),
        updatedAt: FieldValue.serverTimestamp(),
      };
      if (!sticky) {
        publicUpdate.status = isMoving ? 'moving' : 'active';
      }
      batch.set(publicRef, publicUpdate, { merge: true });

      // Add point to current route
      batch.create(currentRouteRef.doc(), {
        vehicleId,
        tripId: sessionId,
        latitude,
        longitude,
        speed,
        heading,
        timestamp: timestamp || new Date(),
        sequenceNumber: points.length,
      });

      await batch.commit();

      // console.log(`[TRIP] 📍 Updated trip ${sessionId} - ${speed} km/h`);
    } catch (err) {
      console.error(`[TRIP] Error updating session for ${imei}:`, err.message);
    }
  }

  /**
   * End a trip session (parked for 3+ minutes)
   */
  async endTripSession(device, location, sessionData) {
    const { userId, vehicleId, imei } = device;
    const { latitude, longitude, speed, heading, timestamp } = location;
    const { sessionId, startTime, startLocation, totalDistance, maxSpeed, points } = sessionData;

    const vehicleKey = `${userId}:${vehicleId}`;

    console.log(`[TRIP] 🏁 Ending trip ${sessionId} for ${imei} - ${totalDistance.toFixed(2)}km`);

    const vehicleRef = this.db
      .collection('users')
      .doc(userId)
      .collection('vehicles')
      .doc(vehicleId);

    const tripHistoryRef = this.db
      .collection('users')
      .doc(userId)
      .collection('trip_history');

    const currentRouteRef = this.db
      .collection('users')
      .doc(userId)
      .collection('current_route');

    try {
      // Check current status — don't overwrite stolen/recovered/etc.
      const currentDoc = await vehicleRef.get();
      const currentStatus = currentDoc.exists ? currentDoc.data().status : null;
      const sticky = isStickyStatus(currentStatus);

      const batch = this.db.batch();

      // Update vehicle - mark as parked, clear current trip
      const vehicleUpdate = {
        latitude,
        longitude,
        currentSpeed: 0,
        heading,
        trackerStatus: 'connected',
        lastUpdated: FieldValue.serverTimestamp(),
        lastTrackerUpdate: FieldValue.serverTimestamp(),
        currentTripId: null,
        currentTripDistance: 0,
      };
      if (!sticky) {
        vehicleUpdate.status = 'Parked';
      }
      batch.update(vehicleRef, vehicleUpdate);

      // Mirror to public_vehicles.
      const publicRef = this.db.collection('public_vehicles').doc(vehicleId);
      const publicUpdate = {
        lastKnownLocation: new (require('firebase-admin/firestore').GeoPoint)(latitude, longitude),
        updatedAt: FieldValue.serverTimestamp(),
      };
      if (!sticky) {
        publicUpdate.status = 'active';
      }
      batch.set(publicRef, publicUpdate, { merge: true });

      // Save completed trip to history
      batch.create(tripHistoryRef.doc(sessionId), {
        tripId: sessionId,
        vehicleId,
        startTime,
        endTime: timestamp || new Date(),
        startLocation,
        endLocation: { latitude, longitude },
        totalDistance,
        maxSpeed,
        averageSpeed: points.length > 0 ? points.reduce((sum, p) => sum + p.speed, 0) / points.length : 0,
        duration: ((timestamp || new Date()) - startTime) / 1000, // seconds
        pointCount: points.length,
      });

      // Clear current route (will be empty on next map load)
      const routePoints = await currentRouteRef.where('tripId', '==', sessionId).limit(500).get();
      routePoints.docs.forEach(doc => {
        batch.delete(doc.ref);
      });

      await batch.commit();

      // Remove from active sessions
      this.activeSessions.delete(vehicleKey);

      console.log(`[TRIP] ✅ Trip ${sessionId} completed and saved to history`);
    } catch (err) {
      console.error(`[TRIP] Error ending session for ${imei}:`, err.message);
    }
  }

  /**
   * Update parked status (no active trip)
   */
  async updateParkedStatus(device, location) {
    const { userId, vehicleId } = device;
    const { latitude, longitude, heading, timestamp } = location;

    try {
      const vehicleRef = this.db
        .collection('users')
        .doc(userId)
        .collection('vehicles')
        .doc(vehicleId);

      // Check current status — don't overwrite stolen/recovered/etc.
      const currentDoc = await vehicleRef.get();
      const currentStatus = currentDoc.exists ? currentDoc.data().status : null;
      const sticky = isStickyStatus(currentStatus);

      const vehicleUpdate = {
        latitude,
        longitude,
        currentSpeed: 0,
        heading,
        trackerStatus: 'connected',
        lastUpdated: FieldValue.serverTimestamp(),
        lastTrackerUpdate: FieldValue.serverTimestamp(),
      };
      if (!sticky) {
        vehicleUpdate.status = 'Parked';
      }
      await vehicleRef.update(vehicleUpdate);

      // Mirror location to public_vehicles (important for stolen vehicles
      // so the map + halo alerts show the latest known spot).
      const publicUpdate = {
        lastKnownLocation: new (require('firebase-admin/firestore').GeoPoint)(latitude, longitude),
        updatedAt: FieldValue.serverTimestamp(),
      };
      if (!sticky) {
        publicUpdate.status = 'active';
      }
      await this.db
        .collection('public_vehicles')
        .doc(vehicleId)
        .set(publicUpdate, { merge: true });
    } catch (err) {
      console.error(`[TRIP] Error updating parked status:`, err.message);
    }
  }

  /**
   * Calculate distance between two coordinates (Haversine formula)
   * Returns distance in kilometers
   */
  calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371; // Earth radius in km
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;

    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * Math.PI / 180) *
      Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  /**
   * Get active session for a vehicle
   */
  getActiveSession(userId, vehicleId) {
    return this.activeSessions.get(`${userId}:${vehicleId}`);
  }
}

module.exports = TripSessionManager;
