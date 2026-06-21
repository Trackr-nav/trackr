# Email Setup Guide for Trackr

## Problem
Verification emails are going to spam due to generic sender address and lack of domain authentication.

## Solution
Configure a custom sender email address with proper domain authentication in Firebase.

---

## Step 1: Get a Domain (if you don't have one)

If you already have a domain (e.g., trackr.app), skip to Step 2.

Options for buying a domain:
- **Namecheap** ($8-15/year): https://www.namecheap.com/
- **Google Domains** ($12/year): https://domains.google/
- **GoDaddy** ($10-20/year): https://www.godaddy.com/

---

## Step 2: Configure Firebase Custom Domain

### A. Open Firebase Console
1. Go to: https://console.firebase.google.com/project/trackr-fdd84/authentication/emails
2. Or navigate: **Authentication** → **Settings** → **Templates** → **Email verification**

### B. Customize Email Template
Click **Edit** on the Email verification template:

**From Name:** `Trackr` (or your app name)

**From Email:** Choose one:
- **Option 1 (Recommended):** Use your custom domain email
  - Format: `noreply@yourdomain.com` or `verify@yourdomain.com`
  - Example: `noreply@trackr.app`

- **Option 2 (Quick Setup):** Use Firebase default
  - Format: `noreply@trackr-fdd84.firebaseapp.com`
  - Note: Still needs DNS verification (Step 3)

**Email Subject:** 
```
Verify your Trackr account

**Action URL (Important):**
- Change from: `https://trackr-fdd84.firebaseapp.com/__/auth/action`
- Change to: `https://yourdomain.com/__/auth/action`
- Or your app's web URL if different

---

## Step 3: Verify Your Domain (Required)

### A. Add DNS Records to Your Domain

In your domain registrar's DNS settings, add these records:

#### 1. SPF Record (Prevents Email Spoofing)
**Type:** TXT  
**Host/Name:** `@` or blank (depending on your registrar)  
**Value:** 
```
v=spf1 include:_spf.google.com ~all
```

#### 2. DKIM Record (Email Authentication)
Get this from Firebase Console:

1. In Firebase Console, go to **Authentication** → **Settings** → **Authorized domains**
2. Click **Add a domain**
3. Enter your domain (e.g., `yourdomain.com`)
4. Firebase will provide you with a DKIM TXT record
5. Add this TXT record to your DNS:
   - **Type:** TXT
   - **Host/Name:** `default._domainkey` (or as provided by Firebase)
   - **Value:** (The record provided by Firebase)

#### 3. DMARC Record (Additional Protection)
**Type:** TXT  
**Host/Name:** `_dmarc`  
**Value:**
```
v=DMARC1; p=none; rua=mailto:admin@yourdomain.com
```

#### 4. Verify in Firebase
1. After adding DNS records, wait 5-30 minutes for propagation
2. Go back to Firebase Console → Authorized domains
3. Click **Verify domain**
4. Firebase will check your DNS records

---

## Step 4: Test Email Delivery

### A. Send Test Email
1. In Firebase Console, go to **Authentication** → **Templates**
2. Click **Test email** on the Email verification template
3. Enter your personal email
4. Check inbox (and spam folder) for the test email

### B. Check Email Reputation
Use these tools to verify your setup:
- **MXToolbox:** https://mxtoolbox.com/SuperTool.aspx?action=spf
- **DMARC Analyzer:** https://www.dmarcanalyzer.com/
- **Email Header Analyzer:** https://toolbox.googleapps.com/apps/checkmx/

---

## Step 5: Monitor Deliverability

### Important Metrics to Watch:
1. **Open Rates:** Should be 15-25%
2. **Spam Complaints:** Keep below 0.1%
3. **Bounce Rate:** Keep below 2%

---

## Quick Setup (Alternative)

If you don't have a domain yet, here's the quickest setup:

1. **Use Firebase's Default Domain:**
   - From Email: `noreply@trackr-fdd84.firebaseapp.com`
   - Update the email template with better content (see below)

2. **Wait for DNS verification** (automatic for firebaseapp.com)

3. **Test with real users**

---

## Email Template Improvements

Here's a better email template body for Firebase:

```
Hi there!

Thanks for signing up for Trackr! We're excited to have you on board.

To get started, please verify your email address by clicking the button below:

[Verify Email Button]

Or copy and paste this link into your browser:
[Verification Link]

This link will expire in 24 hours.

If you didn't sign up for Trackr, you can safely ignore this email.

Need help? Contact us at support@trackr.app

Best regards,
The Trackr Team
```

---

## Common Issues & Solutions

### Issue: Still going to spam
**Solutions:**
1. Ensure SPF, DKIM, and DMARC records are properly configured
2. Wait 24-48 hours for DNS propagation
3. Add a professional email signature
4. Use a consistent "From" name across all emails
5. Avoid spam trigger words in email content

### Issue: Can't verify domain
**Solutions:**
1. Check DNS records are correctly formatted (no extra spaces)
2. Wait 30 minutes for DNS propagation
3. Use `dig` or `nslookup` to verify records are live
4. Remove old/conflicting records

### Issue: Low deliverability
**Solutions:**
1. Gradually increase email volume (don't send too many at once)
2. Implement double opt-in where possible
3. Provide easy unsubscribe options
4. Monitor your domain's sender reputation

---

## Additional Resources

- [Firebase Email Templates Documentation](https://firebase.google.com/docs/auth/custom-email-handler)
- [SPF Record Setup Guide](https://support.google.com/a/answer/10684823)
- [DKIM Setup Guide](https://support.google.com/a/answer/174124)
- [Email Deliverability Best Practices](https://firebase.google.com/support/guides/auth-email-deliverability)

---

## Support

If you need help:
1. Check Firebase Console → Authentication → Emails
2. Check domain DNS settings
3. Test email delivery with multiple providers (Gmail, Outlook, etc.)
4. Monitor Firebase Console logs for email send errors

Good luck! 🚀











