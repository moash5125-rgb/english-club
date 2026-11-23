import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../data/models/level_model.dart';

/// Renders living atmospheric details over Phonics Island Map:
/// - Realistic Cat Paw Prints (🐾) showing walking progression between unlocked levels
/// - Ultra-realistic soft atmospheric cloud layers with feathered depth
/// - Ocean shoreline wave ripples
/// - Fluttering colorful butterflies
class KidsMapLivingPainter extends CustomPainter {
  final double animationValue; // 0.0 -> 1.0 continuous loop
  final List<LevelModel> levels;
  final int currentLevelNumber;
  final bool isAdmin;

  KidsMapLivingPainter({
    required this.animationValue,
    required this.levels,
    this.currentLevelNumber = 1,
    this.isAdmin = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawOceanWaveRipples(canvas, size);
    _drawCatPawMilestones(canvas, size);
    _drawUltraRealisticClouds(canvas, size);
    _drawButterflies(canvas, size);
  }

  /// 1. Gentle concentric ocean wave ripples near the shores
  void _drawOceanWaveRipples(Canvas canvas, Size size) {
    final waveCenters = [
      Offset(size.width * 0.28, size.height * 0.22),
      Offset(size.width * 0.72, size.height * 0.38),
      Offset(size.width * 0.22, size.height * 0.58),
      Offset(size.width * 0.78, size.height * 0.78),
    ];

    for (int i = 0; i < waveCenters.length; i++) {
      final center = waveCenters[i];
      final phase = (animationValue + (i * 0.25)) % 1.0;
      final radius = 24.0 + (phase * 28.0);
      final alpha = (1.0 - phase) * 0.25;

      final p = Paint()
        ..color = const Color(0xFF38BDF8).withOpacity(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, p);
    }
  }

  /// 2. Realistic Cat Paw Prints (🐾) along the trail between unlocked levels
  void _drawCatPawMilestones(Canvas canvas, Size size) {
    if (levels.length < 2) return;

    final sorted = List<LevelModel>.from(levels)
      ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));

    for (int i = 0; i < sorted.length - 1; i++) {
      final fromLevel = sorted[i];
      final toLevel = sorted[i + 1];

      // Progression condition:
      // In Admin mode: show all paths (1->2->3->4->5)
      // In Student mode: only show paws if user has reached/unlocked toLevel (currentLevelNumber >= toLevel.levelNumber)
      final bool isSegmentUnlocked = isAdmin || (currentLevelNumber >= toLevel.levelNumber);
      if (!isSegmentUnlocked) continue;

      final bool isLatestSegment = !isAdmin && (currentLevelNumber == toLevel.levelNumber);

      final p1 = Offset(fromLevel.mapX * size.width, fromLevel.mapY * size.height);
      final p2 = Offset(toLevel.mapX * size.width, toLevel.mapY * size.height);

      // Curved Bezier Control Point
      final midX = (p1.dx + p2.dx) / 2 + (sin(i * 1.5) * 18.0);
      final midY = (p1.dy + p2.dy) / 2;
      final controlPoint = Offset(midX, midY);

      // Draw 8-10 distinct cat paw prints along the curve
      const numSteps = 9;
      for (int step = 1; step <= numSteps; step++) {
        final t = step / (numSteps + 1);

        // If this is the latest leading segment, reveal paws in a walking sequence
        if (isLatestSegment) {
          final revealThreshold = (animationValue * 1.4);
          if (t > revealThreshold && animationValue < 0.85) {
            continue;
          }
        }

        // Quadratic Bezier point: B(t) = (1-t)^2 P1 + 2(1-t)t Pctrl + t^2 P2
        final oneMinusT = 1.0 - t;
        final bx = (oneMinusT * oneMinusT * p1.dx) +
            (2 * oneMinusT * t * controlPoint.dx) +
            (t * t * p2.dx);
        final by = (oneMinusT * oneMinusT * p1.dy) +
            (2 * oneMinusT * t * controlPoint.dy) +
            (t * t * p2.dy);

        // Curve tangent: B'(t) = 2(1-t)(Pctrl - P1) + 2t(P2 - Pctrl)
        final tdx = 2 * oneMinusT * (controlPoint.dx - p1.dx) +
            2 * t * (p2.dx - controlPoint.dx);
        final tdy = 2 * oneMinusT * (controlPoint.dy - p1.dy) +
            2 * t * (p2.dy - controlPoint.dy);
        final tangentAngle = atan2(tdy, tdx);

        // Normal perpendicular vector for alternating left/right walking gait
        final normalAngle = tangentAngle + (pi / 2);
        final isLeftPaw = (step % 2 == 0);
        final gaitOffset = isLeftPaw ? -6.0 : 6.0;

        final pawCenter = Offset(
          bx + cos(normalAngle) * gaitOffset,
          by + sin(normalAngle) * gaitOffset,
        );

        _drawSingleCatPaw(
          canvas: canvas,
          center: pawCenter,
          rotationAngle: tangentAngle,
          sizeScale: 0.95,
          alpha: isLatestSegment ? 0.92 : 0.82,
        );
      }
    }
  }

  /// Draws a single realistic cat paw print (main palm pad + 4 toe beans)
  void _drawSingleCatPaw({
    required Canvas canvas,
    required Offset center,
    required double rotationAngle,
    required double sizeScale,
    required double alpha,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationAngle + (pi / 2)); // Rotate towards walking direction

    final pawColor = const Color(0xFFFDE68A).withOpacity(alpha); // Warm golden sand
    final shadowColor = Colors.black.withOpacity(alpha * 0.22);
    final highlightColor = Colors.white.withOpacity(alpha * 0.85);

    final pawPaint = Paint()..color = pawColor;
    final shadowPaint = Paint()..color = shadowColor;
    final highlightPaint = Paint()..color = highlightColor;

    // 1. Soft Drop Shadow (embossed into island ground)
    _drawPawShape(canvas, Offset(0.5, 1.2), sizeScale, shadowPaint);

    // 2. Main Paw Print
    _drawPawShape(canvas, Offset.zero, sizeScale, pawPaint);

    // 3. Delicate Inner Highlight Glint
    canvas.drawCircle(Offset(-0.5 * sizeScale, -0.5 * sizeScale), 1.2 * sizeScale, highlightPaint);

    canvas.restore();
  }

  void _drawPawShape(Canvas canvas, Offset offset, double s, Paint paint) {
    // A. Main Metacarpal Palm Pad (curved kidney/heart shaped pad)
    final mainPadRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(offset.dx, offset.dy + (2.5 * s)),
        width: 7.5 * s,
        height: 6.0 * s,
      ),
      Radius.circular(3.0 * s),
    );
    canvas.drawRRect(mainPadRect, paint);

    // B. Four Little Toe Beans in an organic arc above the palm
    final toeOffsets = [
      Offset(offset.dx - (4.2 * s), offset.dy - (1.8 * s)), // Outer Left
      Offset(offset.dx - (1.5 * s), offset.dy - (4.0 * s)), // Inner Left
      Offset(offset.dx + (1.5 * s), offset.dy - (4.0 * s)), // Inner Right
      Offset(offset.dx + (4.2 * s), offset.dy - (1.8 * s)), // Outer Right
    ];

    final toeRadii = [1.6 * s, 1.9 * s, 1.9 * s, 1.6 * s];

    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(toeOffsets[i], toeRadii[i], paint);
    }
  }

  /// 3. Ultra-Realistic Soft Atmospheric Clouds (Layered, hazy, slow cinematic drift)
  void _drawUltraRealisticClouds(Canvas canvas, Size size) {
    // 3 subtle natural cloud bands gliding at peaceful, slow speeds
    final cloudBands = [
      {'speed': 0.08, 'y': size.height * 0.10, 'w': 280.0, 'h': 54.0, 'alpha': 0.28, 'blur': 22.0},
      {'speed': 0.12, 'y': size.height * 0.35, 'w': 340.0, 'h': 64.0, 'alpha': 0.22, 'blur': 26.0},
      {'speed': 0.06, 'y': size.height * 0.68, 'w': 300.0, 'h': 58.0, 'alpha': 0.25, 'blur': 24.0},
      {'speed': 0.10, 'y': size.height * 0.88, 'w': 260.0, 'h': 50.0, 'alpha': 0.20, 'blur': 20.0},
    ];

    for (int i = 0; i < cloudBands.length; i++) {
      final band = cloudBands[i];
      final speed = band['speed'] as double;
      final y = band['y'] as double;
      final w = band['w'] as double;
      final h = band['h'] as double;
      final alpha = band['alpha'] as double;
      final blur = band['blur'] as double;

      // Slow continuous horizontal drift across edge-to-edge
      final driftProgress = ((animationValue * speed) + (i * 0.33)) % 1.0;
      final cx = (driftProgress * (size.width + w)) - (w / 2);
      final cy = y + (sin((animationValue + i) * pi) * 4.0);

      final cloudPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity(alpha),
            Colors.white.withOpacity(alpha * 0.6),
            Colors.white.withOpacity(0.0),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
        cloudPaint,
      );

      // Flanking soft wisps
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - (w * 0.28), cy + 4), width: w * 0.65, height: h * 0.8),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + (w * 0.28), cy - 3), width: w * 0.60, height: h * 0.75),
        cloudPaint,
      );
    }
  }

  /// 4. Fluttering colorful butterflies near island spots
  void _drawButterflies(Canvas canvas, Size size) {
    final spots = [
      Offset(size.width * 0.42, size.height * 0.28),
      Offset(size.width * 0.65, size.height * 0.65),
      Offset(size.width * 0.35, size.height * 0.82),
    ];

    final colors = [
      const Color(0xFFF59E0B),
      const Color(0xFF38BDF8),
      const Color(0xFFA855F7),
    ];

    for (int i = 0; i < spots.length; i++) {
      final base = spots[i];
      final col = colors[i % colors.length];

      // Figure-8 butterfly motion
      final t = (animationValue * 2 * pi) + (i * 2.0);
      final fx = base.dx + cos(t) * 16.0;
      final fy = base.dy + sin(t * 2) * 10.0;
      final wingFlap = (sin(animationValue * 16 * pi)).abs();

      final wingW = 6.0 * wingFlap;
      final wingH = 8.0;

      final p = Paint()..color = col;
      // Left Wing
      canvas.drawOval(
        Rect.fromCenter(center: Offset(fx - (wingW / 2), fy), width: wingW, height: wingH),
        p,
      );
      // Right Wing
      canvas.drawOval(
        Rect.fromCenter(center: Offset(fx + (wingW / 2), fy), width: wingW, height: wingH),
        p,
      );
      // Center Body
      canvas.drawCircle(Offset(fx, fy), 1.6, Paint()..color = const Color(0xFF1E293B));
    }
  }

  @override
  bool shouldRepaint(covariant KidsMapLivingPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.currentLevelNumber != currentLevelNumber ||
        oldDelegate.isAdmin != isAdmin;
  }
}
