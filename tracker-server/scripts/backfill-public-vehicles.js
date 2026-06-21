'use strict';

const path = require('path');
const { initializeApp, cert, getApps } = require('firebase-admin/app');
const { getFirestore, FieldValue, GeoPoint } = require('firebase-admin/firestore');

function initFirebase() {
  if (getApps().length > 0) {
    return getFirestore();
  }

  let credential;

  if (process.env.FIREBASE_SERVICE_ACCOUNT_BASE64) {
    const json = Buffer.from(
      process.env.FIREBASE_SERVICE_ACCOUNT_BASE64,
      'base64',
    ).toString('utf8');
    credential = cert(JSON.parse(json));
  } else if (process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
    credential = cert(
      require(path.resolve(process.env.FIREBASE_SERVICE_ACCOUNT_PATH)),
    );
  } else {
    credential = cert(require('../firebase-service-account.json'));
  }

  initializeApp({
    credential,
    projectId: process.env.FIREBASE_PROJECT_ID || 'trackr-fdd84',
  });

  return getFirestore();
}

function toUpperOrEmpty(value) {
  if (typeof value !== 'string') return '';
  return value.trim().toUpperCase();
}

function normalizeStatus(status) {
  if (typeof status !== 'string') return 'active';
  const s = status.trim().toLowerCase();
  if (!s) return 'active';
  if (s === 'parked') return 'active';
  return s;
}

function buildLastKnownLocation(data) {
  const existing = data.lastKnownLocation;
  if (existing instanceof GeoPoint) return existing;

  const lat = typeof data.latitude === 'number' ? data.latitude : null;
  const lng = typeof data.longitude === 'number' ? data.longitude : null;
  if (lat == null || lng == null) return null;
  if (Math.abs(lat) < 0.0001 && Math.abs(lng) < 0.0001) return null;
  return new GeoPoint(lat, lng);
}

function parseUserIdFromVehicleRef(ref) {
  const parts = ref.path.split('/');
  if (parts.length >= 4 && parts[0] === 'users' && parts[2] === 'vehicles') {
    return parts[1];
  }
  return null;
}

async function main() {
  const dryRun = !process.argv.includes('--apply');
  const db = initFirebase();

  const snapshot = await db.collectionGroup('vehicles').get();
  let total = 0;
  let eligible = 0;
  let skipped = 0;
  let written = 0;

  const batchLimit = 400;
  let batch = db.batch();
  let pendingOps = 0;

  console.log(
    dryRun
      ? '[BACKFILL] Running in DRY-RUN mode (no writes). Use --apply to write.'
      : '[BACKFILL] Running in APPLY mode.',
  );
  console.log(`[BACKFILL] Found ${snapshot.size} vehicle docs across users.`);

  for (const doc of snapshot.docs) {
    total += 1;
    const data = doc.data() || {};
    const userId = parseUserIdFromVehicleRef(doc.ref);
    if (!userId) {
      skipped += 1;
      continue;
    }

    const vin = toUpperOrEmpty(data.vin);
    const engineNumber = toUpperOrEmpty(
      data.engineNumber || data.engineNo || data.engine,
    );
    const licensePlate = toUpperOrEmpty(data.licensePlate);
    const make = typeof data.make === 'string' ? data.make.trim() : '';
    const model = typeof data.model === 'string' ? data.model.trim() : '';

    // Only index records useful for search.
    if (!vin && !engineNumber && !licensePlate && !make && !model) {
      skipped += 1;
      continue;
    }

    eligible += 1;
    const payload = {
      userId,
      vehicleId: doc.id,
      vin,
      engineNumber,
      licensePlate,
      make,
      model,
      year: data.year ?? '',
      color: data.color ?? '',
      status: normalizeStatus(data.status),
      isVerified: data.isVerified === true,
      lastKnownLocation: buildLastKnownLocation(data),
      sourcePath: doc.ref.path,
      updatedAt: FieldValue.serverTimestamp(),
      createdAt: data.createdAt ?? data.addedAt ?? FieldValue.serverTimestamp(),
    };

    if (!dryRun) {
      const publicRef = db.collection('public_vehicles').doc(doc.id);
      batch.set(publicRef, payload, { merge: true });
      pendingOps += 1;
      written += 1;

      if (pendingOps >= batchLimit) {
        await batch.commit();
        batch = db.batch();
        pendingOps = 0;
      }
    }
  }

  if (!dryRun && pendingOps > 0) {
    await batch.commit();
  }

  console.log('[BACKFILL] Summary');
  console.log(`  Total scanned: ${total}`);
  console.log(`  Eligible:      ${eligible}`);
  console.log(`  Skipped:       ${skipped}`);
  console.log(`  Written:       ${dryRun ? 0 : written}`);
}

main()
  .then(() => {
    console.log('[BACKFILL] Done.');
    process.exit(0);
  })
  .catch((err) => {
    console.error('[BACKFILL] Failed:', err);
    process.exit(1);
  });
