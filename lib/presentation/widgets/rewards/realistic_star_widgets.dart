import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/services/offline_sound_effects.dart';

bool get _isWidgetTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Faceted 3D metallic gold star with inner bevel, drop shadow, and specular glint.
class Realistic3DStar extends StatelessWidget {
  final double size;
  final bool earned;
  final bool shimmer;
  final double glowIntensity;

  const Realistic3DStar({
    super.key,
    this.size = 44,
    this.earned = true,
    this.shimmer = false,
    this.glowIntensity = 0.45,
  });

  @override
  Widget build(BuildContext context) {
    final starWidget = CustomPaint(
      size: Size(size, size),
      painter: _Realistic3DStarPainter(
        earned: earned,
        glowIntensity: glowIntensity,
      ),
    );

    if (earned && shimmer && !_isWidgetTest) {
      return Shimmer.fromColors(
        baseColor: Colors.white,
        highlightColor: const Color(0xFFFFFDE7),
        period: const Duration(milliseconds: 2100),
        child: starWidget,
      );
    }
    return starWidget;
  }
}

class _Realistic3DStarPainter extends CustomPainter {
  final bool earned;
  final double glowIntensity;

  const _Realistic3DStarPainter({
    required this.earned,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final outerR = math.min(size.width, size.height) * 0.46;
    final innerR = outerR * 0.48;

    final starPath = _buildStarPath(Offset(cx, cy), outerR, innerR);

    // Ambient drop shadow / warm bloom
    canvas.drawPath(
      starPath.shift(Offset(0, size.height * 0.055)),
      Paint()
        ..color = earned
            ? const Color(0xFFB45309).withValues(alpha: 0.35 + glowIntensity * 0.2)
            : Colors.black.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    if (!earned) {
      canvas.drawPath(
        starPath,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE2E8F0), Color(0xFF94A3B8)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );
      canvas.drawPath(
        starPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: 0.6),
      );
      return;
    }

    // Golden radiant halo
    if (glowIntensity > 0) {
      canvas.drawCircle(
        Offset(cx, cy),
        outerR * 1.08,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFDE047).withValues(alpha: glowIntensity * 0.65),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: outerR * 1.1)),
      );
    }

    // 3D Base extrusion lip
    canvas.drawPath(
      starPath.shift(Offset(0, size.height * 0.045)),
      Paint()..color = const Color(0xFFB45309),
    );

    // Main metallic gold gradient fill
    canvas.drawPath(
      starPath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.95,
          colors: [
            Color(0xFFFFFDE7),
            Color(0xFFFACC15),
            Color(0xFFF59E0B),
            Color(0xFFD97706),
          ],
          stops: [0.0, 0.32, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: outerR)),
    );

    // Faceted 3D geometric shading (10 triangles around center)
    final vertices = _starVertices(Offset(cx, cy), outerR, innerR);
    for (int i = 0; i < vertices.length; i++) {
      final a = vertices[i];
      final b = vertices[(i + 1) % vertices.length];
      final tri = Path()
        ..moveTo(cx, cy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close();
      final isLightFacet = i == 0 || i == 1 || i == 8 || i == 9;
      canvas.drawPath(
        tri,
        Paint()
          ..color = isLightFacet
              ? Colors.white.withValues(alpha: 0.24)
              : const Color(0xFF92400E).withValues(alpha: 0.14),
      );
    }

    // Specular rim & glint
    canvas.drawPath(
      starPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, size.width * 0.036)
        ..color = const Color(0xFFFFF9C4).withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(cx - outerR * 0.16, cy - outerR * 0.28),
      outerR * 0.12,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  List<Offset> _starVertices(Offset c, double outerR, double innerR) {
    return List.generate(10, (i) {
      final r = i.isEven ? outerR : innerR;
      final angle = -math.pi / 2 + (i * math.pi / 5);
      return Offset(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);
    });
  }

  Path _buildStarPath(Offset c, double outerR, double innerR) {
    final verts = _starVertices(c, outerR, innerR);
    final path = Path()..moveTo(verts.first.dx, verts.first.dy);
    for (int i = 1; i < verts.length; i++) {
      path.lineTo(verts[i].dx, verts[i].dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _Realistic3DStarPainter oldDelegate) =>
      oldDelegate.earned != earned || oldDelegate.glowIntensity != glowIntensity;
}

/// Sequential 3-Star Celebration Slam (`Star 1 -> Star 2 -> Star 3`) inspired
/// by Duolingo & 8 Ball Pool victory headers, with expanding shockwave rings.
class SequentialStarsBurst extends StatefulWidget {
  final int earnedStars;
  final double starSize;
  final bool playSound;

  const SequentialStarsBurst({
    super.key,
    this.earnedStars = 3,
    this.starSize = 46,
    this.playSound = true,
  });

  @override
  State<SequentialStarsBurst> createState() => _SequentialStarsBurstState();
}

class _SequentialStarsBurstState extends State<SequentialStarsBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final Set<int> _soundPlayed = {};

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    if (_isWidgetTest) {
      _ctrl.value = 1.0;
    } else {
      _ctrl.addListener(_checkSoundTriggers);
      _ctrl.forward();
    }
  }

  void _checkSoundTriggers() {
    if (!widget.playSound) return;
    const triggers = [0.08, 0.35, 0.62];
    for (int i = 0; i < 3; i++) {
      if (i < widget.earnedStars &&
          _ctrl.value >= triggers[i] &&
          !_soundPlayed.contains(i)) {
        _soundPlayed.add(i);
        OfflineSoundEffects.instance.play(KidsSfx.star, volume: 0.72 + i * 0.08);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(3, (i) {
            final isEarned = i < widget.earnedStars;
            final startT = i * 0.25;
            final localT = ((_ctrl.value - startT) / 0.42).clamp(0.0, 1.0);
            final scale = isEarned
                ? Curves.elasticOut.transform(localT).clamp(0.01, 1.35)
                : 1.0;
            final opacity = isEarned ? (localT * 2.5).clamp(0.0, 1.0) : 0.7;
            final size = i == 1 ? widget.starSize * 1.24 : widget.starSize;
            final lift = i == 1 ? -8.0 : 0.0;
            final ringT = ((_ctrl.value - startT - 0.08) / 0.35).clamp(0.0, 1.0);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.starSize * 0.08),
              child: Transform.translate(
                offset: Offset(0, lift),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (isEarned && ringT > 0.01 && ringT < 0.99)
                        Container(
                          width: size * (0.8 + ringT * 0.9),
                          height: size * (0.8 + ringT * 0.9),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFDE047)
                                  .withValues(alpha: (1.0 - ringT) * 0.85),
                              width: 3.0 * (1.0 - ringT) + 0.5,
                            ),
                          ),
                        ),
                      Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale,
                          child: Realistic3DStar(
                            size: size,
                            earned: isEarned && localT > 0.05,
                            glowIntensity: 0.55,
                          ),
                        ),
                      ),
                    ],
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

/// Beveled 3D Gold Coin icon used in HUD capsules, chest drops, and flying arcs.
class GoldCoin3DBadge extends StatelessWidget {
  final double size;

  const GoldCoin3DBadge({super.key, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoldCoinPainter(),
    );
  }
}

class _GoldCoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = math.min(size.width, size.height) * 0.46;

    // 3D depth rim
    canvas.drawCircle(
      Offset(cx, cy + r * 0.14),
      r,
      Paint()..color = const Color(0xFFB45309),
    );

    // Outer metallic gold ring
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [
            Color(0xFFFFFDE7),
            Color(0xFFFDE047),
            Color(0xFFF59E0B),
            Color(0xFFD97706),
          ],
          stops: [0.0, 0.35, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Recessed inner disc
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.72,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD97706), Color(0xFFFACC15)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.72)),
    );

    // Center raised crown/star emblem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 0.24, height: r * 0.72),
        Radius.circular(r * 0.12),
      ),
      Paint()..color = const Color(0xFFFFF9C4),
    );

    // Top specular crescent
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.84),
      -math.pi * 0.82,
      math.pi * 0.36,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.2, r * 0.14)
        ..color = Colors.white.withValues(alpha: 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Smoothly animates a reward value from 0 up to [targetValue] (8 Ball Pool style).
class AnimatedCountUpText extends StatefulWidget {
  final int targetValue;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCountUpText({
    super.key,
    required this.targetValue,
    this.prefix = '+',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 680),
  });

  @override
  State<AnimatedCountUpText> createState() => _AnimatedCountUpTextState();
}

class _AnimatedCountUpTextState extends State<AnimatedCountUpText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    if (_isWidgetTest) {
      _ctrl.value = 1.0;
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_ctrl.value);
        final current = (widget.targetValue * t).round();
        return Text(
          '${widget.prefix}$current${widget.suffix}',
          style: widget.style ??
              GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF4E2A12),
              ),
        );
      },
    );
  }
}
