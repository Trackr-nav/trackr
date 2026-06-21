// /search — public plate/VIN lookup, pre-auth.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_result_card.dart';

class PublicSearchScreen extends StatefulWidget {
  const PublicSearchScreen({super.key});
  @override
  State<PublicSearchScreen> createState() => _PublicSearchScreenState();
}

class _PublicSearchScreenState extends State<PublicSearchScreen> {
  final _ctrl = TextEditingController();
  int _tab = 0; // 0=Plate 1=VIN 2=Reg
  bool _searching = false;
  List<Map<String, dynamic>> _results = [];
  bool _searched = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _ctrl.text.trim().toUpperCase();
    if (q.isEmpty) return;
    setState(() {
      _searching = true;
      _searched = true;
    });
    try {
      final fields = _tab == 1
          ? const ['vin']
          : _tab == 2
              ? const ['registrationNumber', 'registration', 'regNumber']
              : const ['licensePlate', 'plateNumber'];
      final results = <String, Map<String, dynamic>>{};
      for (final field in fields) {
        final snap = await FirebaseFirestore.instance
            .collection('public_vehicles')
            .where(field, isGreaterThanOrEqualTo: q)
            .where(field, isLessThan: '${q}z')
            .limit(8)
            .get();
        for (final doc in snap.docs) {
          results[doc.id] = {'id': doc.id, ...doc.data()};
        }
      }
      if (mounted) {
        setState(() {
          _results = results.values.take(10).toList();
          _searching = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _searching = false);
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
              title: 'Check a vehicle',
              eyebrow: 'Public lookup',
              subtitle: 'VIN, plate or registration — anyone can search, free.',
              onBack: () => context.go('/pitch'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
                children: [
                  _SearchBar(
                    controller: _ctrl,
                    hint: _tab == 1 ? 'Enter VIN…' : 'Enter plate number…',
                    onSubmit: _search,
                  ),
                  const SizedBox(height: PremiumSpacing.md),
                  SegControl(
                    options: const ['Plate', 'VIN', 'Reg №'],
                    onChanged: (i) => setState(() { _tab = i; _results = []; _searched = false; }),
                  ),
                  const SizedBox(height: PremiumSpacing.lg),
                  if (_searching)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(PremiumSpacing.xl),
                      child: CircularProgressIndicator(color: PremiumColors.primary, strokeWidth: 2),
                    ))
                  else if (_searched && _results.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(PremiumSpacing.lg),
                      decoration: PremiumEffects.card(radius: PremiumRadius.md),
                      child: Column(children: [
                        TrackrIcon('search', size: 36, color: PremiumColors.textMuted),
                        const SizedBox(height: 12),
                        Text('No records found', style: PremiumTextStyles.titleSmall),
                        const SizedBox(height: 4),
                        Text('This vehicle is not in the Trackr database.',
                            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted),
                            textAlign: TextAlign.center),
                      ]),
                    )
                  else
                    for (final r in _results) ...[
                      _buildResult(context, r),
                      const SizedBox(height: PremiumSpacing.md),
                    ],
                  const SizedBox(height: PremiumSpacing.lg),
                  _Upsell(onStart: () => context.go('/auth')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, Map<String, dynamic> r) {
    final isStolen = (r['status'] as String? ?? '') == 'stolen';
    final ts = r['reportedAt'];
    String ago = 'recently';
    if (ts != null) {
      try {
        final diff = DateTime.now().difference((ts as Timestamp).toDate());
        ago = diff.inMinutes < 60 ? '${diff.inMinutes} min ago' : '${diff.inHours} h ago';
      } catch (_) {}
    }
    if (isStolen) {
      return FlaggedResultCard(
        title: '${r['make'] ?? ''} ${r['model'] ?? ''}'.trim(),
        meta: '${r['licensePlate'] ?? ''} · ${r['year'] ?? ''} · ${r['color'] ?? ''}',
        reportedAgo: ago,
        lastSeen: r['lastKnownAddress'] as String? ?? 'Unknown location',
        sightings: '${(r['sightings'] as num?)?.toInt() ?? 0} guardian(s)',
        note: 'If you see this vehicle, do not approach. Report a sighting and authorities are notified.',
        onSpotted: () => context.push('/sighting'),
      );
    }
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: PremiumEffects.card(radius: PremiumRadius.md),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
              color: PremiumColors.success.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(PremiumRadius.md)),
          child: const Center(child: TrackrIcon('car', size: 22, color: PremiumColors.success)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${r['make'] ?? ''} ${r['model'] ?? ''}'.trim(), style: PremiumTextStyles.titleSmall),
          const SizedBox(height: 3),
          Text('${r['licensePlate'] ?? ''} · ${r['year'] ?? ''}',
              style: PremiumTextStyles.mono(11.5, color: PremiumColors.textMuted)),
        ])),
        const StatusPill(color: PremiumColors.success, label: 'Clear'),
      ]),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;
  const _SearchBar({required this.controller, required this.hint, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: PremiumColors.lineSoft),
      ),
      child: Row(children: [
        TrackrIcon('search', size: 18, color: PremiumColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            style: PremiumTextStyles.bodyMedium,
            cursorColor: PremiumColors.primary,
            onSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
            ),
          ),
        ),
        GestureDetector(
          onTap: onSubmit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: PremiumColors.primary,
              borderRadius: BorderRadius.circular(PremiumRadius.pill),
            ),
            child: Text('Search', style: PremiumTextStyles.labelSmall.copyWith(color: Colors.white)),
          ),
        ),
      ]),
    );
  }
}

class _Upsell extends StatelessWidget {
  final VoidCallback onStart;
  const _Upsell({required this.onStart});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: BoxDecoration(
        color: PremiumColors.cardElevated,
        borderRadius: BorderRadius.circular(PremiumRadius.lg),
        border: Border.all(color: PremiumColors.lineSoft),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Protect your own vehicles', style: PremiumTextStyles.titleSmall),
              const SizedBox(height: 3),
              Text('Add a car, arm it, and the network guards it 24/7.',
                  style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
            ]),
          ),
          const SizedBox(width: 10),
          PrimaryButton('Start', block: false, large: false, onTap: onStart),
        ],
      ),
    );
  }
}
