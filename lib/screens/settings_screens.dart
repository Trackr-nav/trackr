// Settings screens:
// Main · Account · Billing · Devices · Notifications · Privacy · Security · Appearance · Help
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/premium_design_system.dart';
import '../providers/theme_provider.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_toast.dart';

void _snack(BuildContext context, String msg) {
  if (msg.toLowerCase().contains('error') ||
      msg.toLowerCase().contains('could not') ||
      msg.toLowerCase().contains('failed')) {
    TrackrToast.error(context, msg);
  } else if (msg.toLowerCase().contains('saved') ||
      msg.toLowerCase().contains('updated') ||
      msg.toLowerCase().contains('copied')) {
    TrackrToast.success(context, msg);
  } else {
    TrackrToast.info(context, msg);
  }
}

// ── SETTINGS ROOT ──────────────────────────────────────────────────────────
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Settings', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  ListGroup(children: [
                    SettingRow(
                        icon: 'user',
                        title: 'Account',
                        sub: FirebaseAuth.instance.currentUser?.email ?? '',
                        onTap: () => context.push('/settings/account')),
                    SettingRow(
                        icon: 'crown',
                        title: 'Subscription & billing',
                        sub: 'Premium · ₦14,000/yr',
                        tone: PremiumColors.primary,
                        onTap: () => context.push('/settings/billing')),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'chip',
                        title: 'Devices',
                        sub: '3 trackers paired',
                        onTap: () => context.push('/settings/devices')),
                    SettingRow(
                        icon: 'bell',
                        title: 'Notifications',
                        sub: 'Alert radius, sound & quiet hours',
                        onTap: () => context.push('/settings/notifications')),
                    SettingRow(
                        icon: 'shield',
                        title: 'Privacy & data',
                        sub: 'Location, data sharing',
                        onTap: () => context.push('/settings/privacy')),
                    SettingRow(
                        icon: 'lock',
                        title: 'Security',
                        sub: 'Passkey, 2FA, sessions',
                        onTap: () => context.push('/settings/security')),
                    SettingRow(
                        icon: 'moon',
                        title: 'Appearance',
                        sub: 'Theme & display',
                        onTap: () => context.push('/settings/appearance')),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'headset',
                        title: 'Help & support',
                        onTap: () => context.push('/settings/help')),
                    SettingRow(
                        icon: 'file',
                        title: 'Terms & privacy policy',
                        onTap: () => _snack(
                            context, 'Read our terms at trackr.app/terms')),
                    SettingRow(
                        icon: 'info',
                        title: 'About Trackr',
                        sub: 'Version 1.0.0'),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  GhostButton('Sign out', onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) context.go('/splash');
                  }),
                  const SizedBox(height: 10),
                  Center(
                    child: Text('Trackr · v1.0.0 · trackr-fdd84',
                        style: PremiumTextStyles.labelSmall
                            .copyWith(color: PremiumColors.textMuted)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── ACCOUNT ────────────────────────────────────────────────────────────────
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final fb = FirebaseAuth.instance.currentUser;
    _name = TextEditingController(text: fb?.displayName ?? '');
    _email = TextEditingController(text: fb?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final fb = FirebaseAuth.instance.currentUser;
      if (fb != null) await fb.updateDisplayName(_name.text.trim());
      if (mounted) {
        _snack(context, 'Account updated.');
        context.pop();
      }
    } catch (_) {
      if (mounted) _snack(context, 'Could not save changes. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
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
            TrackrHeader(title: 'Account', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  const FieldLabel('Display name'),
                  _EditField(icon: 'user', controller: _name),
                  const FieldLabel('Email'),
                  _EditField(icon: 'mail', controller: _email, enabled: false),
                  const SizedBox(height: PremiumSpacing.lg),
                  PrimaryButton(_saving ? 'Saving…' : 'Save changes',
                      icon: 'check', onTap: _saving ? null : _save),
                  const SizedBox(height: PremiumSpacing.lg),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'trash',
                        title: 'Delete account',
                        tone: PremiumColors.ember,
                        onTap: () => _snack(context,
                            'Contact support@trackr.app to delete your account.')),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String icon;
  final TextEditingController controller;
  final bool enabled;
  const _EditField(
      {required this.icon, required this.controller, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.12 : 0.05)),
      ),
      child: Row(children: [
        TrackrIcon(icon,
            size: 18,
            color: enabled
                ? PremiumColors.textSecondary
                : PremiumColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            style: PremiumTextStyles.bodyMedium.copyWith(
                color: enabled
                    ? PremiumColors.textPrimary
                    : PremiumColors.textMuted),
            cursorColor: PremiumColors.primary,
            decoration: const InputDecoration(
                isCollapsed: true, border: InputBorder.none),
          ),
        ),
      ]),
    );
  }
}

// ── BILLING ────────────────────────────────────────────────────────────────
class BillingScreen extends StatelessWidget {
  const BillingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Subscription', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  Container(
                    padding: const EdgeInsets.all(PremiumSpacing.md),
                    decoration: BoxDecoration(
                      gradient: PremiumColors.markGradient,
                      borderRadius: BorderRadius.circular(PremiumRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Premium · Active',
                            style: PremiumTextStyles.labelLarge
                                .copyWith(color: PremiumColors.limeInk)),
                        const SizedBox(height: 4),
                        Text('Yearly plan · ₦14,000/yr',
                            style: PremiumTextStyles.titleLarge
                                .copyWith(color: Colors.white)),
                        const SizedBox(height: 4),
                        Text('Renews Apr 14, 2026',
                            style: PremiumTextStyles.bodySmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.7))),
                      ],
                    ),
                  ),
                  const SizedBox(height: PremiumSpacing.lg),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'card',
                        title: 'Payment method',
                        sub: 'Visa · ●●●● 4821',
                        onTap: () => _snack(context,
                            'Manage payment methods in the Play Store / App Store.')),
                    SettingRow(
                        icon: 'file',
                        title: 'Invoices & receipts',
                        onTap: () => _snack(context,
                            'Receipts are emailed after each billing cycle.')),
                    SettingRow(
                        icon: 'refresh',
                        title: 'Change plan',
                        onTap: () => context.push('/paywall')),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  GhostButton('Cancel subscription',
                      onTap: () => _snack(context,
                          'Cancel via the Play Store or App Store subscription manager.')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── DEVICES ────────────────────────────────────────────────────────────────
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vehicles = context
        .watch<VehicleProvider>()
        .vehicles
        .where((v) => v.hasTracker)
        .toList();
    return Scaffold(
      backgroundColor: PremiumColors.background,
      floatingActionButton: Builder(
          builder: (ctx) => FloatingActionButton(
                backgroundColor: PremiumColors.primary,
                onPressed: () => _showTrackerClaimDialog(ctx),
                child: const TrackrIcon('add', size: 24, color: Colors.white),
              )),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Devices', onBack: () => context.pop()),
            Expanded(
              child: vehicles.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(
                          PremiumSpacing.xl, 0, PremiumSpacing.xl, 80),
                      children: [
                        const NoteBox(
                          icon: 'chip',
                          tone: 'info',
                          text:
                              'No tracker is paired to this account yet. Add a tracker serial to start a secure ownership check.',
                        ),
                        const SizedBox(height: PremiumSpacing.md),
                        PrimaryButton('Add tracker',
                            icon: 'add',
                            onTap: () => _showTrackerClaimDialog(context)),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                          PremiumSpacing.xl, 0, PremiumSpacing.xl, 80),
                      itemCount: vehicles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final v = vehicles[i];
                        final battery = v.batteryLevel ?? v.fuelLevel;
                        return Container(
                          padding: const EdgeInsets.all(PremiumSpacing.md),
                          decoration:
                              PremiumEffects.card(radius: PremiumRadius.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                        color: PremiumColors.primary
                                            .withValues(alpha: 0.14),
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: const Center(
                                        child: TrackrIcon('chip',
                                            size: 20,
                                            color: PremiumColors.primary)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(v.name,
                                            style:
                                                PremiumTextStyles.titleSmall),
                                        Text(
                                            '${v.make} ${v.model} · ${v.licensePlate}',
                                            style: PremiumTextStyles.bodySmall
                                                .copyWith(
                                                    color: PremiumColors
                                                        .textMuted)),
                                      ],
                                    ),
                                  ),
                                  StatusPill(
                                      color: v.statusColor,
                                      label: v.statusLabel),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _chip(v.vin.isEmpty ? 'VIN pending' : v.vin),
                                  _chip(battery == null
                                      ? 'Power pending'
                                      : '$battery% power'),
                                  _chip(v.updatedLabel),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: PremiumColors.cardElevated,
            borderRadius: BorderRadius.circular(PremiumRadius.pill)),
        child: Text(t,
            style: PremiumTextStyles.mono(10.5,
                color: PremiumColors.textSecondary)),
      );

  Future<void> _showTrackerClaimDialog(BuildContext context) async {
    final serialController = TextEditingController();
    final vehicleController = TextEditingController();
    final user = FirebaseAuth.instance.currentUser;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: PremiumColors.card,
        title: Text('Add tracker', style: PremiumTextStyles.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: serialController,
              style: PremiumTextStyles.bodyMedium,
              decoration: const InputDecoration(labelText: 'Tracker serial'),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: PremiumSpacing.md),
            TextField(
              controller: vehicleController,
              style: PremiumTextStyles.bodyMedium,
              decoration:
                  const InputDecoration(labelText: 'Vehicle ID or plate'),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          TextButton(
            onPressed: user == null
                ? null
                : () async {
                    final serial = serialController.text.trim().toUpperCase();
                    final vehicleRef =
                        vehicleController.text.trim().toUpperCase();
                    if (serial.isEmpty || vehicleRef.isEmpty) return;
                    final payload = {
                      'serial': serial,
                      'vehicleRef': vehicleRef,
                      'status': 'pending_verification',
                      'priceNgn': 100000,
                      'createdAt': FieldValue.serverTimestamp(),
                      'updatedAt': FieldValue.serverTimestamp(),
                    };
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('tracker_claims')
                        .add(payload);
                    await FirebaseFirestore.instance
                        .collection('tracker_claim_requests')
                        .add({
                      ...payload,
                      'userId': user.uid,
                      'userEmail': user.email,
                    });
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    if (context.mounted) {
                      _snack(
                          context, 'Tracker claim submitted for verification.');
                    }
                  },
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    serialController.dispose();
    vehicleController.dispose();
  }
}

// ── NOTIFICATIONS ──────────────────────────────────────────────────────────
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _stolen = true,
      _geofence = true,
      _speed = true,
      _sighting = true,
      _quiet = false;
  double _radius = 20;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = doc.data()?['notificationSettings'] as Map<String, dynamic>?;
    if (data == null || !mounted) return;
    setState(() {
      _stolen = data['stolenNearby'] as bool? ?? _stolen;
      _geofence = data['geofence'] as bool? ?? _geofence;
      _speed = data['speed'] as bool? ?? _speed;
      _sighting = data['sighting'] as bool? ?? _sighting;
      _quiet = data['quietHours'] as bool? ?? _quiet;
      _radius = (data['proximityRadiusMeters'] as num?)?.toDouble() ?? _radius;
    });
  }

  void _setLocal(String key, bool value) {
    setState(() {
      switch (key) {
        case 'stolenNearby':
          _stolen = value;
          break;
        case 'geofence':
          _geofence = value;
          break;
        case 'speed':
          _speed = value;
          break;
        case 'sighting':
          _sighting = value;
          break;
        case 'quietHours':
          _quiet = value;
          break;
      }
    });
  }

  Future<void> _saveSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'notificationSettings': {
        'stolenNearby': _stolen,
        'geofence': _geofence,
        'speed': _speed,
        'sighting': _sighting,
        'quietHours': _quiet,
        'proximityRadiusMeters': _radius.round(),
        'urgentCooldownMinutes': 15,
        'digestCooldownMinutes': 60,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
    if (!mounted) return;
    _snack(context, 'Notification preferences saved.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Notifications', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  const GroupLabel('Alerts'),
                  ListGroup(children: [
                    SettingSwitch(
                        icon: 'alert',
                        title: 'Stolen vehicle nearby',
                        sub: 'Urgent alerts inside your safety radius',
                        initial: _stolen,
                        onChanged: (v) => _setLocal('stolenNearby', v)),
                    SettingSwitch(
                        icon: 'fence',
                        title: 'Geofence events',
                        sub: 'Arrivals & departures',
                        initial: _geofence,
                        onChanged: (v) => _setLocal('geofence', v)),
                    SettingSwitch(
                        icon: 'speed',
                        title: 'Speed alerts',
                        sub: 'When over your set limit',
                        initial: _speed,
                        onChanged: (v) => _setLocal('speed', v)),
                    SettingSwitch(
                        icon: 'eye',
                        title: 'Sighting confirmations',
                        sub: 'When someone sees your alert',
                        initial: _sighting,
                        onChanged: (v) => _setLocal('sighting', v)),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  LabeledSlider(
                      label: (v) => '${v.round()}m proximity radius',
                      initial: _radius,
                      min: 20,
                      max: 250,
                      onChanged: (v) => _radius = v),
                  const SizedBox(height: PremiumSpacing.md),
                  const GroupLabel('Do not disturb'),
                  ListGroup(children: [
                    SettingSwitch(
                        icon: 'moon',
                        title: 'Quiet hours',
                        sub: '10 PM – 7 AM',
                        initial: _quiet),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  PrimaryButton('Save', icon: 'check', onTap: _saveSettings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PRIVACY ────────────────────────────────────────────────────────────────
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _guardian = true, _anon = true, _analytics = false;
  late final Future<String> _policyText = _loadPolicyText();

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  Future<void> _loadPrivacySettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = doc.data()?['privacySettings'] as Map<String, dynamic>?;
    if (data == null || !mounted) return;
    setState(() {
      _guardian = data['guardianMode'] as bool? ?? _guardian;
      _anon = data['anonymiseSightings'] as bool? ?? _anon;
      _analytics = data['usageAnalytics'] as bool? ?? _analytics;
    });
  }

  Future<void> _savePrivacySettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'guardianMode': _guardian,
      'privacySettings': {
        'guardianMode': _guardian,
        'anonymiseSightings': _anon,
        'usageAnalytics': _analytics,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
    if (mounted) _snack(context, 'Privacy preferences saved.');
  }

  Future<String> _loadPolicyText() async {
    final html = await rootBundle.loadString('privacy-policy.html');
    final body = html
        .replaceAll(
            RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ')
        .replaceAll(
            RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|h1|h2|h3|li)>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&copy;', '(c)')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n\s*\n\s*\n+'), '\n\n')
        .trim();
    return body.isEmpty ? 'Privacy policy content is unavailable.' : body;
  }

  void _setPrivacy(String key, bool value) {
    setState(() {
      switch (key) {
        case 'guardianMode':
          _guardian = value;
          break;
        case 'anonymiseSightings':
          _anon = value;
          break;
        case 'usageAnalytics':
          _analytics = value;
          break;
      }
    });
    _savePrivacySettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Privacy & data', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  const NoteBox(
                      icon: 'shield',
                      tone: 'info',
                      text:
                          'Trackr never sells your data. Your location is only used for the features you enable.'),
                  const SizedBox(height: PremiumSpacing.md),
                  ListGroup(children: [
                    SettingSwitch(
                        icon: 'radar',
                        title: 'Guardian mode',
                        sub: 'Quietly scan plates near you',
                        initial: _guardian,
                        onChanged: (v) => _setPrivacy('guardianMode', v)),
                    SettingSwitch(
                        icon: 'user',
                        title: 'Anonymise sightings',
                        sub: 'Your name is never shown',
                        initial: _anon,
                        onChanged: (v) => _setPrivacy('anonymiseSightings', v)),
                    SettingSwitch(
                        icon: 'stats',
                        title: 'Usage analytics',
                        sub: 'Help us improve Trackr',
                        initial: _analytics,
                        onChanged: (v) => _setPrivacy('usageAnalytics', v)),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  FutureBuilder<String>(
                    future: _policyText,
                    builder: (context, snapshot) => Container(
                      padding: const EdgeInsets.all(PremiumSpacing.md),
                      decoration: PremiumEffects.card(radius: PremiumRadius.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Privacy policy',
                              style: PremiumTextStyles.titleSmall),
                          const SizedBox(height: PremiumSpacing.sm),
                          Text(
                            snapshot.data ?? 'Loading privacy policy...',
                            style: PremiumTextStyles.bodySmall.copyWith(
                                color: PremiumColors.textSecondary,
                                height: 1.55),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: PremiumSpacing.md),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'download',
                        title: 'Export my data',
                        onTap: () => _snack(context,
                            'Data export will be emailed to you within 24 hours.')),
                    SettingRow(
                        icon: 'trash',
                        title: 'Delete all trip history',
                        tone: PremiumColors.ember,
                        onTap: () => _snack(context,
                            'Trip history deletion coming in the next update.')),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── SECURITY ───────────────────────────────────────────────────────────────
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});
  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool twoFa = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Security', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  ListGroup(children: [
                    SettingRow(
                        icon: 'key',
                        title: 'Passkey',
                        sub: 'Face ID / fingerprint',
                        onTap: () =>
                            _snack(context, 'Passkey enrollment coming soon.')),
                    SettingSwitch(
                        icon: 'shield',
                        title: 'Two-factor auth',
                        sub: 'Authenticator app or SMS',
                        initial: twoFa),
                    SettingRow(
                        icon: 'lock',
                        title: 'Change password',
                        onTap: () => context.push('/forgot')),
                  ]),
                  const SizedBox(height: PremiumSpacing.md),
                  ListGroup(children: [
                    SettingRow(
                        icon: 'phone',
                        title: 'Active sessions',
                        sub: '2 devices',
                        onTap: () =>
                            _snack(context, 'Session management coming soon.')),
                    SettingRow(
                        icon: 'x',
                        title: 'Sign out of all devices',
                        tone: PremiumColors.ember,
                        onTap: () async {
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted) context.go('/splash');
                        }),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── APPEARANCE ─────────────────────────────────────────────────────────────
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});
  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final mode = tp.appThemeMode;
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Appearance', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  const GroupLabel('Theme'),
                  Row(children: [
                    Expanded(
                        child: _ThemeTile(
                      icon: 'moon',
                      label: 'Dark',
                      selected: mode == AppThemeMode.dark,
                      onTap: () => context
                          .read<ThemeProvider>()
                          .setMode(AppThemeMode.dark),
                    )),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _ThemeTile(
                      icon: 'sun',
                      label: 'Light',
                      selected: mode == AppThemeMode.light,
                      onTap: () => context
                          .read<ThemeProvider>()
                          .setMode(AppThemeMode.light),
                    )),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _ThemeTile(
                      icon: 'phone',
                      label: 'System',
                      selected: mode == AppThemeMode.system,
                      onTap: () => context
                          .read<ThemeProvider>()
                          .setMode(AppThemeMode.system),
                    )),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  const GroupLabel('Map style'),
                  const SegControl(
                      options: ['Dark roads', 'Satellite', 'Minimal']),
                  const SizedBox(height: PremiumSpacing.lg),
                  PrimaryButton('Done',
                      icon: 'check', onTap: () => context.pop()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String icon, label;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeTile(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? PremiumColors.primary.withValues(alpha: 0.12)
              : PremiumColors.card,
          borderRadius: BorderRadius.circular(PremiumRadius.md),
          border: Border.all(
              color: selected
                  ? PremiumColors.primary
                  : Colors.white.withValues(alpha: 0.07),
              width: selected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            TrackrIcon(icon,
                size: 22,
                color:
                    selected ? PremiumColors.primary : PremiumColors.textMuted),
            const SizedBox(height: 6),
            Text(label,
                style: PremiumTextStyles.labelMedium.copyWith(
                    color: selected
                        ? PremiumColors.primary
                        : PremiumColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ── HELP & SUPPORT ─────────────────────────────────────────────────────────
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'How does Guardian mode work?',
        'Your phone passively listens for Flare broadcasts from other users\' stolen vehicle alerts in your area. When a match is detected, you get an instant notification. You never see number plates unless you actively confirm a sighting.'
      ),
      (
        'What is the Flare network?',
        'Flare is Trackr\'s crowd-powered recovery network. Every user (free or premium) who has Guardian mode on can receive theft broadcasts and confirm sightings, helping locate stolen vehicles in real time.'
      ),
      (
        'How accurate is live tracking?',
        'Premium live tracking updates every 5–15 seconds depending on your Trackr device model and data signal. The map shows the last confirmed GPS fix.'
      ),
      (
        'Can someone see my location?',
        'No. Your location is never shared unless you explicitly create a "Share location" link. Guardian mode sightings are always anonymous — recipients only see the general area, not your identity.'
      ),
    ];
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Help & safety', onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    PremiumSpacing.xl, 0, PremiumSpacing.xl, 40),
                children: [
                  ListGroup(children: [
                    SettingRow(
                        icon: 'mail',
                        title: 'Contact support',
                        sub: 'support@trackr.app',
                        onTap: () => _snack(context,
                            'Email us at support@trackr.app — we reply within 24h.')),
                    SettingRow(
                        icon: 'alert',
                        title: 'Report a safety concern',
                        tone: PremiumColors.ember,
                        onTap: () => _snack(context,
                            'Email safety@trackr.app for urgent safety reports.')),
                  ]),
                  const SizedBox(height: PremiumSpacing.lg),
                  const GroupLabel('Frequently asked'),
                  for (final faq in faqs) ...[
                    _Faq(q: faq.$1, a: faq.$2),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Faq extends StatefulWidget {
  final String q, a;
  const _Faq({required this.q, required this.a});
  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: Container(
        padding: const EdgeInsets.all(PremiumSpacing.md),
        decoration: PremiumEffects.card(radius: PremiumRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(widget.q, style: PremiumTextStyles.titleSmall)),
                TrackrIcon(_open ? 'chevU' : 'chevD',
                    size: 18, color: PremiumColors.textMuted),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: 8),
              Text(widget.a,
                  style: PremiumTextStyles.bodySmall.copyWith(
                      color: PremiumColors.textSecondary, height: 1.55)),
            ],
          ],
        ),
      ),
    );
  }
}
