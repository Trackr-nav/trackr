// Trackr button family.
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';
import 'trackr_icon.dart';

enum _Variant { primary, ghost, soft, danger }

class _TrackrButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final _Variant variant;
  final String? icon;
  final bool block;
  final bool large;
  const _TrackrButton(
    this.label, {
    required this.variant,
    this.onTap,
    this.icon,
    this.block = true,
    this.large = true,
  });

  @override
  Widget build(BuildContext context) {
    late Color bg, fg, border;
    switch (variant) {
      case _Variant.primary:
        bg = PremiumColors.primary;
        fg = Colors.white;
        border = Colors.transparent;
        break;
      case _Variant.danger:
        bg = PremiumColors.ember;
        fg = Colors.white;
        border = Colors.transparent;
        break;
      case _Variant.soft:
        bg = Colors.white.withValues(alpha: 0.07);
        fg = PremiumColors.textPrimary;
        border = Colors.transparent;
        break;
      case _Variant.ghost:
        bg = Colors.transparent;
        fg = PremiumColors.textPrimary;
        border = Colors.white.withValues(alpha: 0.14);
        break;
    }

    final child = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          TrackrIcon(icon!, size: 18, color: fg),
          const SizedBox(width: PremiumSpacing.sm),
        ],
        Text(
          label,
          style: PremiumTextStyles.labelLarge.copyWith(
            color: fg,
            fontSize: large ? 15.5 : 14,
          ),
        ),
      ],
    );

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(PremiumRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        onTap: onTap == null
            ? null
            : () {
                PremiumHaptics.light();
                onTap!();
              },
        child: Container(
          height: large ? 54 : 44,
          padding: EdgeInsets.symmetric(horizontal: large ? 22 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PremiumRadius.pill),
            border: Border.all(color: border),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final bool block;
  final bool large;
  const PrimaryButton(this.label,
      {super.key, this.onTap, this.icon, this.block = true, this.large = true});
  @override
  Widget build(BuildContext context) => _TrackrButton(label,
      variant: _Variant.primary, onTap: onTap, icon: icon, block: block, large: large);
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final bool block;
  final bool large;
  const GhostButton(this.label,
      {super.key, this.onTap, this.icon, this.block = true, this.large = true});
  @override
  Widget build(BuildContext context) => _TrackrButton(label,
      variant: _Variant.ghost, onTap: onTap, icon: icon, block: block, large: large);
}

class SoftButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final bool block;
  final bool large;
  const SoftButton(this.label,
      {super.key, this.onTap, this.icon, this.block = true, this.large = true});
  @override
  Widget build(BuildContext context) => _TrackrButton(label,
      variant: _Variant.soft, onTap: onTap, icon: icon, block: block, large: large);
}

class DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final bool block;
  final bool large;
  const DangerButton(this.label,
      {super.key, this.onTap, this.icon, this.block = true, this.large = true});
  @override
  Widget build(BuildContext context) => _TrackrButton(label,
      variant: _Variant.danger, onTap: onTap, icon: icon, block: block, large: large);
}
