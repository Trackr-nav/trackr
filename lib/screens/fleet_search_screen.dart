// In-app authenticated search.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/premium_design_system.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_result_card.dart';

class FleetSearchScreen extends StatefulWidget {
  const FleetSearchScreen({super.key});
  @override
  State<FleetSearchScreen> createState() => _FleetSearchScreenState();
}

class _FleetSearchScreenState extends State<FleetSearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  List<Map<String, dynamic>> _publicResults = [];
  bool _searching = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final trimmed = q.trim().toUpperCase();
    if (trimmed.isEmpty) {
      setState(() { _publicResults = []; _searching = false; });
      return;
    }
    setState(() => _searching = true);
    try {
      final results = <String, Map<String, dynamic>>{};
      for (final field in const [
        'licensePlate',
        'plateNumber',
        'vin',
        'registrationNumber',
        'registration',
        'regNumber',
      ]) {
        final snap = await FirebaseFirestore.instance
            .collection('public_vehicles')
            .where(field, isGreaterThanOrEqualTo: trimmed)
            .where(field, isLessThan: '${trimmed}z')
            .limit(8)
            .get();
        for (final doc in snap.docs) {
          results[doc.id] = {'id': doc.id, ...doc.data()};
        }
      }
      if (mounted) {
        setState(() {
          _publicResults = results.values.take(12).toList();
          _searching = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>().vehicles;
    final filtered = _query.isEmpty
        ? vehicles
        : vehicles.where((v) =>
            v.name.toLowerCase().contains(_query.toLowerCase()) ||
            v.licensePlate.toLowerCase().contains(_query.toLowerCase()) ||
            v.make.toLowerCase().contains(_query.toLowerCase()) ||
            v.model.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(title: 'Search', compact: true, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xl),
                children: [
                  _SearchBar(
                    controller: _ctrl,
                    onChanged: (q) {
                      setState(() => _query = q);
                      _search(q);
                    },
                  ),
                  const SizedBox(height: PremiumSpacing.md),
                  const SegControl(options: ['My fleet', 'Plate database']),

                  // Fleet results
                  const GroupLabel('In your fleet'),
                  if (vehicles.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
                      child: Center(child: Text('No vehicles yet — tap + to add one',
                          style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted))),
                    )
                  else if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
                      child: Center(child: Text('No match in your fleet',
                          style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted))),
                    )
                  else
                    ListGroup(
                      children: [
                        for (final v in filtered)
                          InkWell(
                            onTap: () => context.push('/vehicle/${v.id}'),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: PremiumSpacing.md, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42, height: 42,
                                    decoration: BoxDecoration(
                                        color: v.accent.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(10)),
                                    child: Center(child: TrackrIcon('car', size: 22, color: v.accent)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(v.name, style: PremiumTextStyles.labelLarge),
                                        const SizedBox(height: 2),
                                        Text('${v.licensePlate} · ${v.make} ${v.model}',
                                            style: PremiumTextStyles.mono(11.5, color: PremiumColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                  StatusPill(color: v.statusColor, label: v.statusLabel),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),

                  // Public plate database results
                  const GroupLabel('Public plate database'),
                  if (_searching)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
                      child: Center(child: CircularProgressIndicator(color: PremiumColors.primary, strokeWidth: 2)),
                    )
                  else if (_publicResults.isEmpty && _query.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
                      child: Center(child: Text('No results in the public database',
                          style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted))),
                    )
                  else
                    for (final r in _publicResults) ...[
                      _buildPublicResult(context, r),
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

  Widget _buildPublicResult(BuildContext context, Map<String, dynamic> r) {
    final isStolen = (r['status'] as String? ?? '') == 'stolen';
    if (isStolen) {
      final ts = r['reportedAt'];
      String ago = 'recently';
      if (ts != null) {
        try {
          final diff = DateTime.now().difference((ts as Timestamp).toDate());
          ago = diff.inMinutes < 60 ? '${diff.inMinutes} min ago' : '${diff.inHours} h ago';
        } catch (_) {}
      }
      return FlaggedResultCard(
        title: '${r['make'] ?? ''} ${r['model'] ?? ''}'.trim(),
        meta: '${r['licensePlate'] ?? ''} · ${r['year'] ?? ''} · ${r['color'] ?? ''}',
        reportedAgo: ago,
        lastSeen: r['lastKnownAddress'] as String? ?? 'Unknown',
        sightings: '${(r['sightings'] as num?)?.toInt() ?? 0} guardian(s)',
        note: 'Do not approach. Report a sighting and authorities are notified.',
        onSpotted: () => context.push('/sighting'),
      );
    }
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: PremiumEffects.card(radius: PremiumRadius.md),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: PremiumColors.success.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
          child: const Center(child: TrackrIcon('car', size: 20, color: PremiumColors.success)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${r['make'] ?? ''} ${r['model'] ?? ''}'.trim(), style: PremiumTextStyles.labelLarge),
          Text('${r['licensePlate'] ?? ''} · ${r['year'] ?? ''}',
              style: PremiumTextStyles.mono(11.5, color: PremiumColors.textMuted)),
        ])),
        StatusPill(color: PremiumColors.success, label: 'Clear'),
      ]),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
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
            onChanged: onChanged,
            style: PremiumTextStyles.bodyMedium,
            cursorColor: PremiumColors.primary,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: 'Plate, VIN, vehicle name…',
              hintStyle: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
            ),
          ),
        ),
        if (controller.text.isNotEmpty)
          GestureDetector(
            onTap: () { controller.clear(); onChanged(''); },
            child: TrackrIcon('x', size: 16, color: PremiumColors.textMuted),
          ),
      ]),
    );
  }
}
