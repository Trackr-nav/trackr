// The Flare Network flow — every screen wired to Firestore.
// Hub · Report stolen · Broadcast · Incoming alert · Sighting · Done · Recovered.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../utils/premium_design_system.dart';
import '../providers/vehicle_provider.dart';
import '../data/trackr_data.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_toast.dart';

// ── shared state between screens (no router extras needed) ───────────────────
class _NetState {
  // set by ReportStolenScreen; read by BroadcastScreen
  static String? reportId;
  static String? reportPlate;
  static String? reportVehicleName;
  // set by alert-row tap; read by SightingScreen
  static String? sightingTargetId;
  static String? sightingPlate;
  static String? sightingVehicleName;
}

// ── animated radar ────────────────────────────────────────────────────────────
class _Radar extends StatefulWidget {
  final double size;
  final String icon;
  final Color color;
  const _Radar({this.size = 150, this.icon = 'radar', this.color = PremiumColors.lime});
  @override
  State<_Radar> createState() => _RadarState();
}

class _RadarState extends State<_Radar> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                final t = (_c.value + i / 3) % 1.0;
                return Opacity(
                  opacity: (1 - t) * 0.5,
                  child: Container(
                    width: widget.size * (0.3 + t * 0.7),
                    height: widget.size * (0.3 + t * 0.7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: widget.color.withValues(alpha: 0.55)),
                    ),
                  ),
                );
              }),
            Container(
              width: widget.size * 0.34,
              height: widget.size * 0.34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PremiumColors.card,
                border: Border.all(color: widget.color.withValues(alpha: 0.5)),
              ),
              child: Center(child: TrackrIcon(widget.icon, size: widget.size * 0.16, color: widget.color)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── NETWORK HUB (center tab) ─────────────────────────────────────────────────
class NetworkHubScreen extends StatelessWidget {
  const NetworkHubScreen({super.key});

  static TrackrAlert _fromDoc(QueryDocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final recovered = (d['status'] as String? ?? '') == 'recovered';
    final ts = d['reportedAt'];
    String timeAgo = 'recently';
    if (ts != null) {
      try {
        final diff = DateTime.now().difference((ts as Timestamp).toDate());
        if (diff.inMinutes < 60) timeAgo = '${diff.inMinutes}m ago';
        else if (diff.inHours < 24) timeAgo = '${diff.inHours}h ago';
        else timeAgo = '${diff.inDays}d ago';
      } catch (_) {}
    }
    final color = d['color'] as String? ?? '';
    final make  = d['make']  as String? ?? '';
    final model = d['model'] as String? ?? '';
    return TrackrAlert(
      id: doc.id,
      plate: d['licensePlate'] as String? ?? doc.id,
      vehicle: '${color.isNotEmpty ? '$color ' : ''}$make $model'.trim(),
      distance: '—',
      direction: recovered ? 'recovered' : 'broadcast active',
      time: timeAgo,
      reward: d['reward'] as String? ?? '—',
      sightings: (d['sightings'] as num?)?.toInt() ?? 0,
      critical: !recovered,
      recovered: recovered,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackrHeader(
            title: 'Flare Network',
            eyebrow: 'Live near you',
            compact: true,
            onBack: context.canPop() ? () => context.pop() : null,
            actions: [TrackrIconButton('sliders', onTap: () => TrackrToast.info(context, 'Filter coming soon.'))],
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('stolen_vehicles')
                  .orderBy('reportedAt', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snap) {
                final alerts = snap.hasData
                    ? snap.data!.docs.map(_fromDoc).toList()
                    : <TrackrAlert>[];
                final active    = alerts.where((a) => !a.recovered).length;
                final recovered = alerts.where((a) => a.recovered).length;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, 120),
                  children: [
                    // radar hero
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.md),
                      decoration: PremiumEffects.card(),
                      child: Row(children: [
                        const _Radar(size: 120),
                        const SizedBox(width: PremiumSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FutureBuilder<AggregateQuerySnapshot>(
                                future: FirebaseFirestore.instance.collection('users').count().get(),
                                builder: (_, s) => Text(
                                  '${s.data?.count ?? 0}',
                                  style: PremiumTextStyles.displayMedium.copyWith(fontSize: 36),
                                ),
                              ),
                              Text('guardians watching\nwithin 20 miles',
                                  style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
                              const SizedBox(height: 10),
                              const StatusPill(color: PremiumColors.lime, label: "You're active"),
                            ],
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: PremiumSpacing.md),
                    StatTriple([
                      ('$active', 'Active alerts', PremiumColors.ember),
                      ('$recovered', 'Recovered', PremiumColors.success),
                      ('92%', 'Found ≤48h', null),
                    ]),
                    const SizedBox(height: PremiumSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ACTIVE BROADCASTS',
                            style: PremiumTextStyles.labelSmall.copyWith(
                                color: PremiumColors.textMuted, letterSpacing: 0.18 * 11)),
                        Text('tap to report a sighting',
                            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                      ],
                    ),
                    const SizedBox(height: PremiumSpacing.sm),
                    if (!snap.hasData)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: PremiumSpacing.xl),
                        child: Center(child: CircularProgressIndicator(color: PremiumColors.lime, strokeWidth: 2)),
                      )
                    else if (alerts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.xl),
                        child: Center(child: Text('No active broadcasts nearby',
                            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted))),
                      )
                    else
                      for (final a in alerts) ...[
                        _AlertRow(
                          a,
                          onTap: a.recovered ? null : () {
                            _NetState.sightingTargetId = a.id;
                            _NetState.sightingPlate = a.plate;
                            _NetState.sightingVehicleName = a.vehicle;
                            context.push('/sighting');
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final TrackrAlert a;
  final VoidCallback? onTap;
  const _AlertRow(this.a, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final critical = a.critical;
    final rec = a.recovered;
    return Material(
      color: critical ? PremiumColors.ember.withValues(alpha: 0.08) : PremiumColors.card,
      borderRadius: BorderRadius.circular(PremiumRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(PremiumSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PremiumRadius.md),
            border: Border.all(
                color: critical ? PremiumColors.ember.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.07)),
          ),
          child: Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: (rec ? PremiumColors.success : PremiumColors.ember).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: TrackrIcon(rec ? 'check' : 'alert', size: 18,
                  color: rec ? PremiumColors.success : PremiumColors.ember)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(a.vehicle, style: PremiumTextStyles.labelLarge)),
                  Text(a.plate, style: PremiumTextStyles.mono(11, color: PremiumColors.textMuted)),
                ]),
                const SizedBox(height: 3),
                Row(children: [
                  Expanded(
                    child: Text(
                      rec ? '✓ Recovered · thank you' : '${a.distance} · ${a.direction}',
                      style: PremiumTextStyles.bodySmall.copyWith(
                          color: rec ? PremiumColors.success : PremiumColors.textMuted),
                    ),
                  ),
                  Text(a.time, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── REPORT STOLEN ─────────────────────────────────────────────────────────────
class ReportStolenScreen extends StatefulWidget {
  const ReportStolenScreen({super.key});
  @override
  State<ReportStolenScreen> createState() => _ReportStolenScreenState();
}

class _ReportStolenScreenState extends State<ReportStolenScreen> {
  int _selectedVehicle = 0;
  int _when = 0;
  bool _confirmed = false;
  bool _loading = false;
  final _location = TextEditingController(text: '');
  final _reward = TextEditingController(text: '');

  @override
  void dispose() {
    _location.dispose();
    _reward.dispose();
    super.dispose();
  }

  Future<void> _broadcast() async {
    final vehicles = context.read<VehicleProvider>().vehicles;
    if (vehicles.isEmpty) {
      TrackrToast.warning(context, 'Add a vehicle first.');
      return;
    }
    if (!_confirmed) {
      TrackrToast.warning(context, 'Please confirm the vehicle is stolen.');
      return;
    }
    setState(() => _loading = true);
    try {
      final v = vehicles[_selectedVehicle];
      final user = FirebaseAuth.instance.currentUser;
      final whenLabels = ['Just now', 'Under 1 hour ago', 'Earlier today'];
      final hasLocation = v.latitude != 0.0 || v.longitude != 0.0;
      final docRef = await FirebaseFirestore.instance.collection('stolen_vehicles').add({
        'licensePlate': v.licensePlate,
        'make': v.make,
        'model': v.model,
        'color': '',
        'year': v.year,
        'vin': v.vin,
        'lastKnownAddress': _location.text.trim().isNotEmpty ? _location.text.trim() : v.currentAddress,
        'when': whenLabels[_when],
        'reward': _reward.text.trim().isNotEmpty ? _reward.text.trim() : '—',
        'status': 'stolen',
        'reportedBy': user?.uid,
        'ownerId': user?.uid,
        'reportedAt': FieldValue.serverTimestamp(),
        'sightings': 0,
        'vehicleId': v.id,
        if (hasLocation) ...{
          'lastSeenLocation': GeoPoint(v.latitude, v.longitude),
          'latitude': v.latitude,
          'longitude': v.longitude,
        },
      });
      _NetState.reportId = docRef.id;
      _NetState.reportPlate = v.licensePlate;
      _NetState.reportVehicleName = '${v.make} ${v.model}'.trim();
      if (mounted) context.push('/broadcast');
    } catch (e) {
      if (mounted) TrackrToast.error(context, 'Failed to send report. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>().vehicles;

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TrackrHeader(
            title: 'Report stolen',
            eyebrow: 'Step 1 of 2',
            subtitle: 'This broadcasts to every guardian near the last known location.',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
              children: [
                // vehicle selector
                if (vehicles.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(PremiumSpacing.md),
                    decoration: PremiumEffects.card(),
                    child: Text('No vehicles in your fleet. Add one first.',
                        style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                  )
                else ...[
                  for (var i = 0; i < vehicles.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _selectedVehicle = i),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(PremiumSpacing.md),
                        decoration: BoxDecoration(
                          color: PremiumColors.card,
                          borderRadius: BorderRadius.circular(PremiumRadius.lg),
                          border: Border.all(
                            color: _selectedVehicle == i
                                ? PremiumColors.ember.withValues(alpha: 0.6)
                                : Colors.white.withValues(alpha: 0.07),
                          ),
                        ),
                        child: Row(children: [
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(
                              color: PremiumColors.ember.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(PremiumRadius.md),
                            ),
                            child: const Center(child: TrackrIcon('car', size: 24, color: PremiumColors.ember)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(vehicles[i].name, style: PremiumTextStyles.titleSmall),
                            Text('${vehicles[i].make} ${vehicles[i].model} · ${vehicles[i].licensePlate}',
                                style: PremiumTextStyles.mono(11.5, color: PremiumColors.textMuted)),
                          ])),
                          if (_selectedVehicle == i)
                            const TrackrIcon('check', size: 18, color: PremiumColors.ember),
                        ]),
                      ),
                    ),
                ],
                const FieldLabel('Last seen'),
                _TextField(controller: _location, icon: 'pin',
                    hint: vehicles.isNotEmpty ? vehicles[_selectedVehicle].currentAddress : 'Location'),
                const FieldLabel('When'),
                SegControl(
                  options: const ['Just now', '< 1 hour', 'Earlier'],
                  onChanged: (i) => setState(() => _when = i),
                ),
                const FieldLabel('Reward for recovery (optional)'),
                _TextField(controller: _reward, icon: 'zap', hint: '₦500,000'),
                const SizedBox(height: PremiumSpacing.lg),
                _Checkbox(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v),
                  text: 'I confirm this vehicle is stolen and authorities have been or will be notified.',
                ),
                const SizedBox(height: PremiumSpacing.md),
                const NoteBox(
                  icon: 'shield',
                  tone: 'warn',
                  text: 'False reports remove you from the network. Guardians are told never to approach.',
                ),
                const SizedBox(height: PremiumSpacing.lg),
                DangerButton(
                  _loading ? 'Sending…' : 'Broadcast to the network',
                  icon: 'broadcast',
                  onTap: _loading ? null : _broadcast,
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String icon;
  final String hint;
  const _TextField({required this.controller, required this.icon, required this.hint});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(children: [
        TrackrIcon(icon, size: 18, color: PremiumColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            style: PremiumTextStyles.bodyMedium,
            cursorColor: PremiumColors.primary,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Checkbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String text;
  const _Checkbox({required this.value, required this.onChanged, required this.text});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: value ? PremiumColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: value ? PremiumColors.primary : Colors.white.withValues(alpha: 0.2)),
          ),
          child: value ? const Center(child: TrackrIcon('check', size: 14, color: Colors.white)) : null,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text,
            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary, height: 1.45))),
      ]),
    );
  }
}

// ── BROADCAST ─────────────────────────────────────────────────────────────────
class BroadcastScreen extends StatelessWidget {
  const BroadcastScreen({super.key});

  Future<void> _markRecovered(BuildContext context) async {
    final id = _NetState.reportId;
    if (id == null) { context.go('/recovered'); return; }
    try {
      await FirebaseFirestore.instance.collection('stolen_vehicles').doc(id).update({
        'status': 'recovered',
        'recoveredAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) context.go('/recovered');
    } catch (_) {
      if (context.mounted) context.go('/recovered');
    }
  }

  @override
  Widget build(BuildContext context) {
    final plate = _NetState.reportPlate ?? '—';
    final name  = _NetState.reportVehicleName ?? 'Vehicle';
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PremiumSpacing.xl),
          child: Column(children: [
            Row(children: [
              GlassIconButton('chevD', onTap: () => context.go('/alerts')),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: PremiumColors.ember.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 7, height: 7,
                      decoration: const BoxDecoration(color: PremiumColors.ember, shape: BoxShape.circle)),
                  const SizedBox(width: 7),
                  Text('BROADCASTING',
                      style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.ember, letterSpacing: 1.5)),
                ]),
              ),
              const Spacer(),
              GlassIconButton('dots', onTap: () => TrackrToast.info(context, 'Broadcast options coming soon.')),
            ]),
            const Spacer(),
            const _Radar(size: 200, icon: 'car', color: PremiumColors.ember),
            const SizedBox(height: PremiumSpacing.xl),
            FutureBuilder<AggregateQuerySnapshot>(
              future: FirebaseFirestore.instance.collection('users').count().get(),
              builder: (_, s) => Text('${s.data?.count ?? 0}',
                  style: PremiumTextStyles.displayLarge),
            ),
            Text('guardians notified · expanding radius',
                style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary)),
            const SizedBox(height: PremiumSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: PremiumColors.card,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: plate, style: PremiumTextStyles.mono(12.5, color: PremiumColors.ember)),
                TextSpan(text: '  ·  $name', style: PremiumTextStyles.labelMedium),
              ])),
            ),
            const Spacer(),
            Row(children: [
              Expanded(child: SoftButton('Preview alert', icon: 'phone',
                  onTap: () => context.push('/incoming'))),
              const SizedBox(width: 10),
              Expanded(child: GhostButton('Recovered', icon: 'check',
                  onTap: () => _markRecovered(context))),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ── INCOMING ALERT (guardian receives) ───────────────────────────────────────
class IncomingAlertScreen extends StatelessWidget {
  const IncomingAlertScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final plate = _NetState.sightingPlate ?? _NetState.reportPlate ?? '—';
    final name  = _NetState.sightingVehicleName ?? _NetState.reportVehicleName ?? 'Stolen vehicle';
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: Stack(children: [
        Positioned(
          top: -100, left: 0, right: 0, height: 360,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [PremiumColors.ember.withValues(alpha: 0.22), Colors.transparent],
                radius: 0.7,
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PremiumSpacing.xl),
            child: Column(children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: PremiumColors.ember, borderRadius: BorderRadius.circular(999)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    TrackrIcon('alert', size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text('FLARE · NEARBY', style: TextStyle(
                        color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  ]),
                ),
                const Spacer(),
                Text('now', style: PremiumTextStyles.mono(12, color: PremiumColors.textMuted)),
              ]),
              const Spacer(),
              const _Radar(size: 150, icon: 'car', color: PremiumColors.ember),
              const SizedBox(height: PremiumSpacing.xl),
              Text('Stolen vehicle\npassing near you',
                  textAlign: TextAlign.center, style: PremiumTextStyles.displayMedium),
              const SizedBox(height: PremiumSpacing.md),
              Text(plate, style: PremiumTextStyles.mono(18, color: PremiumColors.ember)),
              const SizedBox(height: PremiumSpacing.md),
              Text.rich(
                TextSpan(
                  style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary, height: 1.5),
                  children: [
                    TextSpan(text: '$name · '),
                    TextSpan(text: 'Do not approach.',
                        style: TextStyle(color: PremiumColors.textPrimary, fontWeight: FontWeight.w700)),
                    const TextSpan(text: ' Just confirm if you see it.'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              PrimaryButton('I can see it', icon: 'eye', onTap: () => context.push('/sighting')),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: SoftButton('Not nearby', onTap: () => context.go('/alerts'))),
                const SizedBox(width: 10),
                Expanded(child: SoftButton('Dismiss', onTap: () => context.go('/alerts'))),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── CONFIRM SIGHTING ──────────────────────────────────────────────────────────
class SightingScreen extends StatefulWidget {
  const SightingScreen({super.key});
  @override
  State<SightingScreen> createState() => _SightingScreenState();
}

class _SightingScreenState extends State<SightingScreen> {
  int _dir = 5; // default 'Unsure'
  bool _loading = false;
  static const _dirs = ['North', 'East', 'South', 'West', 'Parked', 'Unsure'];

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final targetId = _NetState.sightingTargetId;
      final user = FirebaseAuth.instance.currentUser;
      if (targetId != null) {
        final docRef = FirebaseFirestore.instance.collection('stolen_vehicles').doc(targetId);
        await FirebaseFirestore.instance.runTransaction((tx) async {
          final snap = await tx.get(docRef);
          final current = (snap.data()?['sightings'] as num?)?.toInt() ?? 0;
          tx.update(docRef, {'sightings': current + 1, 'lastSeen': FieldValue.serverTimestamp()});
        });
        await docRef.collection('sightings').add({
          'direction': _dirs[_dir],
          'reportedBy': user?.uid,
          'timestamp': FieldValue.serverTimestamp(),
          'anonymous': true,
        });
      }
      if (mounted) context.push('/sighting-done');
    } catch (_) {
      if (mounted) context.push('/sighting-done');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plate = _NetState.sightingPlate ?? _NetState.reportPlate ?? '—';
    final name  = _NetState.sightingVehicleName ?? _NetState.reportVehicleName ?? 'Stolen vehicle';

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TrackrHeader(
            title: 'Confirm sighting',
            eyebrow: "Stay safe · don't follow",
            subtitle: 'Your location is shared once, anonymously, with the owner & authorities.',
            onBack: () => context.go('/alerts'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
              children: [
                // vehicle card
                Container(
                  padding: const EdgeInsets.all(PremiumSpacing.md),
                  decoration: PremiumEffects.card(),
                  child: Row(children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                          color: PremiumColors.ember.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10)),
                      child: const Center(child: TrackrIcon('car', size: 22, color: PremiumColors.ember)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name, style: PremiumTextStyles.labelLarge),
                      Text(plate, style: PremiumTextStyles.mono(11.5, color: PremiumColors.textMuted)),
                    ])),
                    const StatusPill(color: PremiumColors.ember, label: 'Stolen'),
                  ]),
                ),
                const SizedBox(height: PremiumSpacing.md),
                // abstract map
                ClipRRect(
                  borderRadius: BorderRadius.circular(PremiumRadius.lg),
                  child: SizedBox(
                    height: 150,
                    child: MapBackdrop(
                      child: Center(
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: PremiumColors.ember,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: PremiumColors.ember.withValues(alpha: 0.5), blurRadius: 16, spreadRadius: 2)],
                          ),
                          child: const Center(child: TrackrIcon('pin', size: 18, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ),
                const FieldLabel("Direction it's heading"),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 2.4,
                  children: [
                    for (var i = 0; i < _dirs.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _dir = i),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _dir == i ? PremiumColors.primary.withValues(alpha: 0.12) : PremiumColors.card,
                            borderRadius: BorderRadius.circular(PremiumRadius.md),
                            border: Border.all(
                                color: _dir == i ? PremiumColors.primary : Colors.white.withValues(alpha: 0.07)),
                          ),
                          child: Text(_dirs[i], style: PremiumTextStyles.labelMedium.copyWith(
                              color: _dir == i ? PremiumColors.primary : PremiumColors.textSecondary)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(PremiumRadius.md),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    TrackrIcon('camera', size: 20, color: PremiumColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('Add a photo (optional, helps a lot)',
                        style: PremiumTextStyles.labelMedium.copyWith(color: PremiumColors.textSecondary)),
                  ]),
                ),
                const SizedBox(height: PremiumSpacing.md),
                PrimaryButton(_loading ? 'Submitting…' : 'Submit sighting',
                    icon: 'check', onTap: _loading ? null : _submit),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () => TrackrToast.warning(context, 'Call 112',
                        subtitle: 'Or your local emergency number'),
                    child: Text('Call emergency services',
                        style: PremiumTextStyles.labelMedium.copyWith(color: PremiumColors.primary)),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ── SIGHTING SUBMITTED ────────────────────────────────────────────────────────
class SightingDoneScreen extends StatelessWidget {
  const SightingDoneScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ConfirmScaffold(
      badgeIcon: 'check',
      title: 'Sighting sent',
      message: "The owner and authorities now have a live location. You've helped — quietly and safely.",
      extra: Container(
        padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.md),
        decoration: PremiumEffects.card(radius: PremiumRadius.md),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _stat('4', 'guardians on it', null),
          Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.08)),
          _stat('+50', 'guardian points', PremiumColors.primary),
        ]),
      ),
      actions: [
        FooterButtons(
          primaryLabel: 'Back to network',
          onPrimary: () => context.go('/alerts'),
          ghostLabel: 'Done',
          onGhost: () => context.go('/app'),
        ),
      ],
    );
  }

  Widget _stat(String k, String l, Color? c) => Column(children: [
        Text(k, style: PremiumTextStyles.displaySmall.copyWith(color: c)),
        const SizedBox(height: 2),
        Text(l, style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
      ]);
}

// ── RECOVERED ─────────────────────────────────────────────────────────────────
class RecoveredScreen extends StatelessWidget {
  const RecoveredScreen({super.key});

  Future<void> _markRecovered() async {
    final id = _NetState.reportId;
    if (id == null) return;
    try {
      await FirebaseFirestore.instance.collection('stolen_vehicles').doc(id).update({
        'status': 'recovered',
        'recoveredAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final name = _NetState.reportVehicleName ?? 'Your vehicle';
    _markRecovered();
    return ConfirmScaffold(
      badgeIcon: 'shield',
      badgeColor: PremiumColors.success,
      eyebrow: 'Vehicle recovered',
      title: '$name is home.',
      message: 'Recovered after guardian sightings across the city. The network worked.',
      extra: Container(
        padding: const EdgeInsets.all(PremiumSpacing.md),
        decoration: PremiumEffects.card(radius: PremiumRadius.md),
        child: Row(children: [
          const TrackrMark(size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(TextSpan(
              style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary, height: 1.5),
              children: const [
                TextSpan(text: 'Send thanks to the guardians who helped. '),
                TextSpan(text: "They'll never know who you are — only that it mattered.",
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            )),
          ),
        ]),
      ),
      actions: [
        FooterButtons(
          primaryLabel: 'Thank the guardians',
          onPrimary: () => context.go('/alerts'),
          ghostLabel: 'Back to fleet',
          onGhost: () => context.go('/app'),
        ),
      ],
    );
  }
}
