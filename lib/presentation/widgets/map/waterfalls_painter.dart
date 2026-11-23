import 'dart:math';
import 'package:flutter/material.dart';

class WaterfallsPainter extends CustomPainter {
  final double animationValue;

  WaterfallsPainter({required this.animationValue});

  // Calibrated waterfall coordinates on kids_map.png
  static const List<Offset> waterfallPoints = [
    Offset(0.24, 0.94),
    Offset(0.73, 0.94),
    Offset(0.22, 0.75),
    Offset(0.24, 0.61),
    Offset(0.76, 0.61),
    Offset(0.24, 0.40),
    Offset(0.77, 0.40),
    Offset(0.47, 0.25),
  ];

  // Top sky twinkling stars (y < 0.12)
  static const List<Offset> skyStars = [
    Offset(0.12, 0.03),
    Offset(0.28, 0.07),
    Offset(0.45, 0.02),
    Offset(0.62, 0.06),
    Offset(0.85, 0.04),
    Offset(0.20, 0.10),
    Offset(0.74, 0.09),
    Offset(0.52, 0.08),
    Offset(0.36, 0.04),
    Offset(0.88, 0.08),
  ];

  // Drifting golden firefly motes along the island paths
  static const List<Offset> fireflyAnchorPoints = [
    Offset(0.46, 0.88),
    Offset(0.58, 0.83),
    Offset(0.42, 0.78),
    Offset(0.65, 0.70),
    Offset(0.68, 0.61),
    Offset(0.45, 0.55),
    Offset(0.60, 0.48),
    Offset(0.38, 0.46),
    Offset(0.52, 0.35),
    Offset(0.55, 0.28),
    Offset(0.45, 0.18),
    Offset(0.52, 0.12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // 1. Render Multi-Layer Animated Waterfalls
    for (int i = 0; i < waterfallPoints.length; i++) {
      final point = waterfallPoints[i];
      final cx = point.dx * width;
      final cy = point.dy * height;
      final phase = (i * 0.23);

      _drawCascadingWaterfall(canvas, cx, cy, phase);
    }

    // 2. Render Sky Twinkling Stars
    for (int i = 0; i < skyStars.length; i++) {
      final star = skyStars[i];
      final sx = star.dx * width;
      final sy = star.dy * height;
      final starPhase = (i * 0.37);

      _drawTwinklingStar(canvas, sx, sy, starPhase);
    }

    // 3. Render Drifting Magical Fireflies
    for (int k = 0; k < fireflyAnchorPoints.length; k++) {
      final anchor = fireflyAnchorPoints[k];
      _drawDriftingFirefly(canvas, anchor.dx * width, anchor.dy * height, k);
    }
  }

  void _drawCascadingWaterfall(Canvas canvas, double cx, double cy, double phase) {
    const chuteHeight = 36.0;
    const chuteWidth = 14.0;
    final chuteTop = cy - (chuteHeight / 2);
    final chuteBottom = cy + (chuteHeight / 2);

    // Layer 1: Soft Translucent Scrolling Vertical Cyan-White Ribbon
    final ribbonRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: chuteWidth,
      height: chuteHeight,
    );
    final shiftY = (animationValue + phase) % 1.0;
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(0, -1.0 + (shiftY * 0.4)),
        end: Alignment(0, 1.0 + (shiftY * 0.4)),
        colors: [
          const Color(0x3343FFBB),
          const Color(0x66FFFFFF),
          const Color(0x4443FFBB),
          const Color(0x77FFFFFF),
          const Color(0x3343FFBB),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(ribbonRect)
      ..style = PaintingStyle.fill;

    final chuteRRect = RRect.fromRectAndRadius(ribbonRect, const Radius.circular(5.0));
    canvas.drawRRect(chuteRRect, ribbonPaint);

    // Layer 2: Staggered Sparkling Foam Streaks Falling at Staggered Speeds
    for (int s = 0; s < 4; s++) {
      final speedMultiplier = 1.0 + (s * 0.25);
      final streakCycle = (animationValue * speedMultiplier + phase + (s * 0.25)) % 1.0;
      final streakY = chuteTop + (streakCycle * chuteHeight);
      final streakX = cx - (chuteWidth * 0.35) + (s * (chuteWidth * 0.25));

      final streakAlpha = sin(streakCycle * pi).clamp(0.0, 1.0);
      final streakPaint = Paint()
        ..color = Colors.white.withOpacity(0.45 * streakAlpha)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(streakX, streakY - 4.0),
        Offset(streakX, streakY + 4.0),
        streakPaint,
      );
    }

    // Layer 3: Expanding Concentric Water Ripple Ellipses at Waterfall Base
    for (int r = 0; r < 2; r++) {
      final rippleProgress = (animationValue + phase + r * 0.5) % 1.0;
      final rippleRadiusX = (chuteWidth * 0.6) + (rippleProgress * 14.0);
      final rippleRadiusY = 3.5 + (rippleProgress * 5.5);
      final rippleAlpha = (1.0 - rippleProgress) * 0.5;

      final ripplePaint = Paint()
        ..color = const Color(0xFFC7F9FF).withOpacity(rippleAlpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, chuteBottom - 2.0),
          width: rippleRadiusX * 2,
          height: rippleRadiusY * 2,
        ),
        ripplePaint,
      );
    }

    // Layer 4: Softly Rising Glowing White Mist Puffs
    final mistCycle = (animationValue * 0.8 + phase) % 1.0;
    final mistY = (chuteBottom - 2.0) - (mistCycle * 8.0);
    final mistRadius = 5.0 + (mistCycle * 7.0);
    final mistAlpha = (sin(mistCycle * pi) * 0.28).clamp(0.0, 1.0);

    final mistPaint = Paint()
      ..color = Colors.white.withOpacity(mistAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    canvas.drawCircle(Offset(cx, mistY), mistRadius, mistPaint);
  }

  void _drawTwinklingStar(Canvas canvas, double sx, double sy, double phase) {
    final twinkle = (sin((animationValue + phase) * 2 * pi) + 1.0) / 2.0;
    final starSize = 1.4 + (twinkle * 2.2);
    final glowRadius = 4.0 + (twinkle * 4.5);

    // Star Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFDCA1).withOpacity((0.2 + 0.45 * twinkle).clamp(0.0, 1.0))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);

    canvas.drawCircle(Offset(sx, sy), glowRadius, glowPaint);

    // Star Core
    final starPaint = Paint()
      ..color = Colors.white.withOpacity((0.6 + 0.4 * twinkle).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(sx, sy), starSize, starPaint);
  }

  void _drawDriftingFirefly(Canvas canvas, double ax, double ay, int index) {
    final t = (animationValue + (index * 0.17)) * 2 * pi;
    final offsetX = sin(t) * 9.0;
    final offsetY = cos(t * 0.7) * 7.0;

    final fx = ax + offsetX;
    final fy = ay + offsetY;

    final pulse = (sin(t * 1.5) + 1.0) / 2.0;
    final glowRadius = 5.0 + (pulse * 5.0);

    // Golden firefly outer halo
    final glowPaint = Paint()
      ..color = const Color(0xFFFFBA20).withOpacity((0.25 + 0.4 * pulse).clamp(0.0, 1.0))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(Offset(fx, fy), glowRadius, glowPaint);

    // Firefly bright nucleus
    final corePaint = Paint()
      ..color = const Color(0xFFFFF7C2).withOpacity((0.6 + 0.4 * pulse).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(fx, fy), 1.8, corePaint);
  }

  @override
  bool shouldRepaint(covariant WaterfallsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
