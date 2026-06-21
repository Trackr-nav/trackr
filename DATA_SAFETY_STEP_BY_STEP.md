# Complete Step-by-Step Guide: Google Play Console Data Safety Form

## 📍 WHERE TO FIND THE DATA SAFETY FORM

### Step 1: Log into Google Play Console
1. Go to: https://play.google.com/console
2. Sign in with your developer account
3. You should see your app "Trackr" in the list

### Step 2: Navigate to Data Safety Section
```
Google Play Console
  └── Select "Trackr" app
      └── Click "Policy" in the left sidebar (📋 icon)
          └── Click "Data safety"
```

**Visual Path:**
```
Home → All apps → Trackr → Policy → Data safety
```

---

## 🎯 COMPLETING THE DATA SAFETY FORM

The form has **multiple pages**. I'll walk you through each one.

---

## PAGE 1: PRIVACY POLICY URL

### What you'll see:
A field asking for your privacy policy URL.

### What to do:
1. **Enter this URL exactly:**
   ```
   https://trackr.imagyn.tech/privacy-policy.html
   ```

2. **IMPORTANT:** Before proceeding, verify this URL is live:
   - Open a new browser tab
   - Paste the URL
   - You should see your privacy policy HTML page
   - If it doesn't work, you need to upload `privacy-policy.html` to your website first

3. Click **"Next"**

---

## PAGE 2: DATA COLLECTION OVERVIEW

### Question 1: "Does your app collect or share any of the required user data types?"

**Your answer: YES**

### Question 2: "Is all of the user data collected by your app encrypted in transit?"

**Your answer: YES**
- (Because Firebase uses HTTPS/TLS encryption)

### Question 3: "Do you provide a way for users to request that their data is deleted?"

**Your answer: YES**
- (Users can delete their account in-app or email you)

Click **"Next"**

---

## PAGE 3: DATA TYPES - LOCATION

### You'll see a list of data categories. Click "**Location**"

### Select BOTH:
- ✅ **Approximate location**
- ✅ **Precise location**

### For EACH location type, answer these questions:

#### Approximate Location:
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"
  - (Although it's core functionality, users can choose not to track)

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality

#### Precise Location:
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality

Click **"Next"** when done with Location section.

---

## PAGE 4: DATA TYPES - PERSONAL INFO

### Click "**Personal info**" category

### Select THESE items:
- ✅ **Name**
- ✅ **Email address**
- ✅ **User IDs**

### For "Name":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Data collection is required (users can't turn off this data collection)"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality
  - ✅ Account management

### For "Email address":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Data collection is required (users can't turn off this data collection)"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality
  - ✅ Account management
  - ✅ Fraud prevention, security, and compliance

### For "User IDs":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Data collection is required (users can't turn off this data collection)"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality
  - ✅ Account management

Click **"Next"** when done with Personal Info section.

---

## PAGE 5: DATA TYPES - FINANCIAL INFO

### Click "**Financial info**" category

### Select:
- ✅ **Purchase history**

### For "Purchase history":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"
  - (Only premium users have purchase history)

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality

**NOTE:** You do NOT directly collect payment card details. Those are handled by Google Play Billing.

Click **"Next"** when done with Financial Info section.

---

## PAGE 6: DATA TYPES - PHOTOS AND VIDEOS

### Click "**Photos and videos**" category

### Select:
- ✅ **Photos**

### For "Photos":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality

Click **"Next"** when done with Photos section.

---

## PAGE 7: DATA TYPES - FILES AND DOCS

### Click "**Files and docs**" category

### Select:
- ✅ **Files and docs**

### For "Files and docs":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality

Click **"Next"** when done with Files section.

---

## PAGE 8: DATA TYPES - APP ACTIVITY

### Click "**App activity**" category

### Select:
- ✅ **App interactions**

### For "App interactions":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Users can choose whether this data is collected"

- **Why is this user data collected? (Select all that apply)**
  - ✅ Analytics
  - ✅ App functionality

Click **"Next"** when done with App Activity section.

---

## PAGE 9: DATA TYPES - DEVICE OR OTHER IDs

### Click "**Device or other IDs**" category

### Select:
- ✅ **Device or other IDs**

### For "Device or other IDs":
- **Is this data collected, shared, or both?**
  - Select: "Collected"

- **Is this data processed ephemerally?**
  - Select: "No"

- **Is collection of this data required or optional?**
  - Select: "Data collection is required (users can't turn off this data collection)"

- **Why is this user data collected? (Select all that apply)**
  - ✅ App functionality
  - ✅ Analytics
  - ✅ Fraud prevention, security, and compliance

Click **"Next"** when done with Device IDs section.

---

## PAGE 10: DATA SHARING WITH THIRD PARTIES

### Question: "Do you share any collected user data with third parties?"

**Your answer: YES**

### You'll be asked: "What third parties do you share data with?"

Select: **"Service providers"**

### Then you'll need to add service providers:

#### Service Provider 1: Google Cloud / Firebase

1. Click **"Add service provider"**
2. Fill in:
   - **Service provider name:** Google Cloud Platform / Firebase
   - **What data types are shared with this service provider?**
     - ✅ Approximate location
     - ✅ Precise location
     - ✅ Name
     - ✅ Email address
     - ✅ User IDs
     - ✅ Purchase history
     - ✅ Photos
     - ✅ Files and docs
     - ✅ App interactions
     - ✅ Device or other IDs

   - **Why is data shared with this service provider?**
     - ✅ App functionality
     - ✅ Analytics
     - ✅ Fraud prevention, security, and compliance

   - **Is data encrypted in transit?**
     - Select: "Yes"

3. Click **"Save"**

#### Service Provider 2: Google Maps Platform

1. Click **"Add service provider"**
2. Fill in:
   - **Service provider name:** Google Maps Platform
   - **What data types are shared with this service provider?**
     - ✅ Approximate location
     - ✅ Precise location

   - **Why is data shared with this service provider?**
     - ✅ App functionality

   - **Is data encrypted in transit?**
     - Select: "Yes"

3. Click **"Save"**

Click **"Next"** when you've added all service providers.

---

## PAGE 11: DATA USAGE AND HANDLING - REVIEW

### You'll see a summary of all your selections.

Review carefully:
- ✅ All data types you selected are listed
- ✅ Purposes are correct
- ✅ Required/Optional status is correct
- ✅ Third-party sharing is declared

### If everything looks correct, click **"Submit"**

---

## PAGE 12: ADDRESSING PERMISSION WARNINGS

After submitting the Data Safety form, you need to address the blue/purple warnings from your screenshot.

### How to find Permission Justifications:

1. In Play Console, go to:
   ```
   Trackr → App content → Permissions
   ```

2. You'll see a list of permissions your app requests

3. For each permission that has a warning, click **"Manage"** or **"Provide justification"**

### Camera Permission Justification:

**Click on CAMERA permission → "Manage"**

In the text box, enter:
```
Camera permission is used for scanning Vehicle Identification Numbers (VINs)
using Google ML Kit for quick vehicle registration. This feature is optional -
users can manually enter VIN numbers if they choose not to grant camera access.
The camera is only activated when users explicitly tap the "Scan VIN" button.
```

### Photo/Media Permission Justification:

**Click on READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE → "Manage"**

In the text box, enter:
```
Media/photo permissions allow users to select vehicle photos from their device
gallery to document their tracked vehicles. This is an optional feature for
visual vehicle identification and record-keeping. Users can use all tracking
features without granting this permission.
```

### Background Location Justification:

**Click on ACCESS_BACKGROUND_LOCATION → "Manage"**

In the text box, enter:
```
Background location access is essential for continuous vehicle tracking when
the app is not actively in use. This allows users to track their vehicles 24/7
for security, theft prevention, and real-time location monitoring. This is a
core feature of our vehicle tracking application and is prominently disclosed
during app onboarding. Users can disable background tracking at any time in
app settings.
```

Click **"Save"** for each justification.

---

## ✅ FINAL CHECKLIST

Before you submit for review:

- [ ] Privacy policy URL is entered and working: https://trackr.imagyn.tech/privacy-policy.html
- [ ] All data types are declared (Location, Personal Info, Financial, Photos, Files, App Activity, Device IDs)
- [ ] Third-party service providers are listed (Firebase, Google Maps)
- [ ] All permissions have justifications (Camera, Photos, Background Location)
- [ ] Data Safety form shows "Completed" status
- [ ] You've clicked "Submit" on the Data Safety form

---

## 🚀 AFTER SUBMISSION

### What happens next:

1. **Google will review your declarations** (1-3 days)
2. They'll scan your APK/App Bundle to verify it matches your declarations
3. You'll receive one of these outcomes:
   - ✅ **Approved** - Issues resolved, app can be published
   - ⚠️ **Needs Changes** - Google will send specific feedback
   - ❌ **Rejected** - You'll need to make corrections

### If you get follow-up questions:

1. Check your email and Play Console notifications
2. Read the specific issue Google identified
3. Update your privacy policy or Data Safety form accordingly
4. Resubmit

---

## 🆘 TROUBLESHOOTING

### "I can't find the Data Safety section"
- Make sure you're in the right app (Trackr)
- Look for "Policy" in the left sidebar (not "App content")
- Try refreshing the page

### "The form won't let me proceed"
- Make sure all required questions are answered
- Check that your privacy policy URL is valid and publicly accessible
- Try using Chrome browser (Play Console works best in Chrome)

### "Google says my privacy policy doesn't match"
- Double-check that https://trackr.imagyn.tech/privacy-policy.html is live
- Verify it's the updated version with SDKs and endpoints listed
- Wait 24 hours for Google's cache to update

### "I'm getting errors when saving"
- Try clearing your browser cache
- Use an incognito window
- Make sure you're logged into the correct Google account

---

## 📞 NEED HELP?

If you get stuck at any step:

1. **Take a screenshot** of where you're stuck
2. **Note the exact error message** (if any)
3. **Email:** Trackr.nav@gmail.com with:
   - Screenshot
   - Error message
   - What step you're on

---

## 🎯 QUICK SUMMARY

**Total time needed:** 20-30 minutes

**Steps:**
1. Log into Play Console
2. Navigate to: Trackr → Policy → Data safety
3. Enter privacy policy URL
4. Answer questions about data collection (YES, YES, YES)
5. Declare all data types (Location, Personal Info, Financial, Photos, Files, App Activity, Device IDs)
6. Add service providers (Firebase, Google Maps)
7. Provide permission justifications (Camera, Photos, Background Location)
8. Submit and wait for Google's review

**Most important:**
- Be honest and complete in your declarations
- Make sure privacy policy URL is working
- Justify all permissions clearly

---

**You've got this! Follow each step carefully and you'll be done in no time.** 🚀
