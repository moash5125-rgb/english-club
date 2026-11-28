import 'dart:math' as math;
import 'package:flutter/material.dart';

bool get _isChestWidgetTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// 8 Ball Pool & Duolingo inspired Chest Tiers.
enum ChestTier {
  bronze,
  silver,
  gold,
  rainbow,
}

class _ChestPalette {
  final List<Color> bodyColors;
  final List<Color> trimColors;
  final Color trimLip;
  final Color glowColor;
  final Color gemColor;

  const _ChestPalette({
    required this.bodyColors,
    required this.trimColors,
    required this.trimLip,
    required this.glowColor,
    required this.gemColor,
  });

  static _ChestPalette of(ChestTier tier, {required bool isLocked}) {
    if (isLocked) {
      return const _ChestPalette(
        bodyColors: [Color(0xFF64748B), Color(0xFF475569), Color(0xFF334155)],
        trimColors: [Color(0xFFCBD5E1), Color(0xFF94A3B8), Color(0xFF64748B)],
        trimLip: Color(0xFF475569),
        glowColor: Color(0xFF94A3B8),
        gemColor: Color(0xFFCBD5E1),
      );
    }
    return switch (tier) {
      ChestTier.bronze => const _ChestPalette(
          bodyColors: [Color(0xFFD97706), Color(0xFFB45309), Color(0xFF78350F)],
          trimColors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFB45309)],
          trimLip: Color(0xFF78350F),
          glowColor: Color(0xFFFBBF24),
          gemColor: Color(0xFF38BDF8),
        ),
      ChestTier.silver => const _ChestPalette(
          bodyColors: [Color(0xFF60A5FA), Color(0xFF2563EB), Color(0xFF1E3A8A)],
          trimColors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF64748B)],
          trimLip: Color(0xFF475569),
          glowColor: Color(0xFF7DD3FC),
          gemColor: Color(0xFF38BDF8),
        ),
      ChestTier.gold => const _ChestPalette(
          bodyColors: [Color(0xFFEF4444), Color(0xFFB91C1C), Color(0xFF7F1D1D)],
          trimColors: [Color(0xFFFFF9C4), Color(0xFFFACC15), Color(0xFFD97706)],
          trimLip: Color(0xFF92400E),
          glowColor: Color(0xFFFDE047),
          gemColor: Color(0xFF10B981),
        ),
      ChestTier.rainbow => const _ChestPalette(
          bodyColors: [Color(0xFFA855F7), Color(0xFFEC4899), Color(0xFF38BDF8)],
          trimColors: [Color(0xFFFFF9C4), Color(0xFFFACC15), Color(0xFFD97706)],
          trimLip: Color(0xFF92400E),
          glowColor: Color(0xFFFDE047),
          gemColor: Color(0xFFF43F5E),
        ),
    };
  }
}

/// High-DPI, multi-layered 3D-lit volumetric Treasure Chest with perspective
/// hinged lid, popping padlock, interior gold coins & stars, and volumetric
/// light beam when opened.
class RealisticTreasureChest extends StatefulWidget {
  final ChestTier tier;
  final double size;
  final bool isOpen;
  final bool isLocked;
  final bool isReadyToOpen;
  final double openProgress; // 0..1 when driven externally, or follows [isOpen]

  const RealisticTreasureChest({
    super.key,
    this.tier = ChestTier.gold,
    this.size = 96,
    this.isOpen = false,
    this.isLocked = false,
    this.isReadyToOpen = false,
    this.openProgress = -1.0,
  });

  @override
  State<RealisticTreasureChest> createState() => _RealisticTreasureChestState();
}

class _RealisticTreasureChestState extends State<RealisticTreasureChest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleCtrl;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _syncIdleLoop();
  }

  @override
  void didUpdateWidget(covariant RealisticTreasureChest oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isReadyToOpen != widget.isReadyToOpen ||
        oldWidget.isOpen != widget.isOpen ||
        oldWidget.isLocked != widget.isLocked) {
      _syncIdleLoop();
    }
  }

  void _syncIdleLoop() {
    if (_isChestWidgetTest) {
      _idleCtrl.stop();
      _idleCtrl.value = 0.0;
      return;
    }
    if ((widget.isReadyToOpen && !widget.isLocked) || widget.isOpen) {
      if (!_idleCtrl.isAnimating) {
        _idleCtrl.repeat(reverse: true);
      }
    } else {
      _idleCtrl.stop();
      _idleCtrl.value = 0.0;
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveOpen = widget.openProgress >= 0.0
        ? widget.openProgress.clamp(0.0, 1.0)
        : (widget.isOpen ? 1.0 : 0.0);
    final palette = _ChestPalette.of(widget.tier, isLocked: widget.isLocked);

    return AnimatedBuilder(
      animation: _idleCtrl,
      builder: (context, _) {
        final pulse = _idleCtrl.value;
        final readyHop = (widget.isReadyToOpen && !widget.isOpen && !widget.isLocked)
            ? math.sin(pulse * math.pi) * -widget.size * 0.045
            : 0.0;
        final readyTilt = (widget.isReadyToOpen && !widget.isOpen && !widget.isLocked)
            ? math.sin(pulse * math.pi * 2) * 0.035
            : 0.0;

        return Transform.translate(
          offset: Offset(0, readyHop),
          child: Transform.rotate(
            angle: readyTilt,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _RealisticChestPainter(
                  tier: widget.tier,
                  palette: palette,
                  openT: effectiveOpen,
                  isLocked: widget.isLocked,
                  isReadyToOpen: widget.isReadyToOpen,
                  pulse: pulse,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RealisticChestPainter extends CustomPainter {
  final ChestTier tier;
  final _ChestPalette palette;
  final double openT;
  final bool isLocked;
  final bool isReadyToOpen;
  final double pulse;

  const _RealisticChestPainter({
    required this.tier,
    required this.palette,
    required this.openT,
    required this.isLocked,
    required this.isReadyToOpen,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Radiant Ready / Open Halo
    if ((isReadyToOpen && !isLocked) || openT > 0.1) {
      final haloAlpha = openT > 0.1
          ? (0.55 + pulse * 0.2).clamp(0.0, 0.8)
          : (0.28 + pulse * 0.25).clamp(0.0, 0.6);
      canvas.drawCircle(
        Offset(w * 0.5, h * 0.56),
        w * (0.48 + openT * 0.14),
        Paint()
          ..shader = RadialGradient(
            colors: [
              palette.glowColor.withValues(alpha: haloAlpha),
              palette.glowColor.withValues(alpha: haloAlpha * 0.3),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(
            center: Offset(w * 0.5, h * 0.56),
            radius: w * 0.62,
          )),
      );
    }

    // 2. Ground Contact Shadow
    canvas.drawOval(
      Rect.fromLTWH(w * 0.10, h * 0.84, w * 0.80, h * 0.14),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // 3. Open Lid Behind Treasure (tilted upward in perspective)
    if (openT > 0.05) {
      final lidLift = h * 0.22 * openT;
      final openLidRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.13, h * 0.16 - lidLift * 0.55, w * 0.74, h * 0.34),
        topLeft: Radius.circular(w * 0.26),
        topRight: Radius.circular(w * 0.26),
        bottomLeft: Radius.circular(w * 0.05),
        bottomRight: Radius.circular(w * 0.05),
      );
      canvas.drawRRect(
        openLidRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [palette.trimColors[2], palette.bodyColors[2]],
          ).createShader(openLidRect.outerRect),
      );
      // Inner rim highlight of opened lid
      canvas.drawRRect(
        openLidRect.deflate(w * 0.04),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.045
          ..color = palette.trimColors[1],
      );
    }

    // 4. Chest Lower Base Box (with 3D beveled lip)
    final baseRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.12, h * 0.48, w * 0.76, h * 0.40),
      topLeft: Radius.circular(w * 0.05),
      topRight: Radius.circular(w * 0.05),
      bottomLeft: Radius.circular(w * 0.12),
      bottomRight: Radius.circular(w * 0.12),
    );

    // Bottom 3D lip
    canvas.drawRRect(
      baseRect.shift(Offset(0, h * 0.035)),
      Paint()..color = palette.trimLip,
    );

    // Chest body panel gradient
    canvas.drawRRect(
      baseRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.bodyColors,
        ).createShader(baseRect.outerRect),
    );

    // Side metallic straps + bottom trim
    final strapPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: palette.trimColors,
      ).createShader(baseRect.outerRect);

    for (final sx in [0.12, 0.46, 0.80]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * sx, h * 0.48, w * 0.08, h * 0.40),
          Radius.circular(w * 0.02),
        ),
        strapPaint,
      );
    }

    // Top rim band of lower chest
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.45, w * 0.80, h * 0.08),
        Radius.circular(w * 0.04),
      ),
      strapPaint,
    );

    // 5. Interior Dark Cavity + Volumetric Light Beam + Overflowing Gold Coins & Stars
    if (openT > 0.08) {
      final cavity = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.39, w * 0.68, h * 0.12),
        Radius.circular(w * 0.04),
      );
      canvas.drawRRect(cavity, Paint()..color = const Color(0xFF291305));

      // Volumetric golden light shaft shooting out
      final beamAlpha = (0.55 * openT).clamp(0.0, 0.7);
      final beam = Path()
        ..moveTo(w * 0.22, h * 0.45)
        ..lineTo(w * 0.06, h * 0.02)
        ..lineTo(w * 0.94, h * 0.02)
        ..lineTo(w * 0.78, h * 0.45)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              const Color(0xFFFFF59D).withValues(alpha: beamAlpha),
              const Color(0xFFFDE047).withValues(alpha: beamAlpha * 0.35),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(0, 0, w, h * 0.5)),
      );

      // Overflowing 3D gold coins mound
      final coinOffsets = [
        Offset(0.30, 0.43),
        Offset(0.42, 0.39),
        Offset(0.55, 0.40),
        Offset(0.68, 0.43),
        Offset(0.36, 0.45),
        Offset(0.50, 0.44),
        Offset(0.62, 0.45),
      ];
      for (int i = 0; i < coinOffsets.length; i++) {
        final pos = Offset(
          w * coinOffsets[i].dx,
          h * coinOffsets[i].dy - (openT * h * 0.015),
        );
        final r = w * 0.072;
        canvas.drawCircle(
          pos.translate(0, r * 0.18),
          r,
          Paint()..color = const Color(0xFFB45309),
        );
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFFFFFDE7), Color(0xFFFACC15), Color(0xFFD97706)],
            ).createShader(Rect.fromCircle(center: pos, radius: r)),
        );
      }

      // Sparkling emerald / ruby / star crystal emerging
      _drawTinyStar(canvas, Offset(w * 0.50, h * 0.28), w * 0.075 * openT, const Color(0xFFFFF59D));
      _drawTinyStar(canvas, Offset(w * 0.32, h * 0.33), w * 0.05 * openT, const Color(0xFF67E8F9));
      _drawTinyStar(canvas, Offset(w * 0.70, h * 0.32), w * 0.05 * openT, const Color(0xFFF472B6));
    }

    // 6. Closed Domed 3D Lid (rotates up & fades out cleanly as chest opens)
    if (openT < 0.85) {
      final lidOpacity = (1.0 - (openT * 1.15)).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(w * 0.5, h * 0.47);
      canvas.scale(1.0, (1.0 - openT * 0.65).clamp(0.3, 1.0));
      canvas.translate(-w * 0.5, -h * 0.47 - openT * h * 0.14);

      final closedLidRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.10, h * 0.20, w * 0.80, h * 0.28),
        topLeft: Radius.circular(w * 0.28),
        topRight: Radius.circular(w * 0.28),
        bottomLeft: Radius.circular(w * 0.04),
        bottomRight: Radius.circular(w * 0.04),
      );
      canvas.drawRRect(
        closedLidRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.bodyColors
                .map((c) => c.withValues(alpha: lidOpacity))
                .toList(),
          ).createShader(closedLidRect.outerRect),
      );

      // Curved gold lid straps
      final lidStrapPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.trimColors
              .map((c) => c.withValues(alpha: lidOpacity))
              .toList(),
        ).createShader(closedLidRect.outerRect);
      for (final sx in [0.11, 0.45, 0.81]) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(w * sx, h * 0.20, w * 0.09, h * 0.28),
            topLeft: Radius.circular(w * 0.06),
            topRight: Radius.circular(w * 0.06),
          ),
          lidStrapPaint,
        );
      }

      // Glossy top highlight curve
      canvas.drawLine(
        Offset(w * 0.22, h * 0.26),
        Offset(w * 0.78, h * 0.26),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.42 * lidOpacity)
          ..strokeWidth = h * 0.032
          ..strokeCap = StrokeCap.round,
      );

      canvas.restore();
    }

    // 7. Front Keyhole Crest & Spring-Popping Padlock
    final crestCenter = Offset(w * 0.50, h * 0.52);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: crestCenter, width: w * 0.19, height: h * 0.17),
        Radius.circular(w * 0.05),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.trimColors,
        ).createShader(Rect.fromCenter(center: crestCenter, width: w * 0.19, height: h * 0.17)),
    );

    if (isLocked) {
      // Padlock shackle
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.46),
          width: w * 0.11,
          height: h * 0.10,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.025
          ..color = const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(
        crestCenter,
        w * 0.024,
        Paint()..color = const Color(0xFF1E293B),
      );
    } else {
      // Glowing inset gem inside clasp
      canvas.drawCircle(
        crestCenter,
        w * 0.044,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: [Colors.white, palette.gemColor],
          ).createShader(Rect.fromCircle(center: crestCenter, radius: w * 0.044)),
      );
    }
  }

  void _drawTinyStar(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0.5) return;
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final rad = i.isEven ? r : r * 0.34;
      final a = i * math.pi / 4;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RealisticChestPainter oldDelegate) =>
      oldDelegate.openT != openT ||
      oldDelegate.isLocked != isLocked ||
      oldDelegate.isReadyToOpen != isReadyToOpen ||
      oldDelegate.pulse != pulse ||
      oldDelegate.tier != tier;
}
