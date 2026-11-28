import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class ShaderWaterfallPainter extends CustomPainter {
  final double animationValue;
  final ui.FragmentProgram? fragmentProgram;

  ShaderWaterfallPainter({
    required this.animationValue,
    this.fragmentProgram,
  });

  // Calibrated normalized bounding boxes for waterfalls visible on kids_map.png
  // [center_x, center_y, width_fraction, height_fraction]
  static const List<Rect> waterfallBounds = [
    Rect.fromLTWH(0.20, 0.915, 0.08, 0.055),  // Lower left sea chute
    Rect.fromLTWH(0.69, 0.915, 0.08, 0.055),  // Lower right sea chute
    Rect.fromLTWH(0.18, 0.725, 0.08, 0.050),  // Cliffside left drop
    Rect.fromLTWH(0.20, 0.585, 0.08, 0.052),  // Mid-island tier left
    Rect.fromLTWH(0.72, 0.585, 0.08, 0.052),  // Mid-island tier right
    Rect.fromLTWH(0.20, 0.375, 0.08, 0.055),  // Upper mountain stream left
    Rect.fromLTWH(0.73, 0.375, 0.08, 0.055),  // Upper mountain stream right
    Rect.fromLTWH(0.43, 0.225, 0.09, 0.058),  // Summit waterfall crossing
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

    // 1. Render GPU Fragment Shader Waterfalls
    if (fragmentProgram != null) {
      _paintShaderWaterfalls(canvas, width, height);
    } else {
      _paintProceduralFallbackWaterfalls(canvas, width, height);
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

  static final Expando<List<ui.FragmentShader>> _shaderPoolCache =
      Expando<List<ui.FragmentShader>>('waterfall_shader_pool');

  void _paintShaderWaterfalls(Canvas canvas, double width, double height) {
    final timeVal = animationValue * 2.0 * pi;
    final program = fragmentProgram!;
    final pool = _shaderPoolCache[program] ??= List<ui.FragmentShader>.generate(
      waterfallBounds.length,
      (_) => program.fragmentShader(),
    );

    for (int i = 0; i < waterfallBounds.length; i++) {
      final normRect = waterfallBounds[i];
      final rect = Rect.fromLTWH(
        normRect.left * width,
        normRect.top * height,
        normRect.width * width,
        normRect.height * height,
      );

      final shader = pool[i];
      // uSize: width, height
      shader.setFloat(0, rect.width);
      shader.setFloat(1, rect.height);
      // uTime with staggered phase per waterfall
      shader.setFloat(2, timeVal + (i * 1.35));

      final paint = Paint()
        ..shader = shader
        ..blendMode = BlendMode.screen;

      canvas.save();
      canvas.translate(rect.left, rect.top);
      canvas.drawRect(Rect.fromLTWH(0, 0, rect.width, rect.height), paint);
      canvas.restore();
    }
  }

  void _paintProceduralFallbackWaterfalls(Canvas canvas, double width, double height) {
    for (int i = 0; i < waterfallBounds.length; i++) {
      final normRect = waterfallBounds[i];
      final rect = Rect.fromLTWH(
        normRect.left * width,
        normRect.top * height,
        normRect.width * width,
        normRect.height * height,
      );

      final phase = i * 0.23;
      final shiftY = (animationValue + phase) % 1.0;

      final ribbonPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment(0, -1.0 + (shiftY * 0.4)),
          end: Alignment(0, 1.0 + (shiftY * 0.4)),
          colors: const [
            Color(0x3343FFBB),
            Color(0x66FFFFFF),
            Color(0x4443FFBB),
            Color(0x77FFFFFF),
            Color(0x3343FFBB),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.fill;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6.0)),
        ribbonPaint,
      );
    }
  }

  void _drawTwinklingStar(Canvas canvas, double sx, double sy, double phase) {
    final twinkle = (sin((animationValue + phase) * 2 * pi) + 1.0) / 2.0;
    final starSize = 1.4 + (twinkle * 2.2);
    final glowRadius = 4.0 + (twinkle * 4.5);

    final glowPaint = Paint()
      ..color = const Color(0xFFFFDCA1).withOpacity((0.2 + 0.45 * twinkle).clamp(0.0, 1.0))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    canvas.drawCircle(Offset(sx, sy), glowRadius, glowPaint);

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

    final glowPaint = Paint()
      ..color = const Color(0xFFFFBA20).withOpacity((0.25 + 0.4 * pulse).clamp(0.0, 1.0))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(Offset(fx, fy), glowRadius, glowPaint);

    final corePaint = Paint()
      ..color = const Color(0xFFFFF7C2).withOpacity((0.6 + 0.4 * pulse).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(fx, fy), 1.8, corePaint);
  }

  @override
  bool shouldRepaint(covariant ShaderWaterfallPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.fragmentProgram != fragmentProgram;
  }
}
