import 'dart:math';
import 'package:flutter/material.dart';

/// A lively, playful animated canvas featuring fluttering butterflies,
/// floating sparkles, bubbles, and gentle clouds for kids screens.
class LivingKidsBackground extends StatefulWidget {
  final Widget child;
  final bool showButterflies;
  final bool showClouds;
  final bool showSparkles;

  const LivingKidsBackground({
    super.key,
    required this.child,
    this.showButterflies = true,
    this.showClouds = true,
    this.showSparkles = true,
  });

  @override
  State<LivingKidsBackground> createState() => _LivingKidsBackgroundState();
}

class _LivingKidsBackgroundState extends State<LivingKidsBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Butterflies data
  final List<_ButterflyParticle> _butterflies = [
    _ButterflyParticle(baseX: 0.15, baseY: 0.25, speed: 0.8, color: const Color(0xFFFF6584), size: 16),
    _ButterflyParticle(baseX: 0.80, baseY: 0.40, speed: 1.1, color: const Color(0xFFFFBA20), size: 14),
    _ButterflyParticle(baseX: 0.45, baseY: 0.65, speed: 0.9, color: const Color(0xFF38BDF8), size: 18),
    _ButterflyParticle(baseX: 0.25, baseY: 0.80, speed: 0.7, color: const Color(0xFFA855F7), size: 15),
  ];

  // Drifting clouds
  final List<_CloudParticle> _clouds = [
    _CloudParticle(baseX: 0.05, y: 0.08, width: 90, height: 35, speed: 0.4),
    _CloudParticle(baseX: 0.60, y: 0.14, width: 110, height: 42, speed: 0.5),
    _CloudParticle(baseX: 0.35, y: 0.22, width: 80, height: 30, speed: 0.3),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Soft Pastel Sky Gradient Base
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8F4FE),
                  Color(0xFFF4F9FE),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
          ),
        ),

        // 2. Animated Butterfly & Cloud Canvas
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _LivingCanvasPainter(
                  progress: _controller.value,
                  butterflies: widget.showButterflies ? _butterflies : const [],
                  clouds: widget.showClouds ? _clouds : const [],
                  showSparkles: widget.showSparkles,
                ),
              );
            },
          ),
        ),

        // 3. Foreground Child Content
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

class _ButterflyParticle {
  final double baseX;
  final double baseY;
  final double speed;
  final Color color;
  final double size;

  _ButterflyParticle({
    required this.baseX,
    required this.baseY,
    required this.speed,
    required this.color,
    required this.size,
  });
}

class _CloudParticle {
  final double baseX;
  final double y;
  final double width;
  final double height;
  final double speed;

  _CloudParticle({
    required this.baseX,
    required this.y,
    required this.width,
    required this.height,
    required this.speed,
  });
}

class _LivingCanvasPainter extends CustomPainter {
  final double progress;
  final List<_ButterflyParticle> butterflies;
  final List<_CloudParticle> clouds;
  final bool showSparkles;

  _LivingCanvasPainter({
    required this.progress,
    required this.butterflies,
    required this.clouds,
    required this.showSparkles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw drifting clouds
    final cloudPaint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.fill;

    for (final c in clouds) {
      final curX = ((c.baseX + (progress * c.speed)) % 1.25 - 0.15) * size.width;
      final curY = c.y * size.height;
      _drawFluffyCloud(canvas, curX, curY, c.width, c.height, cloudPaint);
    }

    // 2. Draw floating sparkles / bubbles
    if (showSparkles) {
      final sparklePaint = Paint()..style = PaintingStyle.fill;
      for (int i = 0; i < 7; i++) {
        final seed = i * 0.142;
        final spProgress = (progress + seed) % 1.0;
        final sx = (0.1 + (i * 0.13) + sin(spProgress * 2 * pi) * 0.04) * size.width;
        final sy = (1.0 - spProgress) * size.height;
        final sRadius = 3.5 + sin(spProgress * pi) * 2.5;
        final sAlpha = (sin(spProgress * pi) * 0.35).clamp(0.0, 0.4);

        sparklePaint.color = const Color(0xFFFFD54F).withOpacity(sAlpha);
        canvas.drawCircle(Offset(sx, sy), sRadius, sparklePaint);

        // tiny highlight
        sparklePaint.color = Colors.white.withOpacity(sAlpha * 0.8);
        canvas.drawCircle(Offset(sx - sRadius * 0.3, sy - sRadius * 0.3), sRadius * 0.35, sparklePaint);
      }
    }

    // 3. Draw Fluttering Animated Butterflies
    for (int i = 0; i < butterflies.length; i++) {
      final b = butterflies[i];
      final time = progress * 2 * pi * b.speed;
      final bx = (b.baseX + sin(time) * 0.08) * size.width;
      final by = (b.baseY + cos(time * 0.7) * 0.05) * size.height;
      final wingAngle = sin(progress * 18 * pi * b.speed); // rapid flapping

      _drawButterfly(canvas, Offset(bx, by), b.size, b.color, wingAngle);
    }
  }

  void _drawFluffyCloud(Canvas canvas, double x, double y, double w, double h, Paint paint) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x + w / 2, y + h / 2), width: w, height: h * 0.65),
      Radius.circular(h / 2),
    );
    canvas.drawRRect(rrect, paint);
    canvas.drawCircle(Offset(x + w * 0.35, y + h * 0.35), h * 0.45, paint);
    canvas.drawCircle(Offset(x + w * 0.65, y + h * 0.4), h * 0.38, paint);
  }

  void _drawButterfly(Canvas canvas, Offset center, double size, Color color, double wingSpread) {
    final wingWidth = size * (0.45 + (wingSpread.abs() * 0.55));
    final wingHeight = size * 0.8;

    final wingPaint = Paint()
      ..color = color.withOpacity(0.78)
      ..style = PaintingStyle.fill;

    final bodyPaint = Paint()
      ..color = const Color(0xFF1E293B).withOpacity(0.65)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Left wings
    canvas.save();
    canvas.scale(wingSpread, 1.0);
    final leftTopWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(-wingWidth * 1.3, -wingHeight * 1.1, -wingWidth * 1.5, -wingHeight * 0.2, 0, 0);
    final leftBottomWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(-wingWidth * 1.1, wingHeight * 0.2, -wingWidth * 1.0, wingHeight * 0.9, 0, 0);
    canvas.drawPath(leftTopWing, wingPaint);
    canvas.drawPath(leftBottomWing, wingPaint);
    canvas.restore();

    // Right wings
    canvas.save();
    canvas.scale(-wingSpread, 1.0);
    final rightTopWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(-wingWidth * 1.3, -wingHeight * 1.1, -wingWidth * 1.5, -wingHeight * 0.2, 0, 0);
    final rightBottomWing = Path()
      ..moveTo(0, 0)
      ..cubicTo(-wingWidth * 1.1, wingHeight * 0.2, -wingWidth * 1.0, wingHeight * 0.9, 0, 0);
    canvas.drawPath(rightTopWing, wingPaint);
    canvas.drawPath(rightBottomWing, wingPaint);
    canvas.restore();

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: size * 0.18, height: size * 0.9),
        Radius.circular(size * 0.09),
      ),
      bodyPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LivingCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
