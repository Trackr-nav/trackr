import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_chrome.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _appPin = true;
  bool _biometric = true;
  bool _twoFactor = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data() ?? {};
    if (mounted) {
      setState(() {
        _appPin = data['appPinEnabled'] != false;
        _biometric = data['biometricEnabled'] != false;
        _twoFactor = data['twoFactorEnabled'] == true;
      });
    }
  }

  Future<void> _save(String key, bool value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      key: value,
      'securityUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (mounted) {
      setState(() => _saving = false);
      PremiumHaptics.medium();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(
              title: 'Security',
              eyebrow: 'App & account',
              compact: true,
              onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
              actions: [
                if (_saving)
                  const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(color: PremiumColors.primary, strokeWidth: 2)),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('APP LOCK'),
                    _SettingsCard(children: [
                      _ToggleRow(
                        icon: 'lock',
                        title: 'App PIN',
                        subtitle: '4-digit PIN also guards immobilizer',
                        value: _appPin,
                        onChanged: (v) { setState(() => _appPin = v); _save('appPinEnabled', v); },
                        divider: true,
                      ),
                      _ToggleRow(
                        icon: 'finger',
                        title: 'Face / fingerprint unlock',
                        subtitle: 'Use your device biometric lock',
                        value: _biometric,
                        onChanged: (v) { setState(() => _biometric = v); _save('biometricEnabled', v); },
                      ),
                    ]),
                    const SizedBox(height: PremiumSpacing.lg),
                    _sectionLabel('ACCOUNT SECURITY'),
                    _SettingsCard(children: [
                      _ToggleRow(
                        icon: 'shield',
                        title: 'Two-factor authentication',
                        subtitle: 'Require a second step for new devices',
                        value: _twoFactor,
                        onChanged: (v) { setState(() => _twoFactor = v); _save('twoFactorEnabled', v); },
                        divider: true,
                      ),
                      _NavRow(
                        icon: 'key',
                        title: 'Change password',
                        subtitle: 'Reset with your email',
                        onTap: () => context.push('/forgot'),
                      ),
                    ]),
                    const SizedBox(height: PremiumSpacing.lg),
                    _sectionLabel('ACTIVE SESSIONS'),
                    _SettingsCard(children: [
                      _SessionRow(
                        title: 'This device',
                        subtitle: 'Active now',
                        active: true,
                        divider: true,
                      ),
                      _SessionRow(
                        title: 'Other signed-in devices',
                        subtitle: 'Use password reset to secure account',
                        active: false,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String t) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8, top: 4),
        child: Text(t,
            style: PremiumTextStyles.labelSmall.copyWith(
                color: PremiumColors.textMuted, letterSpacing: 1.1)),
      );
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(children: children),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String icon, title, subtitle;
  final bool value, divider;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.divider = false,
  });
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          TrackrIcon(icon, size: 18, color: PremiumColors.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: PremiumTextStyles.labelLarge),
              Text(subtitle, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
            ]),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: PremiumColors.primary,
            inactiveThumbColor: PremiumColors.textMuted,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
          ),
        ]),
      ),
      if (divider) Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
    ]);
  }
}

class _NavRow extends StatelessWidget {
  final String icon, title, subtitle;
  final VoidCallback onTap;
  const _NavRow({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: TrackrIcon(icon, size: 18, color: PremiumColors.textMuted),
      title: Text(title, style: PremiumTextStyles.labelLarge),
      subtitle: Text(subtitle, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
      trailing: TrackrIcon('chevR', size: 16, color: PremiumColors.textMuted),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final String title, subtitle;
  final bool active, divider;
  const _SessionRow({required this.title, required this.subtitle, required this.active, this.divider = false});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      ListTile(
        leading: TrackrIcon(active ? 'phone' : 'map', size: 18,
            color: active ? PremiumColors.success : PremiumColors.textMuted),
        title: Text(title, style: PremiumTextStyles.labelLarge),
        subtitle: Text(subtitle, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
        trailing: active ? _Pill('Now', PremiumColors.success) : null,
      ),
      if (divider) Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
    ]);
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill(this.text, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
      ),
      child: Text(text, style: PremiumTextStyles.labelSmall.copyWith(color: color)),
    );
  }
}
