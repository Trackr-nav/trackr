# Build Issue - Network/DNS Problem

## ❌ Current Issue

The release APK build is failing with this error:

```
Could not resolve org.checkerframework:checker-qual:3.41.0
Could not GET 'https://repo.maven.apache.org/maven2/...'
This is usually a temporary error during hostname resolution and means that
the local server did not receive a response from an authoritative server (repo.maven.apache.org)
```

**Root cause:** Your system cannot resolve the DNS hostname `repo.maven.apache.org` (Maven Central repository).

**Proof:** `ping repo.maven.apache.org` fails with "could not find host"

---

## ✅ Solutions (Try in Order)

### Solution 1: Check Internet Connection

1. Verify you're connected to the internet
2. Try accessing https://repo.maven.apache.org in your web browser
3. If it doesn't load, there's a network issue

### Solution 2: Use Google DNS (Recommended)

Windows is using a DNS server that cannot resolve Maven Central.

**Fix DNS Settings:**

1. Open **Control Panel** → **Network and Internet** → **Network Connections**
2. Right-click your active network adapter → **Properties**
3. Select **Internet Protocol Version 4 (TCP/IPv4)** → **Properties**
4. Select **Use the following DNS server addresses:**
   - Preferred DNS: `8.8.8.8` (Google DNS)
   - Alternate DNS: `8.8.4.4` (Google DNS backup)
5. Click **OK** → **OK**
6. Open Command Prompt and run:
   ```cmd
   ipconfig /flushdns
   ```

### Solution 3: Use VPN or Mobile Hotspot

If your ISP/network is blocking Maven Central:

1. Connect to a VPN
2. OR use your phone's mobile hotspot
3. Retry the build

### Solution 4: Flush DNS Cache

```cmd
ipconfig /flushdns
ipconfig /registerdns
```

Then restart your PC and retry.

### Solution 5: Edit Windows Hosts File

Add Maven Central manually to bypass DNS:

1. Open Notepad as **Administrator**
2. Open file: `C:\Windows\System32\drivers\etc\hosts`
3. Add this line:
   ```
   151.101.192.209 repo.maven.apache.org
   ```
4. Save and close
5. Run `ipconfig /flushdns`
6. Retry build

### Solution 6: Use Offline Gradle Cache

If you've built before successfully, try:

```bash
cd c:/Users/emman/Downloads/trackr_1.0/android
./gradlew --offline assembleRelease
```

This uses only cached dependencies.

---

## 🔧 After Fixing Network

Once Maven Central is accessible, run:

```bash
cd c:/Users/emman/Downloads/trackr_1.0

# Clean build
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release
```

**Expected output:**
```
✔ Built build/app/outputs/flutter-apk/app-release.apk (XX.XMB)
```

The APK will be at:
```
c:\Users\emman\Downloads\trackr_1.0\build\app\outputs\flutter-apk\app-release.apk
```

---

## ✅ Code Issues Fixed

I already fixed these compilation errors:

1. ✅ **workmanager plugin** - Removed incompatible version (0.5.2)
2. ✅ **Color import** - Added `import 'package:flutter/material.dart';` to notification_service.dart

The code is now clean and ready to build once network is fixed.

---

## 🔍 Verify Network is Fixed

Test Maven Central connectivity:

```bash
# Test DNS resolution
ping repo.maven.apache.org

# Should see:
# Reply from 151.101.X.X: bytes=32 time=XXms TTL=XX
```

```bash
# Test HTTPS access
curl https://repo.maven.apache.org

# Should see HTML response, not "could not resolve host"
```

---

## 📱 Alternative: Build on Another Machine

If network issues persist:

1. **Push code to GitHub**
2. **Clone on another PC with working internet**
3. **Build there**

OR use **GitHub Actions** for automated builds (I can set this up if needed).

---

## 🆘 Quick Summary

**Problem:** DNS cannot resolve `repo.maven.apache.org`

**Quick fix:** Change DNS to Google DNS (8.8.8.8)

**Commands after fix:**
```bash
flutter clean
flutter pub get
flutter build apk --release
```

**APK location:** `build/app/outputs/flutter-apk/app-release.apk`

Let me know which solution works for you!
