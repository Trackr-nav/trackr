// /paywall — Trackr Premium.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _plan = 0; // 0 yearly, 1 monthly

  static const _feats = [
    ['pin', 'Live location', 'Real-time tracking, every few seconds'],
    ['route', 'Route history', 'Replay every trip, set geofences'],
    ['stats', 'Deep analytics', 'Driving scores, costs & insights'],
    ['zap', 'Priority broadcast', 'Your alerts reach the network first'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(
                  PremiumSpacing.xl, 56, PremiumSpacing.xl, PremiumSpacing.xl),
              children: [
                const Center(child: TrackrMark(size: 56, glow: true)),
                const SizedBox(height: PremiumSpacing.lg),
                Center(
                    child: Text('Trackr Premium',
                        style: PremiumTextStyles.displaySmall)),
                const SizedBox(height: PremiumSpacing.sm),
                Center(
                  child: Text(
                    'The network protects everyone for free. Premium gives you the full picture.',
                    textAlign: TextAlign.center,
                    style: PremiumTextStyles.bodyMedium
                        .copyWith(color: PremiumColors.textSecondary),
                  ),
                ),
                const SizedBox(height: PremiumSpacing.xl),
                for (final f in _feats) ...[
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color:
                                PremiumColors.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10)),
                        child: Center(
                            child: TrackrIcon(f[0],
                                size: 19, color: PremiumColors.primary)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f[1], style: PremiumTextStyles.titleSmall),
                            Text(f[2],
                                style: PremiumTextStyles.bodySmall
                                    .copyWith(color: PremiumColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: PremiumSpacing.md),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                        child: _PlanCard(
                            selected: _plan == 0,
                            name: 'Yearly',
                            price: '₦14,000',
                            per: '/yr',
                            note:
                                'Tracker hardware sold separately at ₦100,000 each',
                            badge: 'Best value',
                            onTap: () => setState(() => _plan = 0))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _PlanCard(
                            selected: _plan == 1,
                            name: 'Monthly',
                            price: '₦2,000',
                            per: '/mo',
                            note: 'Cancel anytime',
                            onTap: () => setState(() => _plan = 1))),
                  ],
                ),
                const SizedBox(height: PremiumSpacing.lg),
                PrimaryButton('Start 7-day free trial',
                    icon: 'crown', onTap: () => context.go('/app')),
                const SizedBox(height: PremiumSpacing.md),
                Center(
                  child: Text(
                      'Then ₦14,000/yr · Tracker device ₦100,000 each · Network features stay free',
                      textAlign: TextAlign.center,
                      style: PremiumTextStyles.bodySmall
                          .copyWith(color: PremiumColors.textMuted)),
                ),
              ],
            ),
            Positioned(
              top: 4,
              right: 0,
              child: GlassIconButton('x',
                  onTap: () =>
                      context.canPop() ? context.pop() : context.go('/app')),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final bool selected;
  final String name, price, per, note;
  final String? badge;
  final VoidCallback onTap;
  const _PlanCard(
      {required this.selected,
      required this.name,
      required this.price,
      required this.per,
      required this.note,
      this.badge,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(PremiumSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? PremiumColors.primary.withValues(alpha: 0.1)
              : PremiumColors.card,
          borderRadius: BorderRadius.circular(PremiumRadius.lg),
          border: Border.all(
              color: selected
                  ? PremiumColors.primary
                  : Colors.white.withValues(alpha: 0.08),
              width: selected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(name, style: PremiumTextStyles.titleSmall),
                const Spacer(),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                        color: PremiumColors.lime,
                        borderRadius: BorderRadius.circular(999)),
                    child: Text(badge!,
                        style: PremiumTextStyles.labelSmall.copyWith(
                            color: PremiumColors.limeInk, fontSize: 9.5)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text.rich(TextSpan(
              style: PremiumTextStyles.displaySmall.copyWith(fontSize: 24),
              children: [
                TextSpan(text: price),
                TextSpan(
                    text: per,
                    style: PremiumTextStyles.bodySmall
                        .copyWith(color: PremiumColors.textMuted)),
              ],
            )),
            const SizedBox(height: 3),
            Text(note,
                style: PremiumTextStyles.bodySmall
                    .copyWith(color: PremiumColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
