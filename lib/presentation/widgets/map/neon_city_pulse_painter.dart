import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../data/models/level_model.dart';

class NeonCityPulsePainter extends CustomPainter {
  final double animationValue;
  final List<LevelModel> levels;

  NeonCityPulsePainter({
    required this.animationValue,
    required this.levels,
  });

  // Ambient city light nodes on youth_map.png
  static const List<Offset> cityLightPoints = [
    Offset(0.20, 0.85),
    Offset(0.60, 0.83),
    Offset(0.28, 0.73),
    Offset(0.72, 0.70),
    Offset(0.25, 0.58),
    Offset(0.75, 0.55),
    Offset(0.22, 0.45),
    Offset(0.70, 0.43),
    Offset(0.25, 0.30),
    Offset(0.72, 0.28),
    Offset(0.40, 0.15),
    Offset(0.58, 0.13),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // 1. Render Energy Pulses Along Connected Level Lines
    if (levels.length > 1) {
      for (int i = 0; i < levels.length - 1; i++) {
        final p1 = Offset(levels[i].mapX * width, levels[i].mapY * height);
        final p2 = Offset(levels[i + 1].mapX * width, levels[i + 1].mapY * height);

        final isEven = i % 2 == 0;
        final pulseColor = isEven ? const Color(0xFF00E5FF) : const Color(0xFFFF8A00);

        // Faint laser pathway
        final linePaint = Paint()
          ..color = pulseColor.withOpacity(0.18)
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke;
        canvas.drawLine(p1, p2, linePaint);

        // Moving Energy Orb with trailing sparks
        final pulseOffset = (animationValue + (i * 0.18)) % 1.0;
        final currentPos = Offset.lerp(p1, p2, pulseOffset)!;

        // Glowing pulse halo
        final haloPaint = Paint()
          ..color = pulseColor.withOpacity(0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
        canvas.drawCircle(currentPos, 8.0, haloPaint);

        // Inner glowing ring
        final ringPaint = Paint()
          ..color = pulseColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(currentPos, 4.0, ringPaint);

        // Core bright nucleus
        final corePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(currentPos, 2.5, corePaint);
      }
    }

    // 2. Render Ambient Twinkling City Lights
    for (int j = 0; j < cityLightPoints.length; j++) {
      final cp = cityLightPoints[j];
      final px = cp.dx * width;
      final py = cp.dy * height;
      final phase = j * 0.31;

      final twinkle = (sin((animationValue + phase) * 2 * pi) + 1.0) / 2.0;
      final lightColor = (j % 2 == 0) ? const Color(0xFF00E5FF) : const Color(0xFFFF8A00);

      final lightGlow = Paint()
        ..color = lightColor.withOpacity((0.15 + 0.4 * twinkle).clamp(0.0, 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
      canvas.drawCircle(Offset(px, py), 4.0 + (twinkle * 2.5), lightGlow);

      final lightCore = Paint()
        ..color = Colors.white.withOpacity((0.45 + 0.55 * twinkle).clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(px, py), 1.2 + (twinkle * 1.2), lightCore);
    }
  }

  @override
  bool shouldRepaint(covariant NeonCityPulsePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.levels.length != levels.length;
  }
}
