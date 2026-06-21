// Fleet tab — the landing screen. Stat strip, filter chips, vehicle list.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../utils/premium_design_system.dart';
import '../data/trackr_data.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_chrome.dart';

class FleetScreen extends StatefulWidget {
  const FleetScreen({super.key});

  @override
  State<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends State<FleetScreen> {
  int _chip = 0;
  static const _chips = ['All', 'Active', 'Parked', 'Alert'];

  @override
  Widget build(BuildContext context) {
    final vp = context.watch<VehicleProvider>();
    final allVehicles = vp.vehicles;
    final active = allVehicles.where((v) => v.isActive).length;
    final alerts = allVehicles.where((v) => v.isStolen).length;
    final filtered = _chip == 0 ? allVehicles
        : _chip == 1 ? allVehicles.where((v) => v.isActive).toList()
        : _chip == 2 ? allVehicles.where((v) => v.status == 'parked').toList()
        : allVehicles.where((v) => v.isStolen).toList();

    if (vp.loading) {
      return const Center(child: CircularProgressIndicator(color: PremiumColors.primary));
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackrHeader(
            title: 'My Fleet',
            compact: true,
            actions: [
              TrackrIconButton('search', onTap: () => context.push('/fleet-search')),
              const SizedBox(width: 8),
              TrackrIconButton('plus', onTap: () => context.push('/settings/devices')),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, 0, PremiumSpacing.xl, 120),
              children: [
                _statStrip(allVehicles.length, active, alerts),
                const SizedBox(height: PremiumSpacing.lg),
                _chipRow(allVehicles.length, active, allVehicles.length - active - alerts, alerts),
                const SizedBox(height: PremiumSpacing.md),
                ...filtered.map((v) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _VehicleCard(v),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statStrip(int total, int active, int alerts) {
    Widget cell(String k, String l, {Color? color, String? unit}) => Expanded(
          child: Column(
            children: [
              Text.rich(
                TextSpan(
                  style: PremiumTextStyles.displaySmall.copyWith(color: color, fontSize: 30),
                  children: [
                    TextSpan(text: k),
                    if (unit != null)
                      TextSpan(text: unit, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Text(l, style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
            ],
          ),
        );
    Widget div() => Container(width: 1, height: 34, color: PremiumColors.lineSoft);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
      decoration: PremiumEffects.card(),
      child: Row(
        children: [
          cell('$total', 'Vehicles'),
          div(),
          cell('$active', 'Active', color: PremiumColors.success),
          div(),
          cell('$alerts', 'Alert', color: alerts > 0 ? PremiumColors.ember : null),
          div(),
          cell('${TrackrData.distanceWeek}', 'This week', unit: ' mi'),
        ],
      ),
    );
  }

  Widget _chipRow(int total, int active, int parked, int alerts) {
    final counts = [total, active, parked, alerts];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final on = _chip == i;
          return GestureDetector(
            onTap: () => setState(() => _chip = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? PremiumColors.primary : PremiumColors.card,
                borderRadius: BorderRadius.circular(PremiumRadius.pill),
                border: Border.all(color: on ? Colors.transparent : PremiumColors.lineSoft),
              ),
              child: Row(
                children: [
                  Text(_chips[i],
                      style: PremiumTextStyles.labelMedium.copyWith(
                          color: on ? Colors.white : PremiumColors.textSecondary)),
                  const SizedBox(width: 6),
                  Text('${counts[i]}',
                      style: PremiumTextStyles.labelSmall.copyWith(
                          color: on ? Colors.white.withValues(alpha: 0.8) : PremiumColors.textMuted)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final TrackrVehicle v;
  const _VehicleCard(this.v);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PremiumColors.card,
      borderRadius: BorderRadius.circular(PremiumRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.lg),
        onTap: () => context.push('/vehicle/${v.id}'),
        child: Container(
          padding: const EdgeInsets.all(PremiumSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PremiumRadius.lg),
            border: Border.all(color: PremiumColors.lineSoft),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: v.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(PremiumRadius.md),
                ),
                child: Center(child: TrackrIcon('car', size: 26, color: v.accent)),
              ),
              const SizedBox(width: PremiumSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(v.name, style: PremiumTextStyles.titleMedium)),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(color: v.statusColor, shape: BoxShape.circle),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(v.licensePlate, style: PremiumTextStyles.mono(12, color: PremiumColors.textMuted)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TrackrIcon('pin', size: 13, color: PremiumColors.textMuted),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(v.currentAddress,
                              overflow: TextOverflow.ellipsis,
                              style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
                        ),
                        const SizedBox(width: 12),
                        TrackrIcon(v.isActive ? 'gauge' : 'clock', size: 13, color: PremiumColors.textMuted),
                        const SizedBox(width: 4),
                        Text(v.isActive ? '${v.currentSpeed} mph' : v.updatedLabel,
                            style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              TrackrIcon('chevR', size: 18, color: PremiumColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

