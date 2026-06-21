# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Trackr is a Flutter vehicle tracking application with Firebase backend integration. The app follows a freemium model with premium features gated behind authentication and payment. The architecture is designed with a Tesla-inspired UI/UX and comprehensive vehicle management capabilities.

## Common Development Commands

### Flutter Commands
```bash
# Run the app in debug mode
flutter run

# Build APK for Android
flutter build apk

# Build for iOS (macOS only)
flutter build ios

# Run tests
flutter test

# Check for issues and analyze code
flutter analyze

# Clean build files
flutter clean

# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade
```

### Firebase Commands
```bash
# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Firestore indexes
firebase deploy --only firestore:indexes
```

## Architecture Overview

### App Structure
The app follows a layered architecture with clear separation of concerns:

- **`lib/main.dart`**: Entry point with Firebase initialization and GoRouter configuration
- **`lib/screens/`**: UI screens organized by functionality (premium vs public features)
- **`lib/widgets/`**: Reusable UI components including Tesla-inspired design elements
- **`lib/services/`**: Business logic and external API integrations
- **`lib/models/`**: Data models and Firestore schema definitions
- **`lib/providers/`**: State management using Provider pattern
- **`lib/utils/`**: Utilities including the comprehensive `PremiumDesignSystem`

### Authentication & User Flow
The app implements a sophisticated authentication flow:
1. **AuthWrapper** (`lib/widgets/auth_wrapper.dart`) - Central auth state management
2. **Public Access** - Unauthenticated users see `PublicCarSearchScreen`
3. **Email Verification** - Required before accessing authenticated features
4. **Premium Gate** - Premium features require subscription or special email access

### Navigation System
Uses **GoRouter** with the following key routes:
- `/` - AuthWrapper (entry point)
- `/search` - Public vehicle search
- `/dashboard` - Main navigation for authenticated users
- `/premium-*` - Premium feature screens
- `/paywall` - Subscription upsell

### State Management
The app uses **Provider** pattern for state management:
- **ThemeProvider**: Dark/light theme switching with SharedPreferences persistence
- Individual services handle their own state (AuthService, VehicleService, etc.)

### Firebase Integration
Comprehensive Firebase setup with:
- **Authentication**: Email/password, Google, Apple Sign-In
- **Firestore**: Complex schema with users, vehicles, history, alerts (see `lib/models/firestore_schema.dart`)
- **Security Rules**: Defined in `firestore.rules`

### Premium Feature System
The app has a sophisticated premium gating system:
- Hardcoded premium email: `emmanueladeleke239@gmail.com`
- Payment integration with `in_app_purchase`
- Premium features marked with gold indicators in navigation
- PaywallScreen for upselling free users

## Key Design Patterns

### Tesla-Inspired Design System
The app uses a comprehensive design system (`lib/utils/premium_design_system.dart`) featuring:
- Tesla-style color palette (electric blue primary, deep black backgrounds)
- Consistent spacing, typography, and animations
- Glass morphism effects and premium visual indicators
- Dark-first design with light theme support

### Service Layer Pattern
All business logic is encapsulated in service classes:
- **AuthService**: Firebase Authentication with comprehensive error handling
- **VehicleService**: Vehicle CRUD operations and real-time tracking
- **FirestoreService**: Database operations
- **PaymentService**: In-app purchase management
- **AnalyticsService**: Usage tracking and metrics

### Model-First Approach
Strongly typed data models with:
- JSON serialization/deserialization
- Firestore document conversion
- Null-safe implementations
- `copyWith` methods for immutability

## Development Guidelines

### Code Organization
- Premium screens are prefixed with `premium_`
- Services are stateful classes with singleton-like usage
- Widgets follow composition over inheritance
- Models include both API and Firestore representations

### Firebase Configuration
- Project ID: `trackr-fdd84`
- Multi-platform configuration in `firebase.json`
- Environment-specific configuration via `lib/firebase_options.dart`

### Testing Strategy
- Unit tests should focus on service layer business logic
- Widget tests for complex UI components
- Integration tests for authentication flows

### Key Dependencies
- **go_router**: ^15.2.4 (Navigation)
- **firebase_core/auth/firestore/storage**: Firebase integration
- **provider**: ^6.1.2 (State management)
- **google_ml_kit**: ^0.20.0 (Image recognition for VIN scanning)
- **in_app_purchase**: ^3.2.0 (Premium subscriptions)
- **lottie**: ^3.1.2 (Animations)
- **cached_network_image**: ^3.3.1 (Image optimization)

## Important Implementation Details

### Premium Access Control
The navigation system checks premium status in `MainNavigationScreen._onNavigationItemTapped()` with both subscription verification and hardcoded email bypass.

### Theme System
Uses custom `PremiumThemes.buildLightTheme()` and `PremiumThemes.buildDarkTheme()` with persistent user preference via `ThemeProvider`.

### Vehicle Data Flow
Vehicle tracking data flows through:
1. Real-time location updates → Firestore
2. Firestore streams → VehicleService
3. VehicleService → UI components with Provider pattern
4. Historical data stored in subcollections for analytics

### Security Considerations
- Firestore security rules enforce user data isolation
- Email verification required for authenticated features
- Premium features double-gated (auth + subscription)
- VIN and sensitive data properly validated

## Firestore Schema Highlights
Reference `lib/models/firestore_schema.dart` for complete schema documentation. Key collections:
- `users/{userId}` - User profiles and preferences
- `users/{userId}/vehicles/{vehicleId}` - User-owned vehicles with real-time tracking data
- `public_vehicles/{vehicleId}` - Public searchable vehicle database
- `stolen_vehicles/{reportId}` - Law enforcement stolen vehicle reports