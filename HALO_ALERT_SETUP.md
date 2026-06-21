# Halo Alert System - Complete Setup Guide

## 🎯 Overview

The Halo Alert system is now **90% complete**. This guide will walk you through the remaining setup steps to activate the crowdsourced stolen vehicle recovery network.

---

## ✅ What's Already Done

- ✅ Visual branding (gold theme, renamed screens)
- ✅ NotificationService (FCM integration)
- ✅ AudioService (alert siren sound)
- ✅ ProximityService (20m radius detection)
- ✅ Cloud Functions (server-side FCM triggers)
- ✅ Firestore security rules
- ✅ Firestore schema documentation
- ✅ Android manifest permissions
- ✅ Dependencies installed
- ✅ Alert sound added to assets

---

## 🚀 Setup Steps

### Step 1: Get FCM Server Key (API Key)

**For Cloud Functions to send push notifications, you need the FCM Server Key.**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **trackr-fdd84**
3. Click the gear icon ⚙️ (top left) → **Project settings**
4. Navigate to the **Cloud Messaging** tab
5. Scroll down to **Cloud Messaging API (Legacy)**
6. If you see "Cloud Messaging API (Legacy) is disabled":
   - Click **⋮** (three dots) → **Manage API in Google Cloud Console**
   - Click **ENABLE** button
   - Wait 1-2 minutes for activation
7. Return to Firebase Console → Cloud Messaging tab
8. Copy the **Server key** (starts with `AAAA...`)

**Note:** The Server key is automatically used by Firebase Admin SDK in Cloud Functions, so you don't need to paste it anywhere - just ensure the API is enabled.

---

### Step 2: Deploy Firestore Security Rules

Deploy the updated security rules that allow Halo Alert collections:

```bash
cd c:\Users\emman\Downloads\trackr_1.0
firebase deploy --only firestore:rules
```

**Expected output:**
```
✔ Deploy complete!
```

---

### Step 3: Create Firestore Indexes

**These indexes are CRITICAL for proximity queries to work efficiently.**

#### Option A: Via Firebase Console (Recommended)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select **trackr-fdd84**
3. Click **Firestore Database** → **Indexes** tab
4. Click **Create Index**

**Create these 3 composite indexes:**

**Index 1: stolen_vehicles proximity query**
- Collection ID: `stolen_vehicles`
- Fields:
  - `status` → Ascending
  - `geohash` → Ascending
- Query scope: Collection
- Click **Create**

**Index 2: sightings by vehicle**
- Collection ID: `sightings`
- Fields:
  - `vehicleId` → Ascending
  - `timestamp` → Descending
- Query scope: Collection
- Click **Create**

**Index 3: user alerts by read status**
- Collection ID: `alerts`
- Collection group: ✅ (enable collection group)
- Fields:
  - `isRead` → Ascending
  - `timestamp` → Descending
- Query scope: Collection group
- Click **Create**

**Wait 2-5 minutes for indexes to build.** You'll see "Building..." status change to "Enabled".

#### Option B: Via Firebase CLI (Alternative)

Create a file `firestore.indexes.json`:

```json
{
  "indexes": [
    {
      "collectionGroup": "stolen_vehicles",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "status", "order": "ASCENDING" },
        { "fieldPath": "geohash", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "sightings",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "vehicleId", "order": "ASCENDING" },
        { "fieldPath": "timestamp", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "alerts",
      "queryScope": "COLLECTION_GROUP",
      "fields": [
        { "fieldPath": "isRead", "order": "ASCENDING" },
        { "fieldPath": "timestamp", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": []
}
```

Then deploy:
```bash
firebase deploy --only firestore:indexes
```

---

### Step 4: Deploy Cloud Functions

**Cloud Functions enable server-side FCM push notifications.**

#### 4.1 Install Firebase CLI (if not already)

```bash
npm install -g firebase-tools
firebase login
```

#### 4.2 Initialize Functions (if first time)

```bash
cd c:\Users\emman\Downloads\trackr_1.0
firebase init functions
```

- Select **JavaScript**
- Use existing `functions/` directory
- Install dependencies: **Yes**

#### 4.3 Install Function Dependencies

```bash
cd functions
npm install
cd ..
```

#### 4.4 Deploy Functions

```bash
firebase deploy --only functions
```

**Expected output:**
```
✔ functions[onVehicleStolen(us-central1)] Successful create operation
✔ functions[checkProximityAlerts(us-central1)] Successful create operation
✔ functions[onSightingReported(us-central1)] Successful create operation
```

**⚠️ Important:** Cloud Functions run on Firebase Blaze plan (pay-as-you-go). The free tier includes:
- 2M invocations/month
- 400K GB-seconds/month
- 200K CPU-seconds/month

For a small user base (<1000 users), costs will be minimal (~$0-5/month).

---

### Step 5: Initialize ProximityService in App

Update your main navigation screen to start proximity monitoring after login.

**Edit: `lib/screens/main_navigation_screen.dart`**

Add this to the `initState()` method:

```dart
import 'package:trackr/services/proximity_service.dart';

@override
void initState() {
  super.initState();

  // Start Halo Alert proximity monitoring
  ProximityService.startMonitoring();
}

@override
void dispose() {
  // Stop monitoring when user logs out
  ProximityService.stopMonitoring();
  super.dispose();
}
```

---

### Step 6: Test the System

#### 6.1 Test FCM Token Registration

1. Run the app: `flutter run`
2. Sign in with a test account
3. Check Firebase Console → Firestore → `fcm_tokens` collection
4. Verify your userId document exists with a valid token

#### 6.2 Test Notification Permissions

```dart
// In your app's debug menu, add:
await NotificationService.sendTestHaloAlert();
```

Expected result:
- Notification appears with "⚠️ HALO ALERT • STOLEN VEHICLE NEARBY"
- Siren sound plays
- Gold-themed notification banner

#### 6.3 Test Proximity Detection

**Option A: Use GPS spoofing (Android Studio Emulator)**

1. Open Android Studio emulator
2. Click **⋮** (Extended controls) → **Location**
3. Set coordinates near a test stolen vehicle location
4. Wait 30 seconds for proximity check
5. Verify alert triggers

**Option B: Manual trigger**

```dart
// In your app's debug menu:
await ProximityService.manualCheck();
```

#### 6.4 End-to-End Test

1. **Mark a vehicle as stolen:**
   - Open vehicle details screen
   - Change status to "stolen"
   - Verify `stolen_vehicles/{vehicleId}` document created in Firestore
   - Verify `geohash` field populated

2. **Trigger proximity alert:**
   - Open app on second device/emulator
   - Move location to within 20m of stolen vehicle
   - Wait 10-30 seconds
   - Verify:
     - Push notification received
     - Siren sound plays
     - Alert stored in `users/{userId}/alerts` collection

3. **Report a sighting:**
   - Tap "I SEE IT - REPORT" button on Halo Alert screen
   - Take/select photo
   - Submit report
   - Verify:
     - `sightings/{id}` document created
     - Vehicle owner receives notification

---

## 📊 Firestore Collections Overview

Your Halo Alert system uses these collections:

```
firestore/
├── stolen_vehicles/{vehicleId}     ← Active stolen vehicle reports
│   ├── status: 'active' | 'recovered'
│   ├── lastSeenLocation: GeoPoint
│   ├── geohash: String (for proximity queries)
│   └── ... vehicle details
│
├── sightings/{sightingId}          ← Community sighting reports
│   ├── vehicleId: String
│   ├── reportedBy: String (userId)
│   ├── location: GeoPoint
│   ├── photoURL: String
│   └── timestamp: Timestamp
│
├── users/{userId}/alerts/{alertId} ← User-specific Halo Alerts
│   ├── type: 'halo_alert' | 'sighting'
│   ├── vehicleId: String
│   ├── distance: Number (meters)
│   ├── isRead: Boolean
│   └── timestamp: Timestamp
│
└── fcm_tokens/{userId}             ← FCM push notification tokens
    ├── token: String
    ├── platform: 'android' | 'iOS'
    └── lastUpdated: Timestamp
```

---

## 🔧 Troubleshooting

### "Permission denied" when querying stolen_vehicles

**Solution:** Deploy Firestore rules (Step 2)

```bash
firebase deploy --only firestore:rules
```

### Proximity detection not triggering

**Checklist:**
1. ✅ Firestore indexes created and **Enabled** (not "Building...")
2. ✅ ProximityService.startMonitoring() called after login
3. ✅ Location permissions granted (check app settings)
4. ✅ At least one `stolen_vehicles` document exists with `status: 'active'`
5. ✅ User location is within 20m of stolen vehicle `lastSeenLocation`

**Debug logs:**
```dart
// Check monitoring status
print('Monitoring: ${ProximityService.isMonitoring}');

// Manual proximity check
await ProximityService.manualCheck();
```

### Push notifications not received

**Checklist:**
1. ✅ FCM API enabled in Google Cloud Console
2. ✅ Cloud Functions deployed successfully
3. ✅ `fcm_tokens/{userId}` document exists in Firestore
4. ✅ Notification permissions granted (Android 13+ requires runtime permission)

**Test FCM directly:**
1. Get your FCM token: `await FirebaseMessaging.instance.getToken()`
2. Send test notification via Firebase Console:
   - Cloud Messaging → Send test message
   - Paste token → Test

### Cloud Functions not triggering

**Check function logs:**
```bash
firebase functions:log
```

Look for errors like:
- `Permission denied` → Update Firestore rules
- `Index not found` → Create missing indexes
- `Invalid token` → User's FCM token expired

---

## 📈 Next Steps After Setup

Once the system is working:

1. **Add background WorkManager** for proximity checks when app is closed (Android only)
2. **Create admin dashboard** to manage stolen vehicle reports
3. **Add verification system** for sighting reports (prevent spam)
4. **Implement reward program** for successful recoveries
5. **Add heatmap visualization** of sighting density
6. **iOS support** (limited background location, may need different approach)

---

## 🎨 Customization

### Change proximity radius (default: 20m)

**Edit:** `lib/services/proximity_service.dart`

```dart
if (distance <= 50) {  // Change from 20 to 50 meters
  await _triggerHaloAlert(doc.id, data, distance);
}
```

### Change alert sound

Replace `assets/sounds/halo_alert.mp3` with your custom siren sound.

### Change notification appearance

**Edit:** `lib/services/notification_service.dart`

```dart
const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
  'halo_alerts',
  'Halo Alerts',
  importance: Importance.max,
  priority: Priority.high,
  color: Color(0xFFFFB300),  // Change color here
);
```

---

## 📞 Support

If you encounter issues during setup:

1. Check Firebase Console → Firestore → Rules/Indexes tabs
2. Review Cloud Functions logs: `firebase functions:log`
3. Check Flutter logs: `flutter run --verbose`
4. Verify FCM is enabled: Firebase Console → Cloud Messaging → Server key visible

---

## ✨ You're Ready!

Once all 6 steps are complete, your Halo Alert system will be **fully operational**. Every Trackr user becomes a guardian in the community-powered vehicle recovery network.

**Test command to verify everything works:**

```bash
# 1. Deploy backend
firebase deploy --only firestore:rules,firestore:indexes,functions

# 2. Run app
flutter run

# 3. Sign in and mark a test vehicle as stolen

# 4. Trigger manual proximity check (or move location within 20m)
```

🎉 **Congratulations! You've built a revolutionary vehicle recovery system.**
