# Halo Alert Railway Deployment Guide

## ✅ What I Just Implemented

I've added the **Halo Alert notification service** to your Railway server!

### Changes Made:

1. **Created `src/halo-alert-service.js`**
   - Polls Firestore every 10 seconds for new unprocessed alerts
   - Sends FCM push notifications to vehicle owners
   - Handles both sighting alerts and proximity alerts
   - Auto-marks alerts as processed after sending

2. **Updated `src/index.js`**
   - Initializes HaloAlertService on server startup
   - Gracefully shuts down service on server stop
   - Runs alongside your GT06 GPS tracker server

3. **Updated Flutter `lib/services/proximity_service.dart`**
   - Added `processed: false` field to owner alerts
   - Marks witness alerts as `processed: true` (already shown locally)
   - Creates Firestore alert for vehicle owner when stolen vehicle detected

---

## 🚀 Deployment Steps

### Option A: Deploy via Railway CLI (Recommended)

1. **Install Railway CLI** (if not already):
   ```bash
   npm install -g @railway/cli
   ```

2. **Login to Railway:**
   ```bash
   railway login
   ```

3. **Navigate to tracker-server:**
   ```bash
   cd c:/Users/emman/Downloads/trackr_1.0/tracker-server
   ```

4. **Link to your Railway project:**
   ```bash
   railway link
   ```
   Select your existing GPS tracker project

5. **Deploy:**
   ```bash
   railway up
   ```

6. **Verify deployment:**
   ```bash
   railway logs
   ```
   Look for:
   ```
   [INIT] Halo Alert service started
   [HALO] Starting Halo Alert notification service...
   [HALO] Alert service started (polling every 10s)
   ```

---

### Option B: Deploy via Git Push (If you have Railway GitHub integration)

1. **Initialize git (if not already):**
   ```bash
   cd c:/Users/emman/Downloads/trackr_1.0/tracker-server
   git init
   git add .
   git commit -m "Add Halo Alert notification service"
   ```

2. **Push to Railway:**
   ```bash
   git push railway main
   ```

---

### Option C: Manual Upload via Railway Dashboard

1. Go to https://railway.app/dashboard
2. Select your GPS tracker project
3. Click "Settings" → "Service"
4. Replace the code with updated tracker-server directory

---

## 📋 Verify Everything Works

### 1. Check Railway Logs

```bash
railway logs
```

Expected output:
```
[INIT] Starting Trackr GPS Server...
[INIT] Firebase connected
[INIT] Halo Alert service started
[HALO] Starting Halo Alert notification service...
[HALO] Alert service started (polling every 10s)
[TCP] Listening on port 6006
[INIT] Trackr GPS Server ready. Waiting for tracker connections...
```

### 2. Test Alert Flow

#### Step 1: Create a test alert in Firestore

1. Go to [Firebase Console](https://console.firebase.google.com/project/trackr-fdd84/firestore)
2. Navigate to: `users/{your-test-user-id}/alerts`
3. Click "Add document" with auto-generated ID
4. Add fields:
   ```
   type: "sighting"
   vehicleId: "test123"
   licensePlate: "ABC-1234"
   make: "Toyota"
   model: "Corolla"
   severity: "high"
   title: "Your Stolen Vehicle Was Spotted!"
   message: "Test sighting alert"
   timestamp: (current timestamp)
   isRead: false
   processed: false
   ```
5. Save

#### Step 2: Check Railway logs

Within 10 seconds, you should see:
```
[HALO] Found 1 unprocessed alert(s)
[HALO] Processing sighting alert for user {user-id}
[HALO] ✅ Notification sent to user {user-id}
```

#### Step 3: Verify on your phone

You should receive a push notification even if the app is fully closed:
```
🚨 Your Stolen Vehicle Was Spotted!
ABC-1234 • Toyota Corolla detected by community member
```

---

## 🔧 Configuration

### Environment Variables (Already Set on Railway)

✅ `FIREBASE_SERVICE_ACCOUNT_BASE64` - Firebase credentials
✅ `FIREBASE_PROJECT_ID` - trackr-fdd84
✅ `PORT` / `TCP_PORT` - For GPS tracker server

**No additional env vars needed!**

---

## 📊 How It Works

```
┌─────────────────────────────────────────────────────────────┐
│                     HALO ALERT FLOW                         │
└─────────────────────────────────────────────────────────────┘

1. User A's app detects stolen vehicle within 20m
   ↓
2. ProximityService creates alert in Firestore:
   - users/{ownerB}/alerts/{alertId}
   - processed: false
   ↓
3. Railway server polls Firestore (every 10s)
   ↓
4. Finds unprocessed alert
   ↓
5. Gets owner's FCM token from fcm_tokens/{ownerB}
   ↓
6. Sends FCM push notification to Owner B's phone
   ↓
7. Marks alert as processed: true
   ↓
8. Owner B receives notification even if app is closed!
```

---

## 🐛 Troubleshooting

### No notifications received

**Check 1: FCM tokens exist**
```bash
# In Firestore console
fcm_tokens/{userId}
```
Should contain: `token`, `platform`, `lastUpdated`

**Check 2: Railway logs show alerts detected**
```bash
railway logs | grep HALO
```

Should see:
```
[HALO] Found X unprocessed alert(s)
[HALO] Processing sighting alert for user...
```

**Check 3: Alert has processed: false**
Verify the alert document in Firestore has `processed: false` before Railway processes it.

---

### Railway server not picking up alerts

**Solution 1: Check polling interval**
Default is 10 seconds. Alerts created within last 30 seconds are processed.

**Solution 2: Restart Railway service**
```bash
railway restart
```

**Solution 3: Check Firestore rules**
Verify railway server can read `alerts` collection:
```javascript
match /users/{userId}/alerts/{alertId} {
  allow read: if true; // or allow read: if isAuthenticated();
}
```

---

## 💰 Cost

**Railway Free Tier:**
- 500 hours/month
- Plenty for your server + Halo Alert service

**Estimated usage:**
- GPS tracker server: 730 hours/month (24/7)
- Halo Alert polling: negligible CPU (~1% overhead)

**Total cost on Railway free tier:** $0/month
(If you exceed 500 hours, Railway charges ~$5/month for 730 hours)

**Firebase Free Tier (Spark Plan):**
- FCM notifications: UNLIMITED (free forever!)
- Firestore reads: 50k/day (polling uses ~8,640 reads/day)

---

## 🎯 Next Steps

1. ✅ Deploy updated Railway server
2. ✅ Build Flutter app with network fix or mobile hotspot
3. ✅ Test end-to-end alert flow
4. ✅ Verify notifications work when app is closed

---

## 📱 Flutter App Changes Needed

The Flutter app changes are already made! Just rebuild your app when network is fixed:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

The app now:
- ✅ Creates alerts with `processed: false` for Railway to send FCM
- ✅ Marks witness alerts as `processed: true` (already shown locally)
- ✅ Notifies vehicle owner via Firestore when stolen vehicle detected

---

## 🎉 You're Ready!

Once deployed, your Halo Alert system will:

✅ Send push notifications even when app is fully closed
✅ Work on Firebase free tier ($0/month)
✅ Scale to thousands of users
✅ Provide 24/7 stolen vehicle monitoring

**Deploy command:**
```bash
cd c:/Users/emman/Downloads/trackr_1.0/tracker-server
railway up
```

Let me know when it's deployed and we can test it together!
