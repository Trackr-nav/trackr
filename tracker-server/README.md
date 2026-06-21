# Trackr GPS Server

TCP server that receives GPS data from GT06 hardware trackers and writes it to Firebase Firestore.

Supports GT06 packets with both `0x7878` and `0x7979` frame headers.

## Flow

```
GPS Tracker → TCP (port 6006) → GT06 Decoder → Firebase Firestore → Flutter App
```

## Local Development

### 1. Setup Firebase credentials

Download your Firebase service account key from:
Firebase Console → Project Settings → Service Accounts → Generate New Private Key

Save it as `firebase-service-account.json` in this directory (gitignored).

### 2. Install & run

```bash
npm install
npm start
```

### 3. Test with simulator

In a separate terminal:

```bash
npm run simulate
```

Or with a custom IMEI (must be registered in Firestore `devices` collection):

```bash
node test/simulator.js 123456789012345 localhost 6006
```

## Deploy to Railway

### 1. Create Railway project

- Go to [railway.app](https://railway.app) and create a new project
- Choose "Deploy from GitHub repo" and select your repo
- Set **Root Directory** to `tracker-server`

### 2. Set environment variables

In Railway service → Variables tab, add:

| Variable | Value |
|---|---|
| `FIREBASE_SERVICE_ACCOUNT_BASE64` | Base64-encoded service account JSON (see below) |
| `FIREBASE_PROJECT_ID` | `trackr-fdd84` |

To generate the base64 value:

```bash
# Linux/Mac:
base64 -w0 firebase-service-account.json

# Windows (PowerShell):
[Convert]::ToBase64String([IO.File]::ReadAllBytes("firebase-service-account.json"))
```

Copy the output and paste it as the variable value in Railway.

### 3. Enable TCP Proxy

- Go to your service → Settings → Networking
- Under **TCP Proxy**, enable it and set the target port to `6006`
- Railway will give you a public `host:port` endpoint (e.g., `roundhouse.proxy.rlwy.net:12345`)

### 4. Verify deployment

Check Railway logs for:
```
[INIT] Starting Trackr GPS Server...
[INIT] Firebase connected
[TCP] Listening on port 6006
[INIT] Trackr GPS Server ready. Waiting for tracker connections...
```

If you see credential errors, double-check your `FIREBASE_SERVICE_ACCOUNT_BASE64` value.

### 5. Get your TCP endpoint

In Railway → Service → Settings → Networking → TCP Proxy, note:
- **Host**: e.g., `roundhouse.proxy.rlwy.net`
- **Port**: e.g., `12345`

This is what you'll configure on your GPS tracker.

## Configure GPS Tracker

Send these SMS commands to your GT06 tracker.

Replace `<RAILWAY_HOST>` and `<RAILWAY_PORT>` with your Railway TCP proxy endpoint:

```
APN,internet#
GPRS,1#
SERVER,0,<RAILWAY_HOST>,<RAILWAY_PORT>,0#
UPLOAD,10#
```

**Important:** If your tracker firmware only accepts an IPv4 address (not a hostname), you'll need to resolve the Railway hostname to its IP first:

```bash
# Get the IP of your Railway endpoint
nslookup roundhouse.proxy.rlwy.net
```

Then use the IP in the SERVER command instead.

## Register a Tracker

Before a tracker can connect, its IMEI must be registered in Firestore:

1. Open the Trackr app
2. Add a vehicle
3. Enter the tracker's IMEI in the "GPS Tracker" section
4. The app creates a `devices/{imei}` document in Firestore
5. When the tracker connects, the server finds this document and starts writing location data

## Backfill Public Vehicle Search Index (One-time)

If existing user vehicles were created before `public_vehicles` indexing was added, run this once to make them searchable from the app (including pre-login search).

From `tracker-server/`:

```bash
# Dry-run (no writes)
npm run backfill:public-vehicles:dry

# Apply writes to Firestore
npm run backfill:public-vehicles
```

Notes:
- Uses the same Firebase credential env vars as the server:
  - `FIREBASE_SERVICE_ACCOUNT_BASE64` or `FIREBASE_SERVICE_ACCOUNT_PATH`
  - optional `FIREBASE_PROJECT_ID`
- Upserts into `public_vehicles/{vehicleId}` using each user's `users/{uid}/vehicles/{vehicleId}` source data.

## Real Tracker Integration Checklist

1. Register the tracker IMEI in the app first (`devices/{imei}` must exist in Firestore).
2. Deploy server to Railway and confirm it boots without errors in logs.
3. Enable TCP Proxy in Railway and note the public `host:port`.
4. Send SMS commands to tracker with the Railway TCP endpoint.
5. Power the tracker outdoors for first GPS lock (avoid indoor zero-coordinate packets).
6. Watch Railway logs for:
   - `[LOGIN] IMEI ... authenticated`
   - `[LOCATION] ... lat,lng`
7. Confirm Firestore updates:
   - `users/{userId}/vehicles/{vehicleId}` → `latitude`, `longitude` updating
   - `users/{userId}/vehicle_history/*` → new location points appearing
8. Open the Trackr app → Map tab → vehicle marker should be moving in real-time.

## Troubleshooting

| Problem | Fix |
|---|---|
| `No Firebase credentials found` | Check `FIREBASE_SERVICE_ACCOUNT_BASE64` is set correctly in Railway Variables |
| `Unknown IMEI — rejecting` | Register the IMEI in the app first (Add Vehicle → enter IMEI) |
| Tracker not connecting | Verify tracker SMS commands use correct Railway host/port |
| Zero coordinates in logs | Tracker has no GPS fix — move it outdoors |
| `ECONNREFUSED` in simulator | Server not running or wrong port |
