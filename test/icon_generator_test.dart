// Run with:
//   flutter test test/icon_generator_test.dart --update-goldens
// This renders the official Trackr app icon at 1024×1024 and saves it to:
//   assets/icon.png
// Then run:
//   dart run flutter_launcher_icons
//
// The SVG icon spec (trackr-app-icon-dark.svg):
//   • Dark gradient rounded-rect background (#1b1b1f → #0c0c0d)
//   • Subtle lime border (#C2F03C, 16% opacity)
//   • Lime→magenta gradient mark (outer ring 16% opacity, large open arc, triangle, dot)

import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackr_1_0/utils/premium_design_system.dart';

void main() {
  testWidgets('Generate 1024×1024 app icon from TrackrMark', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1024, 1024));
    tester.view.devicePixelRatio = 1.0;

    final GlobalKey repaintKey = GlobalKey();

    await tester.pumpWidget(
      RepaintBoundary(
        key: repaintKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Scaffold(
            body: SizedBox(
              width: 1024,
              height: 1024,
              child: CustomPaint(
                painter: _AppIconPainter(),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final boundary = repaintKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    const outputPath = 'assets/icon.png';
    await File(outputPath).writeAsBytes(bytes);

    // ignore: avoid_print
    print('\n✓ Icon saved to $outputPath  (${bytes.length ~/ 1024} KB)');
    // ignore: avoid_print
    print('  Next: dart run flutter_launcher_icons\n');
  });
}

/// Replicates the exact SVG geometry of trackr-app-icon-dark.svg on a 1024×1024 canvas.
class _AppIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0; // scale factor: SVG is 100×100

    // 1. Background: rounded-rect dark gradient (#1b1b1f → #0c0c0d)
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(23 * s),
    );
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(0, size.height),
        [const Color(0xFF1B1B1F), const Color(0xFF0C0C0D)],
      );
    canvas.drawRRect(bgRect, bgPaint);

    // 2. Subtle lime border (0.5px inset, 16% opacity)
    final borderRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5 * s, 0.5 * s, 99 * s, 99 * s),
      Radius.circular(22.5 * s),
    );
    canvas.drawRRect(
      borderRect,
      Paint()
        ..color = const Color(0xC2F03C29) // #C2F03C @ 16%
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5 * s,
    );

    // Lime→magenta diagonal gradient (shared by all mark elements)
    final grad = ui.Gradient.linear(
      Offset(0, 0),
      Offset(size.width, size.height),
      [TrackrColors.lime, TrackrColors.accent],
    );

    // 3. Outer circle ring: cx=50 cy=46 r=39, stroke-width=2, opacity=0.16
    canvas.drawCircle(
      Offset(50 * s, 46 * s),
      39 * s,
      Paint()
        ..shader = grad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s
        ..color = Colors.white.withValues(alpha: 0.16),
    );
    // Re-draw with low-opacity gradient overlay (replicate SVG opacity=0.16)
    canvas.drawCircle(
      Offset(50 * s, 46 * s),
      39 * s,
      Paint()
        ..shader = grad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s
        ..color = Colors.white
        ..blendMode = BlendMode.modulate,
    );
    // Simpler approach: draw ring at 16% alpha
    canvas.drawCircle(
      Offset(50 * s, 46 * s),
      39 * s,
      Paint()
        ..color = TrackrColors.lime.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s,
    );

    // 4. Main open arc: M40.76 71.4 A27 27 0 1 1 59.24 71.4
    //    stroke-width=6, round caps, lime→magenta gradient
    final arcPath = Path();
    arcPath.moveTo(40.76 * s, 71.4 * s);
    arcPath.arcToPoint(
      Offset(59.24 * s, 71.4 * s),
      radius: Radius.circular(27 * s),
      largeArc: true,
      clockwise: true,
    );
    canvas.drawPath(
      arcPath,
      Paint()
        ..shader = grad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * s
        ..strokeCap = StrokeCap.round,
    );

    // 5. Triangle pointer: M43.7 53 L50 87 L56.3 53 Z
    final tri = Path();
    tri.moveTo(43.7 * s, 53 * s);
    tri.lineTo(50 * s, 87 * s);
    tri.lineTo(56.3 * s, 53 * s);
    tri.close();
    canvas.drawPath(tri, Paint()..shader = grad..style = PaintingStyle.fill);

    // 6. Center dot: cx=50 cy=46 r=7.6
    canvas.drawCircle(
      Offset(50 * s, 46 * s),
      7.6 * s,
      Paint()..shader = grad..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_AppIconPainter old) => false;
}
