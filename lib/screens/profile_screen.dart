// Profile tab.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/payment_service.dart';
import '../services/location_service.dart';
import '../utils/premium_design_system.dart';
import '../providers/theme_provider.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _guardian = true;
  bool _loadingAccountState = true;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _loadAccountState();
  }

  Future<void> _loadAccountState() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingAccountState = false);
      return;
    }

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final premium = await PaymentService().isPremiumUser(user.uid);
    if (!mounted) return;
    setState(() {
      _guardian = userDoc.data()?['guardianMode'] as bool? ?? true;
      _isPremium = premium;
      _loadingAccountState = false;
    });
  }

  Future<void> _setGuardianMode(bool value) async {
    setState(() => _guardian = value);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'guardianMode': value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (value) {
      await LocationService().startGuardianMode(user.uid);
    } else {
      await LocationService().stopGuardianMode(user.uid);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) context.go('/splash');
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final displayName = firebaseUser?.displayName?.isNotEmpty == true
        ? firebaseUser!.displayName!
        : firebaseUser?.email?.split('@').first ?? 'You';
    final email = firebaseUser?.email ?? '';
    final initials = displayName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    final tp = context.watch<ThemeProvider>();

    final rows = [
      ('crown', 'Subscription', 'Premium · active', '/settings/billing', true),
      ('chip', 'My devices', 'Trackers paired', '/settings/devices', false),
      (
        'bell',
        'Alert preferences',
        'Radius, sound & quiet hours',
        '/settings/notifications',
        false
      ),
      (
        'shield',
        'Privacy & data',
        'You control everything',
        '/settings/privacy',
        false
      ),
      (
        'settings',
        'All settings',
        'Account, security & more',
        '/settings',
        false
      ),
      (
        'headset',
        'Help & safety',
        'Report, support, emergency',
        '/settings/help',
        false
      ),
    ];
    rows[0] = (
      'crown',
      'Subscription',
      _isPremium ? 'Premium active' : 'Upgrade for tracker features',
      _isPremium ? '/settings/billing' : '/paywall',
      true,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackrHeader(
            title: 'Profile',
            compact: true,
            actions: [
              TrackrIconButton(
                tp.appThemeMode == AppThemeMode.dark ? 'moon' : 'sun',
                onTap: () => context.push('/settings/appearance'),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                  PremiumSpacing.xl, 0, PremiumSpacing.xl, 120),
              children: [
                // User card
                Container(
                  padding: const EdgeInsets.all(PremiumSpacing.md),
                  decoration: PremiumEffects.card(),
                  child: Row(
                    children: [
                      _Avatar(initials.isEmpty ? '?' : initials, size: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(displayName,
                                style: PremiumTextStyles.titleMedium
                                    .copyWith(fontSize: 17)),
                            Text(email,
                                style: PremiumTextStyles.bodySmall
                                    .copyWith(color: PremiumColors.textMuted)),
                          ],
                        ),
                      ),
                      _premiumPill(context),
                    ],
                  ),
                ),
                const SizedBox(height: PremiumSpacing.md),

                // Guardian toggle
                Container(
                  padding: const EdgeInsets.all(PremiumSpacing.md),
                  decoration: PremiumEffects.card(),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (_guardian
                                  ? PremiumColors.lime
                                  : PremiumColors.textMuted)
                              .withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: TrackrIcon('shield',
                              size: 22,
                              color: _guardian
                                  ? PremiumColors.lime
                                  : PremiumColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.push('/alerts'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _guardian
                                    ? 'Guardian mode is on'
                                    : 'Guardian mode is off',
                                style: PremiumTextStyles.titleSmall,
                              ),
                              Text(
                                _guardian
                                    ? 'Quietly scanning for stolen vehicles near you'
                                    : 'Tap to join the Flare network',
                                style: PremiumTextStyles.bodySmall
                                    .copyWith(color: PremiumColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _setGuardianMode(!_guardian),
                        child: TrackrToggle(value: _guardian),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PremiumSpacing.md),

                ListGroup(
                  children: [
                    for (final r in rows)
                      SettingRow(
                        icon: r.$1,
                        title: r.$2,
                        sub: r.$3,
                        tone: r.$5 ? PremiumColors.primary : null,
                        onTap: () => context.push(r.$4),
                      ),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.md),
                GhostButton('Sign out', onTap: _signOut),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _premiumPill(BuildContext context) {
    if (_loadingAccountState) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    final tone = _isPremium ? PremiumColors.primary : PremiumColors.ember;
    return GestureDetector(
      onTap: _isPremium
          ? () => context.push('/settings/billing')
          : () => context.push('/paywall'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(PremiumRadius.pill),
          border: Border.all(color: tone.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TrackrIcon(_isPremium ? 'crown' : 'alert', size: 13, color: tone),
            const SizedBox(width: 5),
            Text(
              _isPremium ? 'Premium' : 'Free',
              style: PremiumTextStyles.labelSmall.copyWith(color: tone),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  final double size;
  const _Avatar(this.initials, {this.size = 52});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
          shape: BoxShape.circle, gradient: PremiumColors.markGradient),
      child: Center(
        child: Text(initials,
            style: PremiumTextStyles.titleMedium
                .copyWith(color: PremiumColors.limeInk, fontSize: size * 0.36)),
      ),
    );
  }
}
