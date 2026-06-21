// /pitch — one screen, one story: the Flare Network.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';

class PitchScreen extends StatefulWidget {
  const PitchScreen({super.key});
  @override
  State<PitchScreen> createState() => _PitchScreenState();
}

class _PitchScreenState extends State<PitchScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ping =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  static const _rows = [
    ['shield', 'Always-on guardians', '1,840 phones watching near you right now'],
    ['broadcast', 'Instant broadcast', 'A plate goes out to everyone in a 20-mile radius'],
    ['pin', 'Private by design', 'You only ever see alerts — never people'],
  ];

  @override
  void dispose() {
    _ping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.42,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MapBackdrop(
                  child: Center(
                    child: SizedBox(
                      width: 120, height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _ping,
                            builder: (context, _) {
                              final t = _ping.value;
                              return Opacity(
                                opacity: (1 - t) * 0.5,
                                child: Container(
                                  width: 40 + t * 80, height: 40 + t * 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: PremiumColors.lime.withValues(alpha: 0.6)),
                                  ),
                                ),
                              );
                            },
                          ),
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: PremiumColors.markGradient,
                              boxShadow: [BoxShadow(color: PremiumColors.primary.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2)],
                            ),
                            child: const Center(child: TrackrIcon('radar', size: 24, color: PremiumColors.limeInk)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Positioned(top: 60, left: 28, child: _Chip(icon: 'pin', text: '0.4 mi away')),
                const Positioned(bottom: 70, right: 28, child: _Chip(icon: 'alert', text: 'Plate match')),
                Positioned(
                  bottom: 0, left: 0, right: 0, height: 80,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.transparent, PremiumColors.background],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, PremiumSpacing.sm, PremiumSpacing.xl, PremiumSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('THE FLARE NETWORK',
                      style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted, letterSpacing: 3)),
                  const SizedBox(height: PremiumSpacing.md),
                  Text('When one car is stolen,\nthe whole city looks.', style: PremiumTextStyles.displayMedium),
                  const SizedBox(height: PremiumSpacing.md),
                  Text(
                    'Report a vehicle and every Trackr nearby quietly scans for it. The moment it passes someone, you get a location — no cameras, no waiting.',
                    style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary, height: 1.55),
                  ),
                  const SizedBox(height: PremiumSpacing.xl),
                  for (final r in _rows) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: PremiumColors.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                          child: Center(child: TrackrIcon(r[0], size: 20, color: PremiumColors.primary)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r[1], style: PremiumTextStyles.titleSmall),
                              const SizedBox(height: 2),
                              Text(r[2], style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PremiumSpacing.lg),
                  ],
                  const SizedBox(height: 4),
                  PrimaryButton('Create free account', onTap: () => context.go('/register')),
                  const SizedBox(height: 10),
                  SoftButton('Look up a plate first', onTap: () => context.go('/search')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String icon, text;
  const _Chip({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TrackrIcon(icon, size: 13, color: PremiumColors.lime),
          const SizedBox(width: 6),
          Text(text, style: PremiumTextStyles.labelSmall),
        ],
      ),
    );
  }
}
