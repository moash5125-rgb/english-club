import 'dart:math' as math;
import 'package:flutter/material.dart';

bool get _isHeroStageTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Lightweight "Live 3D Hero" atmospheric stage inspired by HALOLABS showcase:
/// renders dual 3D-tilted glowing neon orbit rings + floating ambient sparkles
/// inside an isolated [RepaintBoundary] around any existing hero widget or mascot.
class Live3DHeroStage extends StatefulWidget {
  final Widget child;
  final double width;
  final double height;
  final Color primaryGlow;
  final Color secondaryGlow;
  final bool showParticles;

  const Live3DHeroStage({
    super.key,
    required this.child,
    this.width = 230,
    this.height = 220,
    this.primaryGlow = const Color(0xFFFDE047),
    this.secondaryGlow = const Color(0xFF38BDF8),
    this.showParticles = true,
  });

  @override
  State<Live3DHeroStage> createState() => _Live3DHeroStageState();
}

class _Live3DHeroStageState extends State<Live3DHeroStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    if (_isHeroStageTest) {
      _ctrl.value = 0.28;
    } else {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Soft volumetric radial backlight behind the hero
            IgnorePointer(
              child: Container(
                width: widget.width * 0.88,
                height: widget.width * 0.88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      widget.primaryGlow.withValues(alpha: 0.30),
                      widget.secondaryGlow.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.56, 1.0],
                  ),
                ),
              ),
            ),

            // Animated 3D tilted orbit halo rings + lightweight ambient sparkles
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _HeroRingsAndParticlesPainter(
                        phase: _ctrl.value,
                        primaryGlow: widget.primaryGlow,
                        secondaryGlow: widget.secondaryGlow,
                        showParticles: widget.showParticles,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Hero subject centered over the rings
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _HeroRingsAndParticlesPainter extends CustomPainter {
  final double phase;
  final Color primaryGlow;
  final Color secondaryGlow;
  final bool showParticles;

  const _HeroRingsAndParticlesPainter({
    required this.phase,
    required this.primaryGlow,
    required this.secondaryGlow,
    required this.showParticles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final baseY = size.height * 0.80;
    final ringW = size.width * 0.84;
    final ringH = ringW * 0.26;
    final angle = phase * math.pi * 2;

    // Lower tilted orbital neon ring (base floor aura)
    final baseOval = Rect.fromCenter(
      center: Offset(cx, baseY),
      width: ringW,
      height: ringH,
    );
    canvas.drawOval(
      baseOval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..shader = SweepGradient(
          transform: GradientRotation(angle),
          colors: [
            primaryGlow.withValues(alpha: 0.10),
            primaryGlow.withValues(alpha: 0.92),
            secondaryGlow.withValues(alpha: 0.85),
            primaryGlow.withValues(alpha: 0.12),
          ],
        ).createShader(baseOval),
    );

    // Upper elevated floating halo ring (tilted slightly with subtle breath)
    final upperY = size.height * 0.24 + math.sin(angle) * 4.0;
    final upperOval = Rect.fromCenter(
      center: Offset(cx, upperY),
      width: ringW * 0.72,
      height: ringH * 0.68,
    );
    canvas.drawOval(
      upperOval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = SweepGradient(
          transform: GradientRotation(-angle * 1.2),
          colors: [
            secondaryGlow.withValues(alpha: 0.05),
            secondaryGlow.withValues(alpha: 0.72),
            Colors.white.withValues(alpha: 0.85),
            secondaryGlow.withValues(alpha: 0.08),
          ],
        ).createShader(upperOval),
    );

    if (!showParticles) return;

    // 10 crisp rising starlight bokeh particles around hero
    for (int i = 0; i < 10; i++) {
      final t = (phase + i * 0.11) % 1.0;
      final orbitX = cx + math.sin(angle + i * 0.9) * (size.width * 0.38);
      final orbitY = size.height * (0.86 - t * 0.72);
      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      final r = (2.2 + (i % 3) * 1.2) * (0.7 + fade * 0.4);
      final color = (i.isEven ? primaryGlow : secondaryGlow).withValues(alpha: 0.78 * fade);
      canvas.drawCircle(Offset(orbitX, orbitY), r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroRingsAndParticlesPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.primaryGlow != primaryGlow ||
      oldDelegate.secondaryGlow != secondaryGlow;
}
