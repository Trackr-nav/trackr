// Shared screen chrome — map backdrop, status pill, header, icon buttons.
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';
import 'trackr_icon.dart';

/// Abstract on-brand map backdrop — a grid + a few stylised roads.
class MapBackdrop extends StatelessWidget {
  final Widget? child;
  const MapBackdrop({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: PremiumColors.background),
          CustomPaint(painter: _MapPainter(), size: Size.infinite),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    const gap = 46.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final w = size.width, h = size.height;
    final p1 = Path()
      ..moveTo(-20, h * 0.26)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.42, h * 0.52)
      ..lineTo(w + 20, h * 0.52);
    final p2 = Path()
      ..moveTo(w * 0.18, -20)
      ..lineTo(w * 0.18, h * 0.43)
      ..lineTo(w * 0.78, h * 0.43)
      ..lineTo(w * 0.78, h + 20);
    canvas.drawPath(p1, road);
    canvas.drawPath(p2, road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Status pill: dot + label tinted by vehicle status colour.
class StatusPill extends StatelessWidget {
  final Color color;
  final String label;
  final IconData? leading;
  const StatusPill({super.key, required this.color, required this.label, this.leading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: PremiumTextStyles.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Large screen header — optional back, big display title, eyebrow/subtitle, actions.
class TrackrHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool compact;
  const TrackrHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(PremiumSpacing.xl, compact ? 8 : 4, PremiumSpacing.xl, PremiumSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null || actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  if (onBack != null)
                    GlassIconButton('arrowL', onTap: onBack!)
                  else
                    const SizedBox(),
                  const Spacer(),
                  ...actions,
                ],
              ),
            ),
          if (eyebrow != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                eyebrow!.toUpperCase(),
                style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted, letterSpacing: 2.4),
              ),
            ),
          Text(title, style: PremiumTextStyles.displaySmall),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(subtitle!, style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

/// 40px round icon button used in headers.
class TrackrIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback? onTap;
  const TrackrIconButton(this.icon, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PremiumColors.card,
      shape: const CircleBorder(side: BorderSide(color: Color(0x14FFFFFF))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(child: TrackrIcon(icon, size: 20, color: PremiumColors.textPrimary)),
        ),
      ),
    );
  }
}

/// Translucent glass icon button for map / hero surfaces.
class GlassIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback? onTap;
  const GlassIconButton(this.icon, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(side: BorderSide(color: Color(0x1FFFFFFF))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(child: TrackrIcon(icon, size: 20, color: PremiumColors.textPrimary)),
        ),
      ),
    );
  }
}
