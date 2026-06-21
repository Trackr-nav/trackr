# Trackr 1.0 — Feature Documentation

## Overview
Trackr is a Flutter-based vehicle tracking application with a Tesla-inspired UI, Firebase backend, and a freemium model. It targets both individual vehicle owners and fleet managers.

---

## Authentication & User Management

- **Email/Password** sign-up and login with email verification requirement
- **Social Sign-In** — Google and Apple sign-in
- **Forgot Password** — email-based reset flow
- **Profile Management** — display name, photo URL, first/last name editing in Firestore
- **Face ID / 2FA toggles** — UI in place (AccountManagementScreen)

---

## Vehicle Management

- **Add Vehicle** — register a vehicle with VIN, engine number, make, model, year, license plate, and optional tracker IMEI (15-digit validated)
- **Dual Storage** — vehicles saved to both the user's private collection and the public searchable database
- **Vehicle Profile** — detailed view of specs, tracking status, and theft status
- **Trip History** — lists past trips ordered by end time, streams from Firestore (up to 100 trips)

---

## Real-Time Tracking & Map

- **Live GPS Map** — MapLibreGL-powered map showing real-time vehicle positions with dynamic markers
- **Vehicle Status Indicators** — moving, parked, alert, stolen states with distinct visuals
- **User Geolocation** — user's own position displayed on the map
- **Speed, Heading, Battery Level** — real-time telemetry fields per vehicle

---

## Halo Alert System (Stolen Vehicle Proximity Detection)

- **Proximity Monitoring** — continuous location tracking; triggers when within 20 meters of a known stolen vehicle
- **Geohash Queries** — uses geoflutterfire_plus for efficient radius searches
- **Periodic Checks** — proximity rechecked every 30 seconds
- **Alert Siren** — just_audio plays a siren sound at maximum volume
- **Push Notifications** — Firebase Cloud Messaging (FCM) sends alerts in foreground, background, and terminated states
- **HaloAlertScreen** — animated full-screen alert with action buttons
- **Sighting Reports** — community members can report sightings of stolen vehicles with geolocation confirmation

---

## Public Vehicle Search & Intelligence

- **VIN / Engine Number Lookup** — search across 250M+ public vehicle records
- **Multi-Field Search** — VIN, engine number, license plate across public, user, and global collections
- **Theft Status Display** — red gradient warning on vehicle profile if stolen
- **Recent Search History** — persisted locally and clearable
- **SearchResultsScreen & DetailedSearchResultsScreen** — rich result views

---

## Premium Analytics & Insights

- **Fleet Dashboard** — total vehicles, moving count, active alerts
- **Real-Time Performance Metrics** — speed, acceleration, fuel/battery
- **Historical Analysis** — activity trends by day of week
- **Predictive Insights** — generated recommendations from aggregated data
- **Time Period Selector** — Today, Week, Month, 3 Months
- **Data Caching** — 5-minute cache expiry for analytics queries

---

## Notifications & Alerts

- **Notification Types** — theft detection, amber alerts, maintenance, geofence breaches, ignition on/off, promotions, new features
- **Notification Preferences Screen** — per-type toggles persisted to Firestore
- **System Notification Status** — detects if system notifications are disabled, links to OS settings (iOS)
- **ActiveAlertsScreen** — live alert feed with filter chips by category

---

## Premium Subscription System

- **Google Play In-App Purchases** — monthly and yearly subscription plans
- **PaywallScreen** — animated upsell screen with feature comparison
- **Subscription Tracking** — expiry date stored in Firestore, checked on navigation
- **Premium Feature Gates** — restricted tabs/screens redirect to paywall
- **Hardcoded Dev Bypass** — emmanueladeleke239@gmail.com has permanent premium access

---

## User Profile & Settings

- **Profile Screen** — avatar, name, email, vehicle/alert/trip stats
- **Settings Screen** — theft alerts toggle, Face ID toggle, notification settings, app version, about/help links
- **Account Management** — edit name and email, sync to Firestore
- **Logout** from profile screen

---

## Help, Legal & About

- **Help & Support** — search bar, quick action grid (Report Theft, GPS Issues, Billing, Account), FAQ section
- **About Trackr** — brand description, mission statement, social media links
- **Terms of Service** and **Privacy Policy** — in-app document screens

---

## Design System

- **Tesla-Inspired UI** — electric blue primary (#2979FF), deep black backgrounds
- **Dark/Light Theme** — ThemeProvider with SharedPreferences persistence
- **Glass Morphism** — GlassContainer widget with blur and transparency
- **Lottie Animations** — used on splash and onboarding screens
- **Shimmer Loading** — skeleton loading states
- **Haptic Feedback** — on key interactions (e.g., sighting report confirmation)
- **Edge-to-Edge** rendering for Android 15+ compliance

---

## Navigation

- **GoRouter** with 30+ routes
- **ShellRoute** for persistent bottom navigation (Dashboard, Map, Vehicles, Profile)
- **AuthWrapper** — auto-routes based on auth state, email verification, and premium status
- **Public routes** accessible without login (search, vehicle lookup, sighting report)

---

## Platform Support

| Platform | Status                        |
|----------|-------------------------------|
| Android  | Full support + Google Play billing |
| iOS      | Full support + Apple Sign-In  |
| Web      | Placeholder                   |

---

Total Screens: ~37 | Services: 12 | Key Widgets: 12
