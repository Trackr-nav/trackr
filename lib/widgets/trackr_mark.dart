// The scan-ring mark + wordmark. The whole brand in one widget.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';

/// The gradient scan-ring mark. Can `glow` for the splash / live contexts.
class TrackrMark extends StatelessWidget {
  final double size;
  final bool glow;
  const TrackrMark({super.key, this.size = 48, this.glow = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: glow
          ? BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: PremiumColors.lime.withValues(alpha: 0.35),
                  blurRadius: size * 0.5,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: CustomPaint(size: Size.square(size), painter: _MarkPainter()),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final shader = PremiumColors.markGradient
        .createShader(Rect.fromLTWH(0, 0, s, s));
    final center = Offset(s * 0.50, s * 0.46);

    // faint full ring
    canvas.drawCircle(
      center,
      s * 0.39,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..shader = shader
        ..color = Colors.white.withValues(alpha: 0.18),
    );

    // open scan ring (gap at the bottom)
    final ringRect = Rect.fromCircle(center: center, radius: s * 0.27);
    const start = 110 * math.pi / 180;
    const sweep = 320 * math.pi / 180;
    canvas.drawArc(
      ringRect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );

    // downward pointer
    final pointer = Path()
      ..moveTo(s * 0.437, s * 0.53)
      ..lineTo(s * 0.50, s * 0.87)
      ..lineTo(s * 0.563, s * 0.53)
      ..close();
    canvas.drawPath(pointer, Paint()..shader = shader);

    // core dot
    canvas.drawCircle(center, s * 0.076, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The wordmark: T·RACK·R — wide tracking on "RACK", magenta final "R".
class TrackrWordmark extends StatelessWidget {
  final double size;
  const TrackrWordmark({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    final base = PremiumTextStyles.titleLarge.copyWith(fontSize: size);
    return RichText(
      text: TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'T'),
          TextSpan(text: 'RACK', style: TextStyle(letterSpacing: size * 0.42)),
          TextSpan(text: 'R', style: const TextStyle(color: PremiumColors.primary)),
        ],
      ),
    );
  }
}

/// Concentric scan ripples behind the mark.
class RippleRings extends StatelessWidget {
  final Animation<double> controller;
  final Color color;
  const RippleRings({super.key, required this.controller, this.color = PremiumColors.lime});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: List.generate(3, (i) {
            final phase = (controller.value + i / 3) % 1.0;
            final scale = 0.55 + phase * 0.45;
            final opacity = (1 - phase) * 0.4;
            return Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
