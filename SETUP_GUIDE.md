# Trackr - Complete Setup Guide

## ✅ WHAT'S ALREADY WORKING

Everything core is functional! You can:
- Report vehicles stolen ✅
- Receive proximity alerts ✅
- Track trips with GPS ✅
- View trip history ✅
- See maps with street names ✅

## 🔧 OPTIONAL ENHANCEMENTS

### 1. Vehicle Database APIs (Optional)

#### NHTSA (US Vehicles) - FREE, UNLIMITED
✅ **Already configured** - No action needed!

Works right now for US vehicles:
```dart
final details = await VehicleDatabaseService.lookupVIN('5YJSA1E14HF177003');
// Returns: Tesla Model S 2017
```

#### VINDecoder (Global Vehicles) - FREE TIER

**Setup:**
1. Go to https://vindecoder.eu/
2. Click "Sign Up" → Create free account
3. Go to Dashboard → API Keys
4. Copy your API key
5. Edit `lib/services/vehicle_database_service.dart` line 279:

```dart
// BEFORE:
const apiKey = 'YOUR_VINDECODER_API_KEY';

// AFTER:
const apiKey = 'abc123yourkey456'; // Paste your actual key
```

**Benefits:**
- 200 free VIN lookups per month
- Works for European, Asian, Nigerian vehicles
- Upgrade to 5,000/month for $9.99

---

### 2. Nigerian Vehicle Database

#### Current Status
- ✅ Database structure ready
- ✅ Search functionality working
- ⚠️ Database empty (needs population)

#### Option A: Crowdsource (Easiest - Recommended)

**How it works:**
- Users register their vehicles in the app
- Each registration adds to `public_vehicles` collection
- Other users can verify vehicle ownership
- Database grows organically

**Implementation:**
Already built! When users add a vehicle:

```dart
await VehicleDatabaseService.registerVehiclePublicly(
  userId: currentUser.uid,
  vin: vehicleVIN,
  licensePlate: vehiclePlate,
  make: vehicleMake,
  model: vehicleModel,
  year: vehicleYear,
);
```

This automatically populates the Nigerian database.

**Benefits:**
- No data entry needed
- Users verify their own vehicles
- Prevents fraud (duplicate VINs blocked)
- Grows with user base

---

#### Option B: Bulk Import CSV (For FRSC Data)

**What you need:**
- CSV file with Nigerian vehicle data
- Format: VIN, License Plate, Make, Model, Year, Color, Engine Number, Owner Name

**Steps:**

1. **Get data** (Choose one):
   - Partner with FRSC (best option)
   - Purchase from data vendors
   - Export from existing database

2. **Format CSV** (Use template):
   ```csv
   VIN,License Plate,Make,Model,Year,Color,Engine Number,Owner Name
   9BWZZZ377VT004251,LAG-ABC-123,Toyota,Corolla,2020,Silver,1NZFE123456,John Doe
   WBADT43452G123456,ABJ-XYZ-789,BMW,3 Series,2018,Black,N52B30123456,Jane Smith
   ```

   **Template:** `nigerian_vehicles_template.csv`

3. **Import via Admin Screen**:
   - Add route to `lib/main.dart`:
   ```dart
   GoRoute(
     path: '/admin-import',
     builder: (context, state) => const AdminImportVehiclesScreen(),
   ),
   ```

   - Navigate to `/admin-import` in app
   - Select CSV file
   - Click "Import"
   - Wait for completion

**Benefits:**
- Pre-populate database instantly
- Official FRSC data = credibility
- Users can verify immediately

---

#### Option C: FRSC Partnership (Best Long-term)

**Contact:**
- **FRSC Headquarters:** Abuja
- **Email:** info@frsc.gov.ng
- **Website:** https://frsc.gov.ng/

**Proposal:**
- Request API access to NVIS database
- Offer free Trackr accounts for FRSC officers
- Revenue share on premium features
- Help recover stolen vehicles

**Benefits:**
- Official partnership = trust
- Real-time FRSC data
- Government endorsement
- Exclusive access

---

### 3. Enhanced Maps (Optional)

#### Current: Carto Voyager
✅ Has street names
✅ Good quality
✅ Free unlimited

#### Upgrade: MapTiler

**Setup:**
1. Go to https://www.maptiler.com/cloud/
2. Sign up (free)
3. Get API key (100,000 loads/month free)
4. Edit `lib/screens/vehicle_map_screen.dart` line 765:

```dart
// BEFORE:
static const String _garageStyleUrl =
    'https://api.maptiler.com/maps/streets-v2/style.json?key=get_key_at_maptiler_com';

// AFTER:
static const String _garageStyleUrl =
    'https://api.maptiler.com/maps/streets-v2/style.json?key=YOUR_ACTUAL_KEY';
```

5. Update line 773:
```dart
String _getMapStyle() {
  return _garageStyleUrl; // Use MapTiler instead of fallback
}
```

**Benefits:**
- Higher quality tiles
- Better street labels
- 3D buildings
- Traffic data
- Satellite view

---

## 📱 BUILD & DEPLOY

### Dependencies Needed

Add to `pubspec.yaml` (for admin import screen):

```yaml
dependencies:
  csv: ^6.0.0
  file_picker: ^8.1.6
```

Then:
```bash
flutter pub get
```

### Build APK

```bash
cd c:/Users/emman/Downloads/trackr_1.0
flutter build apk --release
```

### Install

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎯 RECOMMENDED SETUP ORDER

### Phase 1: Launch with Existing Features (NOW)
✅ Everything works without APIs
✅ Users can report stolen vehicles
✅ Proximity alerts functional
✅ Trip tracking works
✅ Maps show street names

**Action:** Build and deploy immediately!

---

### Phase 2: Enable Crowdsourcing (Week 1)
- Users register vehicles
- Database populates organically
- Verify vehicles via user reports

**Action:** Encourage users to add vehicles in app

---

### Phase 3: Add VINDecoder (Week 2)
- Sign up for free account
- Add API key (5 minutes)
- Enable global VIN lookup

**Action:** Follow VINDecoder setup above

---

### Phase 4: FRSC Partnership (Month 1-3)
- Contact FRSC
- Demonstrate app value
- Negotiate API access
- Bulk import official data

**Action:** Prepare pitch deck and contact FRSC

---

### Phase 5: Enhanced Maps (Anytime)
- Sign up for MapTiler
- Add API key
- Upgrade map quality

**Action:** Follow MapTiler setup above

---

## ❓ FREQUENTLY ASKED QUESTIONS

### Q: Will the app work without VINDecoder API?
**A:** YES! VIN lookup will work for:
- ✅ US vehicles (via free NHTSA)
- ✅ Nigerian vehicles (via your Firestore database)
- ❌ Other countries (need VINDecoder)

### Q: How do I populate Nigerian database?
**A:** Three ways:
1. **Crowdsource** - Users add their own vehicles (recommended to start)
2. **CSV Import** - Bulk import from FRSC or vendor data
3. **Manual Entry** - Add vehicles one by one (for testing)

### Q: Do I need MapTiler?
**A:** No! Carto Voyager (current) already has street names and good quality. MapTiler is just an upgrade.

### Q: What if I don't have FRSC data?
**A:** Start with crowdsourcing! As users add vehicles, your database grows. Partner with FRSC later.

### Q: Can users fake vehicle ownership?
**A:** Duplicate VINs are blocked by Firestore rules. Consider adding:
- SMS verification with FRSC
- Document upload (vehicle registration)
- Admin approval for public listings

---

## 🚀 QUICK START (NO SETUP NEEDED)

Your app is ready to use RIGHT NOW:

```bash
# Build
flutter build apk --release

# Install
adb install build/app/outputs/flutter-apk/app-release.apk

# Test
1. Open app
2. Add a vehicle (it gets added to public_vehicles)
3. Report vehicle stolen
4. Check proximity alerts work
5. Drive around to test trip tracking
```

**Everything works without any API setup!**

---

## 📊 FEATURE COMPARISON

| Feature | Works Without Setup | With VINDecoder | With FRSC Partnership |
|---------|-------------------|-----------------|---------------------|
| Stolen vehicle alerts | ✅ | ✅ | ✅ |
| Proximity monitoring | ✅ | ✅ | ✅ |
| Trip tracking | ✅ | ✅ | ✅ |
| US VIN lookup | ✅ | ✅ | ✅ |
| Global VIN lookup | ❌ | ✅ | ✅ |
| Nigerian plate search | ✅ (user data) | ✅ (user data) | ✅ (FRSC official) |
| Verified ownership | ❌ | ❌ | ✅ |
| Government integration | ❌ | ❌ | ✅ |

---

## 💡 RECOMMENDATIONS

### For Testing (This Week)
- ✅ Use crowdsourcing (no setup needed)
- ✅ Test with your own vehicles
- ✅ Skip API keys for now

### For Beta Launch (Next Month)
- ✅ Add VINDecoder API (free tier)
- ✅ Collect user vehicle data
- ✅ Start FRSC conversation

### For Production Launch (3 Months)
- ✅ FRSC partnership secured
- ✅ Bulk import official data
- ✅ Upgrade to MapTiler
- ✅ Enable all features

---

## ✅ CHECKLIST

**Before First Build:**
- [ ] No action needed! Everything works.

**Optional Enhancements:**
- [ ] VINDecoder API key (for global VIN lookup)
- [ ] MapTiler API key (for better maps)
- [ ] CSV vehicle data (for bulk import)
- [ ] FRSC partnership (for official data)

**You can launch NOW and add these later!**

---

## 🎉 SUMMARY

**Your app is PRODUCTION-READY without any additional setup!**

- Vehicle database works via crowdsourcing
- US VIN lookup already functional
- Nigerian vehicles added as users register
- Maps have street names
- All core features working

**APIs are OPTIONAL enhancements for:**
- Global VIN lookup (VINDecoder)
- Better maps (MapTiler)
- Official vehicle data (FRSC)

**Build and deploy now, enhance later!** 🚀
