# Halo Alert - Quick Start (20 Minutes to Launch)

## 🚀 5 Steps to Activate

### Step 1: Enable Cloud Functions (5 min)

```bash
# Visit Firebase Console
https://console.firebase.google.com/project/trackr-fdd84/usage

# Click "Upgrade to Blaze Plan"
# (Free tier: 2M calls/month, ~$0-5/month for small apps)
```

Then deploy:
```bash
cd c:/Users/emman/Downloads/trackr_1.0
firebase deploy --only functions
```

---

### Step 2: Enable Push Notifications (2 min)

```bash
# Visit Firebase Console Cloud Messaging
https://console.firebase.google.com/project/trackr-fdd84/settings/cloudmessaging

# Enable "Cloud Messaging API (Legacy)"
# Verify you can see the Server key
```

---

### Step 3: Add Proximity Monitoring to App (2 min)

**Edit:** `lib/screens/main_navigation_screen.dart`

```dart
import 'package:trackr/services/proximity_service.dart';

// Add to initState():
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    ProximityService.startMonitoring();
  });
}

// Add to dispose():
@override
void dispose() {
  ProximityService.stopMonitoring();
  super.dispose();
}
```

---

### Step 4: Verify Indexes (2 min)

```bash
# Visit Firestore Console
https://console.firebase.google.com/project/trackr-fdd84/firestore/indexes

# Wait until all 3 indexes show "Enabled" status
```

---

### Step 5: Test It! (10 min)

```bash
# Build and run
flutter clean && flutter pub get && flutter run
```

#### Test 1: Token Registration
- Sign in → Check Firestore `fcm_tokens` collection

#### Test 2: Local Notification
```dart
await NotificationService.sendTestHaloAlert();
```

#### Test 3: Create Test Stolen Vehicle

In Firestore Console, create document in `stolen_vehicles`:

```json
{
  "vehicleId": "test123",
  "licensePlate": "ABC-1234",
  "make": "Toyota",
  "model": "Corolla",
  "lastSeenLocation": {"latitude": YOUR_LAT, "longitude": YOUR_LNG},
  "geohash": "s000tq",
  "status": "active"
}
```

Move your device within 20m → Wait 30 seconds → Alert triggers! 🎉

---

## ✅ Success Checklist

- [ ] Cloud Functions deployed (3 functions)
- [ ] FCM API enabled
- [ ] ProximityService started in app
- [ ] Indexes built (all "Enabled")
- [ ] Test notification works
- [ ] Proximity alert triggers

---

## 🔥 What You Just Built

**Halo Alert** is now live! You've created:

✅ **Real-time proximity detection** (20m radius)
✅ **Push notifications** with distinctive siren sound
✅ **Community-powered recovery** (every user is a witness)
✅ **Sighting reports** with photo upload
✅ **Cloud Functions** for server-side triggers
✅ **Firestore security** with proper rules and indexes

This is your **killer differentiator** - no other tracker app has this.

---

## 📚 Full Documentation

- **Complete Setup Guide:** [HALO_ALERT_SETUP.md](HALO_ALERT_SETUP.md)
- **Deployment Status:** [DEPLOYMENT_STATUS.md](DEPLOYMENT_STATUS.md)
- **Implementation Plan:** `C:\Users\emman\.claude\plans\agile-kindling-shamir.md`

---

## 🆘 Need Help?

**Common Issues:**

1. **Functions won't deploy**
   → Enable Blaze plan: https://console.firebase.google.com/project/trackr-fdd84/usage

2. **Proximity not detecting**
   → Check indexes are "Enabled": https://console.firebase.google.com/project/trackr-fdd84/firestore/indexes

3. **No notifications**
   → Enable FCM API: https://console.firebase.google.com/project/trackr-fdd84/settings/cloudmessaging

---

**Ready to launch?** Follow Steps 1-5 above (20 minutes total). Let's go! 🚀
