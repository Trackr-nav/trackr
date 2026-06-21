// router/app_router.dart — the complete Trackr flow.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/premium_design_system.dart';

import '../screens/splash_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/auth_flow_screens.dart';
import '../screens/pitch_screen.dart';
import '../screens/public_search_screen.dart';
import '../screens/fleet_search_screen.dart';
import '../screens/app_shell.dart';
import '../screens/vehicle_screen.dart';
import '../screens/paywall_screen.dart';
import '../screens/network_screens.dart';
import '../screens/tracker_screens.dart';
import '../screens/settings_screens.dart';

/// Slide-up + fade page transition (the prototype's enter animation).
CustomTransitionPage<void> _page(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 340),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: PremiumAnimations.ease);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

String _id(GoRouterState s) => s.pathParameters['id']!;

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    // ── onboarding & auth ────────────────────────────────────────────────
    GoRoute(path: '/splash', pageBuilder: (c, s) => _page(const SplashScreen(), s)),
    GoRoute(path: '/pitch', pageBuilder: (c, s) => _page(const PitchScreen(), s)),
    GoRoute(path: '/search', pageBuilder: (c, s) => _page(const PublicSearchScreen(), s)),
    GoRoute(path: '/auth', pageBuilder: (c, s) => _page(const AuthScreen(), s)),
    GoRoute(path: '/register', pageBuilder: (c, s) => _page(const RegisterScreen(), s)),
    GoRoute(path: '/verify-email', pageBuilder: (c, s) => _page(const VerifyEmailScreen(), s)),
    GoRoute(path: '/forgot', pageBuilder: (c, s) => _page(const ForgotPasswordScreen(), s)),
    GoRoute(path: '/verify', pageBuilder: (c, s) => _page(const VerifyCodeScreen(), s)),
    GoRoute(path: '/reset', pageBuilder: (c, s) => _page(const ResetPasswordScreen(), s)),
    GoRoute(path: '/reset-done', pageBuilder: (c, s) => _page(const ResetDoneScreen(), s)),

    // ── the 5-tab shell + vehicle ────────────────────────────────────────
    GoRoute(path: '/app', pageBuilder: (c, s) => _page(const AppShell(), s)),
    GoRoute(path: '/fleet-search', pageBuilder: (c, s) => _page(const FleetSearchScreen(), s)),
    GoRoute(path: '/vehicle/:id', pageBuilder: (c, s) => _page(VehicleScreen(id: _id(s)), s)),
    GoRoute(path: '/paywall', pageBuilder: (c, s) => _page(const PaywallScreen(), s)),

    // ── tracker (premium, per vehicle) ───────────────────────────────────
    GoRoute(path: '/locate/:id', pageBuilder: (c, s) => _page(LocateScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/geofence/:id', pageBuilder: (c, s) => _page(GeofenceScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/geofence/:id/new', pageBuilder: (c, s) => _page(GeofenceEditScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/trips/:id', pageBuilder: (c, s) => _page(TripsScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/trip/:id', pageBuilder: (c, s) => _page(TripDetailScreen(tripId: _id(s)), s)),
    GoRoute(path: '/killswitch/:id', pageBuilder: (c, s) => _page(KillSwitchScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/speed/:id', pageBuilder: (c, s) => _page(SpeedLimitScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/share/:id', pageBuilder: (c, s) => _page(ShareLocationScreen(vehicleId: _id(s)), s)),
    GoRoute(path: '/health/:id', pageBuilder: (c, s) => _page(HealthScreen(vehicleId: _id(s)), s)),

    // ── flare network ────────────────────────────────────────────────────
    GoRoute(path: '/alerts', pageBuilder: (c, s) => _page(Scaffold(backgroundColor: PremiumColors.background, body: const NetworkHubScreen()), s)),
    GoRoute(path: '/report', pageBuilder: (c, s) => _page(const ReportStolenScreen(), s)),
    GoRoute(path: '/broadcast', pageBuilder: (c, s) => _page(const BroadcastScreen(), s)),
    GoRoute(path: '/incoming', pageBuilder: (c, s) => _page(const IncomingAlertScreen(), s)),
    GoRoute(path: '/sighting', pageBuilder: (c, s) => _page(const SightingScreen(), s)),
    GoRoute(path: '/sighting-done', pageBuilder: (c, s) => _page(const SightingDoneScreen(), s)),
    GoRoute(path: '/recovered', pageBuilder: (c, s) => _page(const RecoveredScreen(), s)),

    // ── settings ─────────────────────────────────────────────────────────
    GoRoute(path: '/settings', pageBuilder: (c, s) => _page(const SettingsScreen(), s)),
    GoRoute(path: '/settings/account', pageBuilder: (c, s) => _page(const AccountScreen(), s)),
    GoRoute(path: '/settings/billing', pageBuilder: (c, s) => _page(const BillingScreen(), s)),
    GoRoute(path: '/settings/devices', pageBuilder: (c, s) => _page(const DevicesScreen(), s)),
    GoRoute(path: '/settings/notifications', pageBuilder: (c, s) => _page(const NotificationsScreen(), s)),
    GoRoute(path: '/settings/privacy', pageBuilder: (c, s) => _page(const PrivacyScreen(), s)),
    GoRoute(path: '/settings/security', pageBuilder: (c, s) => _page(const SecurityScreen(), s)),
    GoRoute(path: '/settings/appearance', pageBuilder: (c, s) => _page(const AppearanceScreen(), s)),
    GoRoute(path: '/settings/help', pageBuilder: (c, s) => _page(const HelpScreen(), s)),
  ],
);
