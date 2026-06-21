# Firebase Email Verification Template

## Copy this into Firebase Console

**Navigation:** Firebase Console → Authentication → Templates → Email verification → Edit

---

### Template Configuration

#### From Name
```
Trackr
```

#### From Email
```
noreply@trackr-fdd84.firebaseapp.com
```
*(Update to your custom domain once configured)*

#### Email Subject
```
Verify your Trackr account
```

---

### Email Body (HTML)

```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #333;
      max-width: 600px;
      margin: 0 auto;
      padding: 20px;
      background-color: #f4f4f4;
    }
    .container {
      background-color: #ffffff;
      border-radius: 8px;
      padding: 30px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
    }
    .header {
      text-align: center;
      margin-bottom: 30px;
    }
    .logo {
      font-size: 32px;
      font-weight: bold;
      color: #4f46e5;
      margin-bottom: 10px;
    }
    .button {
      display: inline-block;
      padding: 14px 28px;
      background-color: #4f46e5;
      color: #ffffff;
      text-decoration: none;
      border-radius: 6px;
      font-weight: 600;
      margin: 20px 0;
      text-align: center;
    }
    .button:hover {
      background-color: #4338ca;
    }
    .footer {
      margin-top: 30px;
      padding-top: 20px;
      border-top: 1px solid #e5e7eb;
      font-size: 14px;
      color: #6b7280;
      text-align: center;
    }
    .support-link {
      color: #4f46e5;
      text-decoration: none;
    }
    .info-box {
      background-color: #fef3c7;
      border-left: 4px solid #f59e0b;
      padding: 15px;
      margin: 20px 0;
      border-radius: 4px;
    }
    .expiry {
      color: #dc2626;
      font-weight: 600;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="logo">🚗 Trackr</div>
      <p style="margin: 0; color: #6b7280;">Vehicle Tracking Made Simple</p>
    </div>

    <h1 style="color: #111827; margin-bottom: 10px;">Welcome to Trackr!</h1>
    
    <p>Hi there,</p>
    
    <p>Thanks for signing up! We're excited to help you track and manage your vehicles.</p>

    <div class="info-box">
      <strong>⚠️ Can't find this email?</strong><br>
      Check your spam or junk folder. You can also add this email to your contacts to ensure future emails from Trackr reach your inbox.
    </div>

    <p>To get started, please verify your email address by clicking the button below:</p>

    <div style="text-align: center;">
      <a href="%LINK%" class="button">Verify Email Address</a>
    </div>

    <p style="margin-top: 25px;">Or copy and paste this link into your browser:</p>
    <p style="background-color: #f3f4f6; padding: 12px; border-radius: 4px; word-break: break-all; font-size: 13px;">%LINK%</p>

    <p class="expiry">⏰ This link will expire in 24 hours for security reasons.</p>

    <hr style="border: none; border-top: 1px solid #e5e7eb; margin: 30px 0;">

    <h3 style="color: #111827;">What's Next?</h3>
    <p>After verifying your email, you can:</p>
    <ul style="color: #4b5563;">
      <li>Add your vehicles</li>
      <li>Start tracking their location</li>
      <li>Set up maintenance reminders</li>
      <li>Receive instant alerts</li>
    </ul>

    <div style="background-color: #f9fafb; padding: 15px; border-radius: 4px; margin: 25px 0;">
      <p style="margin: 0; font-size: 14px; color: #4b5563;">
        <strong>Didn't sign up for Trackr?</strong><br>
        You can safely ignore this email. No account will be created without your verification.
      </p>
    </div>

    <div class="footer">
      <p style="margin: 5px 0;">
        <strong>Need help?</strong>
      </p>
      <p style="margin: 5px 0;">
        Reply to this email or visit our <a href="https://trackr.app/support" class="support-link">support center</a>
      </p>
      <p style="margin: 15px 0 5px 0; font-size: 12px; color: #9ca3af;">
        This is an automated message from Trackr.<br>
        © 2024 Trackr. All rights reserved.
      </p>
    </div>
  </div>
</body>
</html>
```

---

### Plain Text Version

```
Hi there!

Thanks for signing up for Trackr! We're excited to have you on board.

Can't find this email?
Check your spam or junk folder. You can also add this email to your contacts to ensure future emails from Trackr reach your inbox.

To get started, please verify your email address:
%LINK%

Or copy and paste this link into your browser:
%LINK%

⏰ This link will expire in 24 hours for security reasons.

What's Next?
After verifying your email, you can:
- Add your vehicles
- Start tracking their location
- Set up maintenance reminders
- Receive instant alerts

Didn't sign up for Trackr?
You can safely ignore this email. No account will be created without your verification.

Need help?
Reply to this email or visit our support center: https://trackr.app/support

This is an automated message from Trackr.
© 2024 Trackr. All rights reserved.
```

---

## Action URL

**In Firebase Console, update the Action URL to:**
```
https://trackr.app/__/auth/action
```
*(Replace with your actual domain)*

---

## Tips for Better Deliverability

1. **Personalize:** Consider using dynamic content with user's name
2. **Authenticate Domain:** Follow EMAIL_SETUP_GUIDE.md
3. **Test First:** Send a test email to yourself before going live
4. **Monitor:** Check spam rates and adjust content if needed
5. **Whitelist:** Ask users to add your email to their contacts

---

## Update Firestore Rules (if needed)

Make sure users can update their email verification status in Firestore.

Good luck! 🚀











