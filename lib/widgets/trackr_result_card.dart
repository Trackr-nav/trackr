// Flagged result card + search bar — shared by search screens.
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';
import 'trackr_icon.dart';
import 'trackr_buttons.dart';
import 'trackr_chrome.dart';

class FlaggedResultCard extends StatelessWidget {
  final String title;
  final String meta;
  final String reportedAgo;
  final String lastSeen;
  final String sightings;
  final String note;
  final VoidCallback onSpotted;
  const FlaggedResultCard({
    super.key,
    required this.title,
    required this.meta,
    required this.reportedAgo,
    required this.lastSeen,
    required this.sightings,
    required this.note,
    required this.onSpotted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.lg),
        border: Border.all(color: PremiumColors.ember.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: PremiumColors.ember.withValues(alpha: 0.12),
            padding: const EdgeInsets.symmetric(horizontal: PremiumSpacing.md, vertical: 9),
            child: Row(
              children: [
                TrackrIcon('alert', size: 16, color: PremiumColors.ember),
                const SizedBox(width: 8),
                Text('Flagged on the Flare Network',
                    style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.ember)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(PremiumSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: PremiumColors.ember.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(PremiumRadius.md)),
                      child: const Center(child: TrackrIcon('car', size: 26, color: PremiumColors.ember)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: PremiumTextStyles.titleMedium.copyWith(fontSize: 17)),
                          const SizedBox(height: 3),
                          Text(meta, style: PremiumTextStyles.mono(12, color: PremiumColors.textMuted)),
                        ],
                      ),
                    ),
                    const StatusPill(color: PremiumColors.ember, label: 'Stolen'),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.md),
                Row(
                  children: [
                    _cell('Status', 'Reported stolen', PremiumColors.ember),
                    _cell('Reported', reportedAgo, null),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _cell('Last seen', lastSeen, null),
                    _cell('Sightings', sightings, null),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.md),
                Container(
                  padding: const EdgeInsets.all(PremiumSpacing.md),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(PremiumRadius.md)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrackrIcon('shield', size: 16, color: PremiumColors.textMuted),
                      const SizedBox(width: 10),
                      Expanded(child: Text(note, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary, height: 1.5))),
                    ],
                  ),
                ),
                const SizedBox(height: PremiumSpacing.md),
                DangerButton("I've seen this vehicle", icon: 'pin', onTap: onSpotted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(String k, String v, Color? color) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(k, style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
            const SizedBox(height: 3),
            Text(v, style: PremiumTextStyles.labelLarge.copyWith(color: color ?? PremiumColors.textPrimary)),
          ],
        ),
      );
}

/// Pill search bar used across search screens.
class TrackrSearchBar extends StatelessWidget {
  final String value;
  final String hint;
  const TrackrSearchBar({super.key, this.value = '', this.hint = 'Plate, VIN or registration'});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          TrackrIcon('search', size: 20, color: PremiumColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: value.isNotEmpty ? TextEditingController(text: value) : null,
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
          TrackrIcon('chevR', size: 20, color: PremiumColors.textMuted),
        ],
      ),
    );
  }
}
