// Analytics tab backed by Firestore trip history and current fleet state.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/vehicle_provider.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_toast.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final vehicles = context.watch<VehicleProvider>().vehicles;
    final since = DateTime.now().subtract(const Duration(days: 7));

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackrHeader(
            title: 'Analytics',
            eyebrow: 'This week',
            compact: true,
            actions: [
              TrackrIconButton('share', onTap: () async {
                final totalMi =
                    vehicles.fold<int>(0, (s, v) => s + v.distanceTotal);
                await Clipboard.setData(ClipboardData(
                    text:
                        'Trackr analytics: $totalMi mi across ${vehicles.length} vehicle(s) this week.'));
                if (context.mounted) {
                  TrackrToast.success(context, 'Analytics summary copied.');
                }
              }),
            ],
          ),
          Expanded(
            child: uid == null
                ? _EmptyAnalytics(vehicles: vehicles)
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .collection('trip_history')
                        .where('endTime',
                            isGreaterThanOrEqualTo: Timestamp.fromDate(since))
                        .snapshots(),
                    builder: (context, snap) {
                      final trips = snap.data?.docs
                              .map((d) => d.data())
                              .toList(growable: false) ??
                          const <Map<String, dynamic>>[];
                      return _AnalyticsBody(vehicles: vehicles, trips: trips);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  final List vehicles;
  final List<Map<String, dynamic>> trips;
  const _AnalyticsBody({required this.vehicles, required this.trips});

  @override
  Widget build(BuildContext context) {
    final totalMi = trips.fold<double>(
      vehicles.fold<double>(0, (s, dynamic v) => s + (v.distanceTotal as int)),
      (s, t) =>
          s +
          ((t['totalDistance'] ?? t['distanceMiles'] ?? 0) as num).toDouble(),
    );
    final spark = List<double>.filled(7, 0);
    for (final trip in trips) {
      final ts = trip['endTime'] ?? trip['startTime'];
      if (ts is Timestamp) {
        spark[ts.toDate().weekday - 1] +=
            ((trip['totalDistance'] ?? trip['distanceMiles'] ?? 1) as num)
                .toDouble();
      }
    }
    final max = spark.fold<double>(1, (a, b) => a > b ? a : b);
    final avgSpeed = trips.isEmpty
        ? 0
        : trips.fold<double>(
                0,
                (s, t) =>
                    s +
                    ((t['avgSpeed'] ?? t['averageSpeed'] ?? 0) as num)
                        .toDouble()) /
            trips.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          PremiumSpacing.xl, 0, PremiumSpacing.xl, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(PremiumSpacing.lg),
          decoration: PremiumEffects.card(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(
                          style: PremiumTextStyles.displayMedium
                              .copyWith(fontSize: 38),
                          children: [
                            TextSpan(text: totalMi.toStringAsFixed(0)),
                            TextSpan(
                              text: ' mi',
                              style: PremiumTextStyles.bodyLarge
                                  .copyWith(color: PremiumColors.textMuted),
                            ),
                          ],
                        )),
                        const SizedBox(height: 4),
                        Text('Distance driven across all vehicles',
                            style: PremiumTextStyles.bodySmall
                                .copyWith(color: PremiumColors.textSecondary)),
                      ],
                    ),
                  ),
                  StatusPill(
                    color: trips.isEmpty
                        ? PremiumColors.textMuted
                        : PremiumColors.success,
                    label: trips.isEmpty ? 'No trips' : 'Live data',
                  ),
                ],
              ),
              const SizedBox(height: PremiumSpacing.lg),
              SizedBox(
                height: 64,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final v in spark)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 6 + 58 * (v / max),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                PremiumColors.primary.withValues(alpha: 0.4),
                                PremiumColors.primary
                              ],
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final d in ['Mon', 'Wed', 'Fri', 'Sun'])
                    Text(d,
                        style: PremiumTextStyles.labelSmall
                            .copyWith(color: PremiumColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PremiumSpacing.md),
        StatTriple([
          ('${trips.length}', 'Trips', null),
          ('${vehicles.length}', 'Vehicles', null),
          ('${avgSpeed.round()}', 'Avg mph', null),
        ]),
        const SizedBox(height: PremiumSpacing.md),
        Container(
          padding: const EdgeInsets.all(PremiumSpacing.lg),
          decoration: PremiumEffects.card(),
          child: Row(
            children: [
              const TrackrMark(size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guardian impact',
                        style: PremiumTextStyles.titleSmall),
                    Text(
                      'Recovered, sightings and proximity impact will appear here once Flare events are recorded.',
                      style: PremiumTextStyles.bodySmall
                          .copyWith(color: PremiumColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PremiumSpacing.md),
        _Upsell(onTap: () => context.push('/paywall')),
      ],
    );
  }
}

class _EmptyAnalytics extends StatelessWidget {
  final List vehicles;
  const _EmptyAnalytics({required this.vehicles});

  @override
  Widget build(BuildContext context) =>
      _AnalyticsBody(vehicles: vehicles, trips: const []);
}

class _Upsell extends StatelessWidget {
  final VoidCallback onTap;
  const _Upsell({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(PremiumRadius.lg),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Unlock route history',
                    style: PremiumTextStyles.titleSmall),
                const SizedBox(height: 3),
                Text('Trips, geofences & live tracking',
                    style: PremiumTextStyles.bodySmall
                        .copyWith(color: PremiumColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          PrimaryButton('Premium',
              icon: 'crown', block: false, large: false, onTap: onTap),
        ],
      ),
    );
  }
}
