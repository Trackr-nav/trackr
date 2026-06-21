const functions = require('firebase-functions');
const admin = require('firebase-admin');
const geohash = require('ngeohash');

admin.initializeApp();

// ── STOLEN VEHICLE REPORT ──────────────────────────────────────────────────
exports.onVehicleStolen = functions.firestore
  .document('users/{userId}/vehicles/{vehicleId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    const { userId, vehicleId } = context.params;

    if (before.status !== 'stolen' && after.status === 'stolen') {
      console.log(`Vehicle ${vehicleId} marked stolen by user ${userId}`);
      const lat = after.latitude || 0;
      const lng = after.longitude || 0;

      await admin.firestore()
        .collection('stolen_vehicles')
        .doc(vehicleId)
        .set({
          vehicleId,
          ownerId: userId,
          vin: after.vin || '',
          licensePlate: after.licensePlate || '',
          make: after.make || '',
          model: after.model || '',
          year: after.year || 0,
          color: after.color || '',
          lastSeenLocation: new admin.firestore.GeoPoint(lat, lng),
          geohash: geohash.encode(lat, lng, 9),
          photoURL: after.frontPhotoURL || after.photoURL || '',
          frontPhotoURL: after.frontPhotoURL || after.photoURL || '',
          backPhotoURL: after.backPhotoURL || '',
          reportedDate: admin.firestore.FieldValue.serverTimestamp(),
          status: 'active',
          description: 'Reported stolen by owner',
          contactInfo: after.ownerContact || '',
        });

      const ownerTokenDoc = await admin.firestore().doc(`fcm_tokens/${userId}`).get();
      if (ownerTokenDoc.exists && ownerTokenDoc.data().token) {
        await admin.messaging().send({
          token: ownerTokenDoc.data().token,
          notification: {
            title: 'Flare Alert activated',
            body: `${after.licensePlate} • The Trackr network is now watching for your ${after.make} ${after.model}`,
          },
          data: { type: 'theft_confirmed', vehicleId },
          android: {
            priority: 'high',
            notification: { channelId: 'flare_alerts', color: '#FF2D6E', sound: 'default' },
          },
        });
      }
    }

    if (before.status === 'stolen' && after.status !== 'stolen') {
      await admin.firestore()
        .collection('stolen_vehicles')
        .doc(vehicleId)
        .update({
          status: 'recovered',
          recoveredDate: admin.firestore.FieldValue.serverTimestamp(),
        })
        .catch((e) => console.error('Failed to mark recovered:', e));
    }
  });

// ── PROXIMITY CHECK (backup to client-side) ────────────────────────────────
exports.checkProximityAlerts = functions.firestore
  .document('user_locations/{userId}')
  .onWrite(async (change, context) => {
    const { userId } = context.params;
    if (!change.after.exists) return null;

    const { lat: userLat, lng: userLng } = change.after.data();
    if (!userLat || !userLng) return null;

    const stolenSnap = await admin.firestore()
      .collection('stolen_vehicles')
      .where('status', '==', 'active')
      .get();

    for (const doc of stolenSnap.docs) {
      const v = doc.data();
      if (!v.lastSeenLocation) continue;
      const dist = getDistance(userLat, userLng,
        v.lastSeenLocation.latitude, v.lastSeenLocation.longitude);

      if (dist > 500) continue; // Flare tier only in backup check

      const tokenDoc = await admin.firestore().doc(`fcm_tokens/${userId}`).get();
      if (!tokenDoc.exists) continue;

      const distLabel = `${Math.round(dist)}m`;
      await admin.messaging().send({
        token: tokenDoc.data().token,
        notification: {
          title: 'Flare Alert — Stolen vehicle nearby',
          body: `${v.licensePlate} • ${v.make} ${v.model} • ${distLabel} away`,
        },
        data: {
          type: 'flare_alert', vehicleId: doc.id,
          distance: dist.toFixed(0),
          licensePlate: v.licensePlate || '',
          make: v.make || '', model: v.model || '',
        },
        android: {
          priority: 'high',
          notification: { channelId: 'flare_alerts', color: '#FF2D6E', sound: 'default' },
        },
        apns: { payload: { aps: { sound: 'default', badge: 1, contentAvailable: true } } },
      });

      await admin.firestore()
        .collection('users').doc(userId).collection('alerts').add({
          type: 'flare_alert',
          vehicleId: doc.id,
          vin: v.vin || '',
          licensePlate: v.licensePlate || '',
          make: v.make || '', model: v.model || '',
          year: v.year || 0, color: v.color || '',
          distance: dist,
          lastSeenLocation: v.lastSeenLocation,
          severity: 'critical',
          title: 'Stolen Vehicle Nearby',
          message: `${v.licensePlate} • ${v.make} ${v.model}`,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          isRead: false,
        });
    }
    return null;
  });

// ── SIGHTING REPORTED ──────────────────────────────────────────────────────
// Flutter writes to stolen_vehicles/{vehicleId}/sightings/{auto}
exports.onSightingReported = functions.firestore
  .document('stolen_vehicles/{vehicleId}/sightings/{sightingId}')
  .onCreate(async (snap, context) => {
    const { vehicleId, sightingId } = context.params;
    const sighting = snap.data();
    console.log(`New sighting for vehicle ${vehicleId}`);

    const vehicleRef = admin.firestore().doc(`stolen_vehicles/${vehicleId}`);
    const vehicleDoc = await vehicleRef.get();
    if (!vehicleDoc.exists) {
      console.error(`Stolen vehicle ${vehicleId} not found`);
      return null;
    }

    const vehicle = vehicleDoc.data();
    const ownerId = vehicle.ownerId;

    // Update vehicle's lastSeenLocation so onVehicleLocationUpdate re-broadcasts
    if (sighting.location) {
      await vehicleRef.update({
        lastSeenLocation: sighting.location,
        geohash: geohash.encode(
          sighting.location.latitude,
          sighting.location.longitude,
          9
        ),
        lastSightingAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    // Alert for vehicle owner
    await admin.firestore()
      .collection('users').doc(ownerId).collection('alerts').add({
        type: 'sighting',
        vehicleId,
        sightingId,
        title: 'Your vehicle was spotted',
        message: `A community member reported seeing your ${vehicle.make} ${vehicle.model}`,
        severity: 'high',
        location: sighting.location || null,
        photoURL: sighting.photoURL || '',
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        isRead: false,
        metadata: {
          reportedBy: sighting.reporterName || sighting.reportedByName || 'Anonymous',
          notes: sighting.notes || '',
          address: sighting.address || '',
        },
      });

    const ownerTokenDoc = await admin.firestore().doc(`fcm_tokens/${ownerId}`).get();
    if (ownerTokenDoc.exists && ownerTokenDoc.data().token) {
      const where = sighting.address ? ` near ${sighting.address}` : '';
      await admin.messaging().send({
        token: ownerTokenDoc.data().token,
        notification: {
          title: 'Your vehicle was spotted',
          body: `Your ${vehicle.make} ${vehicle.model} was seen${where}`,
        },
        data: { type: 'sighting', vehicleId, sightingId },
        android: {
          priority: 'high',
          notification: { channelId: 'flare_alerts', color: '#FF2D6E', sound: 'default' },
        },
        apns: { payload: { aps: { sound: 'default', badge: 1 } } },
      });
    }
    return null;
  });

// ── VEHICLE LOCATION UPDATE → BROADCAST ───────────────────────────────────
// Triggers when stolen_vehicles/{vehicleId} is written (or lastSeenLocation changes)
// Queries nearby users via geohash and sends tiered FCM alerts:
//   flare_alert    : distance ≤ 500m  (critical)
//   amber_alert    : distance ≤ 2000m (high)
//   awareness_alert: distance ≤ 10000m (default)
// Throttle: 15 min per user/vehicle pair.
exports.onVehicleLocationUpdate = functions.firestore
  .document('stolen_vehicles/{vehicleId}')
  .onWrite(async (change, context) => {
    const { vehicleId } = context.params;
    if (!change.after.exists) return null;

    const after = change.after.data();
    if (after.status !== 'active') return null;

    // Skip if location unchanged
    if (change.before.exists) {
      const bLoc = change.before.data().lastSeenLocation;
      const aLoc = after.lastSeenLocation;
      if (bLoc && aLoc &&
          bLoc.latitude === aLoc.latitude &&
          bLoc.longitude === aLoc.longitude) return null;
    }

    const vehicleLat = after.lastSeenLocation?.latitude;
    const vehicleLng = after.lastSeenLocation?.longitude;
    if (vehicleLat == null || vehicleLng == null) return null;

    console.log(`Flare broadcast for ${vehicleId} at (${vehicleLat}, ${vehicleLng})`);

    // Precision 7 ≈ 1.2km cells; 9 cells covers ~10km radius
    const hash7 = geohash.encode(vehicleLat, vehicleLng, 7);
    const neighborPrefixes = [hash7, ...Object.values(geohash.neighbors(hash7))];

    const userLocSnaps = await Promise.all(
      neighborPrefixes.map((prefix) =>
        admin.firestore()
          .collection('user_locations')
          .orderBy('geohash')
          .startAt(prefix)
          .endAt(prefix + '')
          .get()
      )
    );

    const userMap = {};
    for (const snap of userLocSnaps) {
      for (const doc of snap.docs) userMap[doc.id] = doc.data();
    }

    const userIds = Object.keys(userMap);
    console.log(`${userIds.length} nearby users to evaluate`);
    if (!userIds.length) return null;

    const now = admin.firestore.Timestamp.now();
    const THROTTLE_MIN = 15;

    const TIERS = [
      { type: 'flare_alert',     maxDist: 500,   channel: 'flare_alerts',  color: '#FF2D6E', priority: 'high',   sound: 'critical' },
      { type: 'amber_alert',     maxDist: 2000,  channel: 'amber_alerts',  color: '#E0371C', priority: 'high',   sound: 'default'  },
      { type: 'awareness_alert', maxDist: 10000, channel: 'amber_alerts',  color: '#2979FF', priority: 'normal', sound: 'default'  },
    ];

    const TITLES = {
      flare_alert:     'Flare Alert — Stolen vehicle nearby',
      amber_alert:     'Amber Alert — Stolen vehicle close by',
      awareness_alert: 'Awareness — Stolen vehicle in your area',
    };

    const processUser = async (userId) => {
      const { lat: uLat, lng: uLng } = userMap[userId];
      if (!uLat || !uLng) return;

      const dist = getDistance(uLat, uLng, vehicleLat, vehicleLng);
      const tier = TIERS.find((t) => dist <= t.maxDist);
      if (!tier) return;

      // Throttle check
      const throttleId = `${userId}_${vehicleId}`;
      const throttleDoc = await admin.firestore()
        .collection('alert_throttle').doc(throttleId).get();
      if (throttleDoc.exists) {
        const exp = throttleDoc.data().expiresAt;
        if (exp && exp.toMillis() > now.toMillis()) return;
      }

      const tokenDoc = await admin.firestore().doc(`fcm_tokens/${userId}`).get();
      if (!tokenDoc.exists) return;

      const distLabel = dist < 1000
        ? `${Math.round(dist)}m`
        : `${(dist / 1000).toFixed(1)}km`;

      await admin.messaging().send({
        token: tokenDoc.data().token,
        notification: {
          title: TITLES[tier.type],
          body: `${after.licensePlate} • ${after.make} ${after.model} • ${distLabel} away`,
        },
        data: {
          type: tier.type, vehicleId,
          distance: dist.toFixed(0),
          licensePlate: after.licensePlate || '',
          make: after.make || '', model: after.model || '',
          color: after.color || '',
          vehicleImageUrl: after.photoURL || '',
          lastSeenLat: vehicleLat.toString(),
          lastSeenLng: vehicleLng.toString(),
        },
        android: {
          priority: tier.priority,
          notification: { sound: tier.sound, channelId: tier.channel, color: tier.color },
        },
        apns: {
          payload: { aps: { sound: tier.type === 'flare_alert' ? 'critical.aiff' : 'default', badge: 1, contentAvailable: true } },
        },
      });

      await admin.firestore()
        .collection('user_alerts').doc(userId).collection('alerts').add({
          type: tier.type, vehicleId, distance: dist,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          isRead: false,
          vehicleMake: after.make || '', vehicleModel: after.model || '',
          vehiclePlate: after.licensePlate || '', vehicleColor: after.color || '',
          vehicleImageUrl: after.photoURL || '',
          lastSeenLocation: after.lastSeenLocation,
        });

      await admin.firestore()
        .collection('alert_throttle').doc(throttleId).set({
          userId, vehicleId,
          lastAlertType: tier.type,
          lastAlertTime: now,
          expiresAt: new admin.firestore.Timestamp(now.seconds + THROTTLE_MIN * 60, now.nanoseconds),
        });

      console.log(`${tier.type} → user ${userId} (${distLabel})`);
    };

    for (let i = 0; i < userIds.length; i += 10) {
      await Promise.all(userIds.slice(i, i + 10).map(processUser));
    }
    return null;
  });

// ── HAVERSINE ──────────────────────────────────────────────────────────────
function getDistance(lat1, lon1, lat2, lon2) {
  const R = 6371e3;
  const φ1 = lat1 * Math.PI / 180, φ2 = lat2 * Math.PI / 180;
  const Δφ = (lat2 - lat1) * Math.PI / 180;
  const Δλ = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(Δφ / 2) ** 2 + Math.cos(φ1) * Math.cos(φ2) * Math.sin(Δλ / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}
