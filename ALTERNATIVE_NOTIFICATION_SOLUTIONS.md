# Alternative Notification Solutions (No Firebase Blaze Required)

## 🎯 Goal
Get push notifications when app is fully closed WITHOUT paying for Firebase Blaze plan.

---

## ✅ Solution 1: Your Own Server + FCM (RECOMMENDED)

Use your **own backend server** to send FCM push notifications. Firebase's **free tier includes unlimited FCM notifications** - you only need Blaze for Cloud Functions!

### Architecture

```
Firestore trigger (webhook/polling) → Your Server → FCM → User's Phone
```

### Your Server Options

#### Option A: Railway (Where Your TCP Server Already Runs) ⭐ BEST

You already have a Node.js server on Railway for GT06 GPS trackers. Just add FCM logic there!

**Cost:** $0 (Railway free tier: 500 hours/month)

**Implementation:**

1. **Install FCM Admin SDK on Railway server:**

```bash
npm install firebase-admin
```

2. **Add FCM service to your Railway server:**

`railway-server/services/fcm_service.js`
```javascript
const admin = require('firebase-admin');

// Initialize Firebase Admin (download service account key from Firebase Console)
const serviceAccount = require('./firebase-service-account.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

async function sendHaloAlert(fcmToken, vehicleData, distance) {
  const message = {
    token: fcmToken,
    notification: {
      title: '⚠️ HALO ALERT • STOLEN VEHICLE NEARBY',
      body: `${vehicleData.licensePlate} • ${vehicleData.make} ${vehicleData.model} • ${distance}m away`
    },
    data: {
      type: 'halo_alert',
      vehicleId: vehicleData.vehicleId,
      licensePlate: vehicleData.licensePlate,
      distance: distance.toString()
    },
    android: {
      priority: 'high',
      notification: {
        sound: 'default',
        channelId: 'halo_alerts',
        color: '#FFB300'
      }
    }
  };

  try {
    const response = await admin.messaging().send(message);
    console.log('Halo Alert sent:', response);
    return response;
  } catch (error) {
    console.error('Failed to send Halo Alert:', error);
    throw error;
  }
}

async function sendSightingAlert(fcmToken, vehicleData) {
  const message = {
    token: fcmToken,
    notification: {
      title: '🚨 Your Stolen Vehicle Was Spotted!',
      body: `${vehicleData.licensePlate} • ${vehicleData.make} ${vehicleData.model} detected nearby`
    },
    data: {
      type: 'sighting',
      vehicleId: vehicleData.vehicleId
    },
    android: {
      priority: 'high',
      notification: {
        sound: 'default',
        channelId: 'halo_alerts',
        color: '#FFB300'
      }
    }
  };

  return await admin.messaging().send(message);
}

module.exports = { sendHaloAlert, sendSightingAlert };
```

3. **Watch Firestore for changes (polling or webhooks):**

**Option A: Firestore Polling (Simple)**

```javascript
const { Firestore } = require('@google-cloud/firestore');
const { sendSightingAlert } = require('./fcm_service');

const firestore = new Firestore({
  projectId: 'trackr-fdd84',
  keyFilename: './firebase-service-account.json'
});

// Poll alerts collection every 10 seconds
setInterval(async () => {
  try {
    // Get unprocessed alerts from last 15 seconds
    const cutoff = new Date(Date.now() - 15000);

    const snapshot = await firestore
      .collectionGroup('alerts')
      .where('processed', '==', false)
      .where('timestamp', '>', cutoff)
      .get();

    for (const doc of snapshot.docs) {
      const alert = doc.data();

      if (alert.type === 'sighting') {
        // Get owner's FCM token
        const ownerDoc = await firestore
          .collection('fcm_tokens')
          .doc(alert.ownerId)
          .get();

        if (ownerDoc.exists) {
          await sendSightingAlert(ownerDoc.data().token, alert);

          // Mark as processed
          await doc.ref.update({ processed: true });
        }
      }
    }
  } catch (error) {
    console.error('Polling error:', error);
  }
}, 10000); // Poll every 10 seconds
```

**Option B: Firestore Webhooks (Advanced)**

Use Firestore's extension "Trigger Email" modified to trigger your webhook instead.

4. **Deploy to Railway:**

```bash
# In your Railway project
git add .
git commit -m "Add FCM notification service"
git push railway main
```

**Total Cost:** $0/month (Railway free tier)

---

#### Option B: Use Cloudflare Workers (Serverless) ⚡ FREE

Cloudflare Workers are **completely free** (100k requests/day) and can send FCM notifications.

**Cost:** $0/month

**Setup:**

1. Create Cloudflare Worker
2. Add Firestore webhook trigger (or cron job polling)
3. Send FCM notifications

Similar to Railway but serverless.

---

#### Option C: AWS Lambda Free Tier

AWS gives 1M free Lambda invocations/month.

**Cost:** $0/month (within free tier)

---

### Getting Firebase Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com/project/trackr-fdd84/settings/serviceaccounts/adminsdk)
2. Click **Generate new private key**
3. Save as `firebase-service-account.json`
4. Upload to your Railway server (keep it secret!)

---

## ✅ Solution 2: Awesome Notifications + OneSignal

Use **OneSignal** (free tier: 10k subscribers) for push notifications instead of FCM.

### Architecture

```
Your app → OneSignal API → User's phone
```

### Implementation

1. **Add OneSignal to pubspec.yaml:**

```yaml
dependencies:
  awesome_notifications: ^0.9.3
  onesignal_flutter: ^5.2.5
```

2. **Setup OneSignal (Free Account):**
   - Sign up at https://onesignal.com (free tier: unlimited notifications!)
   - Create Android app
   - Get App ID

3. **Initialize in Flutter:**

```dart
import 'package:onesignal_flutter/onesignal_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize OneSignal
  OneSignal.initialize("YOUR_ONESIGNAL_APP_ID");
  OneSignal.Notifications.requestPermission(true);

  runApp(MyApp());
}
```

4. **Send notifications from your Railway server:**

```javascript
// railway-server/onesignal_service.js
const axios = require('axios');

const ONESIGNAL_API_KEY = 'YOUR_ONESIGNAL_REST_API_KEY';
const ONESIGNAL_APP_ID = 'YOUR_ONESIGNAL_APP_ID';

async function sendHaloAlert(userId, vehicleData, distance) {
  const notification = {
    app_id: ONESIGNAL_APP_ID,
    include_external_user_ids: [userId], // OneSignal user ID
    headings: { en: '⚠️ HALO ALERT • STOLEN VEHICLE NEARBY' },
    contents: {
      en: `${vehicleData.licensePlate} • ${vehicleData.make} ${vehicleData.model} • ${distance}m away`
    },
    data: {
      type: 'halo_alert',
      vehicleId: vehicleData.vehicleId
    },
    android_sound: 'halo_alert',
    android_channel_id: 'halo_alerts'
  };

  const response = await axios.post(
    'https://onesignal.com/api/v1/notifications',
    notification,
    {
      headers: {
        'Authorization': `Basic ${ONESIGNAL_API_KEY}`,
        'Content-Type': 'application/json'
      }
    }
  );

  return response.data;
}
```

**Pros:**
- ✅ Completely free (unlimited notifications)
- ✅ Works when app is fully closed
- ✅ Easy to integrate

**Cons:**
- ❌ Adds another dependency (OneSignal)
- ❌ Not as tightly integrated with Firebase

---

## ✅ Solution 3: Awesome Notifications + Pushy.me

Similar to OneSignal but uses **Pushy.me** (free tier: 1000 devices).

**Cost:** $0/month (free tier)

**Pros:**
- Dedicated for Android (better battery optimization)
- Independent from Google services

---

## ✅ Solution 4: Awesome Notifications + Your Custom Webhook

Use **Awesome Notifications** for local scheduling + your Railway server as webhook receiver.

### How It Works

1. **App creates alert in Firestore** (as before)
2. **Railway server polls Firestore** every 10 seconds
3. **Railway server sends notification** via FCM (free tier)

**Cost:** $0/month

**No additional dependencies needed!**

---

## 🏆 RECOMMENDED SOLUTION

### Railway Server + FCM (Solution 1A)

**Why this is best for you:**

1. ✅ **You already have Railway server running** (GT06 GPS tracker)
2. ✅ **Firebase FCM is free** (unlimited notifications on Spark plan)
3. ✅ **No extra services** (OneSignal, Pushy, etc.)
4. ✅ **Full control** over notification logic
5. ✅ **$0/month cost**
6. ✅ **Works when app is fully closed**

**Implementation Steps:**

1. Add Firebase Admin SDK to your Railway server (15 min)
2. Download service account key from Firebase Console (2 min)
3. Add Firestore polling logic (30 min)
4. Deploy to Railway (5 min)

**Total setup time:** ~1 hour

---

## 📊 Comparison Table

| Solution | Cost | Setup Time | Works When Closed | Dependencies |
|----------|------|------------|-------------------|--------------|
| Railway + FCM | $0 | 1 hour | ✅ Yes | None (already have Railway) |
| Cloudflare Workers + FCM | $0 | 2 hours | ✅ Yes | Cloudflare account |
| OneSignal | $0 | 30 min | ✅ Yes | OneSignal SDK |
| Pushy.me | $0 | 30 min | ✅ Yes | Pushy SDK |
| Firebase Blaze + Cloud Functions | ~$0-5/month | 30 min | ✅ Yes | None |

---

## 🚀 Implementation Plan (Railway + FCM)

### Phase 1: Setup Railway Server (30 min)

1. **Install dependencies:**
   ```bash
   npm install firebase-admin @google-cloud/firestore
   ```

2. **Download service account key:**
   - Firebase Console → Project Settings → Service Accounts
   - Generate new private key
   - Save as `firebase-service-account.json`
   - Upload to Railway (keep secret!)

3. **Create FCM service** (see code above)

4. **Add Firestore polling** (see code above)

### Phase 2: Update Flutter App (15 min)

1. **Ensure FCM token is stored in Firestore:**
   - Already done! Your `NotificationService` does this.

2. **Add `processed: false` field to alerts:**

```dart
// In ProximityService._triggerHaloAlert()
await _firestore
    .collection('users')
    .doc(ownerId)
    .collection('alerts')
    .add({
  'type': 'sighting',
  'vehicleId': vehicleId,
  // ... other fields
  'processed': false, // 🆕 For Railway server to detect
  'timestamp': FieldValue.serverTimestamp(),
});
```

### Phase 3: Deploy & Test (15 min)

1. Deploy Railway server
2. Create test alert in Firestore
3. Verify notification received (even when app is closed)

---

## 💡 Bonus: Hybrid Approach

**Use both client-side AND server-side:**

- **When app is open/background:** Client-side ProximityService (instant, 0 server cost)
- **When app is closed:** Railway server + FCM (backup, handles missed alerts)

This gives you the best of both worlds!

---

## 🎯 My Recommendation

**Go with Railway + FCM** because:

1. You already have Railway infrastructure
2. Zero additional cost
3. No new dependencies
4. Full control over logic
5. Can upgrade to Cloud Functions later without changing client code

Want me to implement this? I can:

1. Create the Railway server code for FCM notifications
2. Update your Flutter app to mark alerts as `processed: false`
3. Give you deployment instructions

This will give you **full Halo Alert functionality on the free tier with notifications even when app is closed**! 🎉

Should I proceed?
