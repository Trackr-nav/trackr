# Google Play Console Data Safety Section - Complete Guide for Trackr

This guide provides step-by-step instructions for completing the Data Safety section in Google Play Console to address all compliance issues.

## Quick Reference: Privacy Policy URL

**Privacy Policy URL to use in Play Console:**
```
https://trackr.imagyn.tech/privacy-policy.html
```

> **Action Required:** Upload the `privacy-policy.html` file to your website at this URL before submitting to Play Console.

---

## Section 1: Data Collection and Security

### Does your app collect or share any of the required user data types?
**Answer:** YES

### Is all of the user data collected by your app encrypted in transit?
**Answer:** YES
(Firebase uses HTTPS/TLS encryption)

### Do you provide a way for users to request that their data is deleted?
**Answer:** YES
(Users can email Trackr.nav@gmail.com to request deletion)

---

## Section 2: Data Types Collected

### **Location** ✓
- [x] **Approximate location**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality**

- [x] **Precise location**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality** (vehicle tracking)

### **Personal Info** ✓
- [x] **Name**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality, Account management**

- [x] **Email address**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality, Account management, Fraud prevention**

- [x] **User IDs**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality, Account management**

### **Financial Info** ✓
- [x] **Purchase history**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: NO (only for premium users)
  - Purpose: **App functionality**

> **Note:** Payment card details are NOT collected directly - they're processed by Google Play/Apple IAP

### **Photos and Videos** ✓
- [x] **Photos**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: NO
  - Purpose: **App functionality** (vehicle documentation)

### **Files and Docs** ✓
- [x] **Files and docs**
  - Collected: YES (vehicle-related images)
  - Shared: NO
  - Ephemeral: NO
  - Required: NO
  - Purpose: **App functionality**

### **App Activity** ✓
- [x] **App interactions**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: NO
  - Purpose: **Analytics, App functionality**

### **Device or other IDs** ✓
- [x] **Device or other IDs**
  - Collected: YES
  - Shared: NO
  - Ephemeral: NO
  - Required: YES
  - Purpose: **App functionality, Analytics, Fraud prevention**

---

## Section 3: Data Sharing

### Do you share user data with third parties?
**Answer:** YES (with service providers only)

### Third-party service providers that receive data:
1. **Firebase/Google Cloud Platform**
   - Data types shared: All collected data types
   - Purpose: App infrastructure, authentication, database
   - Company: Google LLC

2. **Google ML Kit**
   - Data types shared: Photos (VIN images - processed on-device)
   - Purpose: VIN scanning
   - Company: Google LLC

3. **Payment Processors (Google Play Billing)**
   - Data types shared: Purchase history
   - Purpose: Payment processing
   - Company: Google LLC

4. **Google Maps Platform**
   - Data types shared: Location data (for map display)
   - Purpose: Map rendering, geocoding, navigation
   - Company: Google LLC

### New SDKs Detected (Address the "New SDK Detected" warning):
- Firebase Core SDK
- Firebase Auth SDK
- Cloud Firestore SDK
- Firebase Storage SDK
- Google ML Kit SDK
- Google Maps SDK
- In-App Purchase SDK (Google Play Billing)
- Google Sign-In SDK
- Sign in with Apple SDK
- Lottie SDK (animations - no data collection)
- Cached Network Image (image caching - no data collection)

### New API Endpoints Detected (Address the "New endpoint detected" warning):
- firestore.googleapis.com (Cloud Firestore database)
- identitytoolkit.googleapis.com (Firebase Authentication)
- firebasestorage.googleapis.com (Cloud Storage for vehicle photos)
- maps.googleapis.com (Google Maps display)
- places.googleapis.com (Google Places/Geocoding)

**Note:** These are standard Firebase and Google Maps endpoints used for core app functionality.

### New Data Types Detected (Address the "New data type detected" warning):
- Vehicle analytics data (trip history, fuel efficiency, driving patterns)
- Geofence data (user-defined alert zones)
- Alert notifications (geofence violations, speed alerts, etc.)
- Vehicle telemetry (speed, fuel level, battery level)

**Important:** All these data types should be disclosed under "App Activity" and "Location" categories in the Data Safety form.

### New Permissions Detected (Address the "New permission detected" warning):
If Google detects new permissions in this version, it's likely:
- ACCESS_BACKGROUND_LOCATION (if previously not declared)
- READ_MEDIA_IMAGES (Android 13+ replacement for READ_EXTERNAL_STORAGE)
- CAMERA (if added in this version)

**Action:** Ensure all permissions are properly justified in the "Permissions" section of Play Console.

### Important: Check the box that says:
- [x] "Data is processed ephemerally" - NO
- [x] "Data is transferred using encryption (e.g., TLS)" - YES
- [x] "Users can request data to be deleted" - YES

---

## Section 4: Data Usage and Handling

For each data type, specify:

### **All data is:**
- Used for **App functionality**
- Transferred **encrypted in transit**
- Users can **request deletion**

### **All data is NOT:**
- Sold to third parties
- Used for advertising
- Used for marketing purposes (except opt-in emails)

---

## Section 5: Specific Compliance Declarations

### Privacy Policy Must Include (✓ = Addressed in PRIVACY_POLICY.md):

✓ **Data collection disclosure**
- What data is collected
- How it's used
- When it's collected

✓ **Precise location disclosure**
- Clearly states we collect precise location
- Explains it's for vehicle tracking
- Notes background location usage

✓ **Sensitive data disclosure**
- VIN numbers (sensitive personal information)
- Payment information
- Biometric data (if using device authentication)

✓ **Legal basis for processing (GDPR)**
- Contract performance
- Consent
- Legitimate interests
- Legal obligation

✓ **GDPR compliance (EU users)**
- All user rights listed
- Supervisory authority contact info
- How to lodge a complaint

✓ **CCPA compliance (California users)**
- Right to know
- Right to delete
- Right to opt-out
- We do NOT sell data (explicitly stated)

✓ **VCDPA compliance (Virginia users)**
- All Virginia-specific rights
- How to exercise rights

✓ **LGPD compliance (Brazilian users)**
- All Brazilian user rights
- ANPD contact information

✓ **CCPA for Kids (if applicable)**
- App not intended for users under 18

✓ **Controller information**
- Company name: TRACKR
- Address: 10 Modupe St, Idimu, Lagos 102213, Lagos, Nigeria
- Email: Trackr.nav@gmail.com

✓ **Data Protection Officer**
- Name: Ifeoluwa Adeleke
- Email: Adelekeifeoluwaf@gmail.com

✓ **Right to lodge complaint**
- Supervisory authorities for EU, UK, California, Brazil, Nigeria

✓ **How to opt-out**
- Detailed opt-out instructions for:
  - Location tracking
  - Analytics
  - Marketing communications
  - Data sharing
  - Account deletion

✓ **Data sharing disclosure**
- Explicitly states we share data with service providers
- Lists all service providers (Firebase, ML Kit, Payment processors)
- States we do NOT sell data

---

## Section 6: App Content Rating

### Does your app contain ads?
**Answer:** NO

### Target audience
- Primary: Adults (18+)
- Not designed for children

---

## Section 7: Permissions Justification

When asked to justify permissions in Play Console, use these explanations:

### **ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION**
**Justification:**
"This app is a vehicle tracking application. Location permissions are required for our core functionality: tracking vehicle location in real-time, displaying vehicle location history, and providing location-based alerts. Users explicitly register their vehicles for tracking purposes."

### **ACCESS_BACKGROUND_LOCATION**
**Justification:**
"Background location access is essential for continuous vehicle tracking when the app is not in active use. This allows users to track their vehicles 24/7 for security, theft prevention, and fleet management purposes. This is a primary feature prominently disclosed to users."

### **CAMERA**
**Justification:**
"Camera permission is used for scanning Vehicle Identification Numbers (VIN) using ML Kit for quick vehicle registration. This feature is optional - users can manually enter VIN if they choose not to grant camera permission."

### **READ_EXTERNAL_STORAGE / READ_MEDIA_IMAGES**
**Justification:**
"Storage/media permissions allow users to select photos from their gallery to document their vehicles (photos of vehicle exterior, interior, VIN plate, etc.). This helps users maintain comprehensive vehicle records within the app."

### **WRITE_EXTERNAL_STORAGE**
**Justification:**
"Write storage permission (Android 9 and below only) allows users to save vehicle-related photos and documents to their device."

---

## Section 8: Additional Disclosures Needed

### In Play Console App Content section, you must also declare:

1. **Government Requests for User Data**
   - You must respond to whether you'll disclose user data to government
   - **Answer:** "Yes, only when legally required by valid court order or legal process"

2. **Data Retention and Deletion Policy**
   - Stated in privacy policy: 30 days after account deletion request

3. **Third-party Code / SDKs**
   - Firebase SDK
   - Google ML Kit
   - In-App Purchase libraries
   - Google Sign-In / Apple Sign-In

---

## Section 9: Store Listing Updates

### Update your app description to include:

Add a "Privacy & Security" section in your long description:

```
🔒 PRIVACY & SECURITY

Your privacy matters to us. Trackr:
• Never sells your personal data
• Encrypts all data in transit and at rest
• Gives you full control over your data
• Complies with GDPR, CCPA, VCDPA, and LGPD
• Allows you to delete your account and data anytime

Read our full Privacy Policy: https://trackr.imagyn.tech/privacy-policy.html
Contact our Data Protection Officer: Adelekeifeoluwaf@gmail.com
```

---

## Section 10: Important Next Steps

### Before submitting your app update:

1. **Upload Privacy Policy to Website**
   - Upload `privacy-policy.html` to: https://trackr.imagyn.tech/privacy-policy.html
   - Ensure it's publicly accessible
   - Verify the URL works in an incognito browser

2. **Update In-App Privacy Policy Link**
   - ✅ Already completed! Privacy Policy links added to:
     - Settings/Profile screen
     - Login screen
     - Register screen
   - All links point to: https://trackr.imagyn.tech/privacy-policy.html

3. **Add Privacy Policy to Sign-Up Flow**
   - ✅ Already completed! Register screen includes:
     "By signing up, you agree to our [Privacy Policy](https://trackr.imagyn.tech/privacy-policy.html)"

4. **Test Data Deletion**
   - Ensure you have a process to handle deletion requests sent to Trackr.nav@gmail.com
   - Document the process internally
   - Set up an email filter/label for "Data Deletion Request"

5. **Update Store Listing**
   - Add privacy statement to app description
   - Ensure screenshots don't show any personal data
   - Update promotional materials if needed

6. **Complete Play Console Questionnaire**
   - Answer all Data Safety questions using this guide
   - Double-check all selections before saving
   - Preview how it will appear to users

---

## Section 11: Common Mistakes to Avoid

❌ **DON'T:**
- Say you don't collect location when you do
- Forget to mention background location tracking
- Omit VIN numbers from sensitive data disclosure
- Leave out any data sharing with Firebase
- Say data is not shared with third parties (Firebase is a third party)
- Forget to mention service providers in privacy policy

✅ **DO:**
- Be completely transparent about all data collected
- Explain WHY you need each permission
- Make privacy policy easy to find and read
- Provide clear contact information
- Honor data deletion requests promptly
- Keep privacy policy updated when app changes

---

## Section 12: Addressing Specific Issues from Screenshots

Based on the compliance issues you received:

### Issue: "Explaining the right to lodge complaint"
**Fixed:** Privacy Policy Section 8 explicitly states users can file complaints with supervisory authorities and provides links.

### Issue: "Legal basis for processing"
**Fixed:** Privacy Policy Section 4 explains legal basis under GDPR (contract, consent, legitimate interest, legal obligation).

### Issue: "Accurately disclosing what you collect"
**Fixed:** Privacy Policy Section 3 comprehensively lists all data types collected, including precise location and sensitive information.

### Issue: "Minimize camera permission"
**Fixed:**
- AndroidManifest.xml marks camera as optional
- Privacy Policy states camera is optional
- Play Console declaration should mark as "Not required"

### Issue: "Minimize media file permissions"
**Fixed:**
- Privacy Policy explains photos are optional
- Only collected when user chooses to add vehicle photos
- maxSdkVersion limits applied

### Issue: "Minimize External Storage permission"
**Fixed:**
- maxSdkVersion="32" for READ_EXTERNAL_STORAGE
- Uses scoped storage on Android 10+
- Privacy Policy explains limited use case

### Issue: "Referencing GDPR rights"
**Fixed:** Privacy Policy Section 7.1 lists all GDPR rights with supervisory authority links.

### Issue: "Referencing LGPD rights"
**Fixed:** Privacy Policy Section 7.4 lists all LGPD rights for Brazilian users.

### Issue: "Referencing CCPA rights"
**Fixed:** Privacy Policy Section 7.2 lists all CCPA rights including explicit "we don't sell data" statement.

### Issue: "Referencing VCDPA rights"
**Fixed:** Privacy Policy Section 7.3 lists all Virginia consumer rights.

### Issue: "Right to know about data sharing"
**Fixed:** Privacy Policy Section 6.5 explicitly states users have right to know about data sharing and how to request this information.

### Issue: "How to opt-out of data sale/targeted ads"
**Fixed:** Privacy Policy Section 9 provides comprehensive opt-out instructions, explicitly stating we don't sell data or do targeted ads.

### Issue: "Controller name"
**Fixed:** Privacy Policy Section 2 provides complete controller information (TRACKR, address, email).

### Issue: "Data Protection Officer"
**Fixed:** Privacy Policy Section 2 provides DPO name and email (Ifeoluwa Adeleke, Adelekeifeoluwaf@gmail.com).

### Issue: "Disclosing Precise Location collection"
**Fixed:** Privacy Policy Section 3.2 specifically highlights "precise location data" collection with detailed explanation.

### Issue: "Disclosing Sensitive Personal Information"
**Fixed:** Privacy Policy Section 3.3 explicitly lists VIN numbers, payment info, and biometric data as sensitive information.

---

## Need Help?

If you have questions while filling out the Data Safety section:
1. Email: Trackr.nav@gmail.com
2. Reference this guide
3. Google Play Console Help: https://support.google.com/googleplay/android-developer/answer/10787469

**Important:** After submitting, it may take 1-3 days for Google to review your Data Safety declarations. Monitor your Play Console for any follow-up questions.
