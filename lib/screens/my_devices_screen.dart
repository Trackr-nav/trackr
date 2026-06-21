import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/map_vehicle.dart';
import '../services/vehicle_service.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_buttons.dart';

class MyDevicesScreen extends StatelessWidget {
  const MyDevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = VehicleService();

    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackrHeader(
              title: 'My devices',
              eyebrow: 'Paired trackers',
              compact: true,
              onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
            ),
            Expanded(
              child: StreamBuilder<List<MapVehicle>>(
                stream: service.getUserVehiclesStream(),
                builder: (context, snapshot) {
                  final vehicles = snapshot.data ?? [];
                  final devices = vehicles.where((v) => v.hasTracker).toList();

                  if (snapshot.connectionState == ConnectionState.waiting && vehicles.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: PremiumColors.primary, strokeWidth: 2),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                        PremiumSpacing.xl, 0, PremiumSpacing.xl, PremiumSpacing.xxl),
                    child: Column(
                      children: [
                        if (devices.isEmpty)
                          const _Empty()
                        else
                          ...devices.map((v) => _DeviceCard(vehicle: v)),
                        const SizedBox(height: PremiumSpacing.md),
                        PrimaryButton('Pair a new tracker', icon: 'qr',
                            onTap: () => context.push('/add-vehicle')),
                        const SizedBox(height: PremiumSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: PremiumEffects.card(radius: PremiumRadius.md),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TrackrIcon('info', size: 16, color: PremiumColors.textMuted),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Scan the QR code on your Trackr device, or enter its serial number while adding a vehicle.',
                                  style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted),
                                ),
                              ),
                            ],
                          ),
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
}

class _DeviceCard extends StatelessWidget {
  final MapVehicle vehicle;
  const _DeviceCard({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final online = vehicle.trackerStatus == 'connected';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: PremiumEffects.card(radius: PremiumRadius.lg),
      child: Column(children: [
        Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: PremiumColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(PremiumRadius.sm),
            ),
            child: const Center(child: TrackrIcon('chip', size: 21, color: PremiumColors.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Trackr One', style: PremiumTextStyles.labelLarge),
              Text('on ${vehicle.name}',
                  style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
            ]),
          ),
          _StatusPill(
            label: online ? 'Online' : 'Offline',
            color: online ? PremiumColors.success : PremiumColors.textMuted,
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _Metric(label: 'Serial', value: vehicle.trackerImei ?? '—'),
          _Metric(label: 'Battery', value: '${vehicle.batteryLevel}%'),
        ]),
      ]),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label, value;
  const _Metric({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
        const SizedBox(height: 2),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: PremiumTextStyles.mono(12, color: PremiumColors.textPrimary)),
      ]),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
      ),
      child: Text(label, style: PremiumTextStyles.labelSmall.copyWith(color: color)),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: PremiumEffects.card(radius: PremiumRadius.lg),
      child: Column(children: [
        TrackrIcon('chip', size: 42, color: PremiumColors.textMuted),
        const SizedBox(height: 12),
        Text('No paired trackers', style: PremiumTextStyles.titleSmall),
        const SizedBox(height: 4),
        Text('Add a tracker to unlock live position, Flare and trip history.',
            textAlign: TextAlign.center,
            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
      ]),
    );
  }
}
