import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Volumetric, anti-aliased 3D-shaded outfit accessory painter replacing blurry
/// low-res PNG stickers with crisp, high-DPI Pixar-clay accessories that include
/// realistic specular sheen, material folds, lens reflections, and cast shadows.
class RealisticOutfitPiece extends StatelessWidget {
  final String outfitId;
  final double width;
  final double? height;
  final bool showCastShadow;
  final double swayRadians;
  final double shimmerPhase;

  const RealisticOutfitPiece({
    super.key,
    required this.outfitId,
    required this.width,
    this.height,
    this.showCastShadow = true,
    this.swayRadians = 0.0,
    this.shimmerPhase = 0.35,
  });

  static double defaultAspectFor(String outfitId) {
    return switch (outfitId) {
      'cool' || 'fox_sun_specs' || 'lion_amber_shades' || 'monster_cyber_visor' =>
        114.0 / 46.0,
      'safari' || 'fox_leaf_cap' || 'lion_safari_hat' || 'monster_bolt_cap' =>
        120.0 / 71.0,
      'wizard' || 'monster_galaxy_helm' => 107.0 / 78.0,
      'crown' || 'fox_acorn_crown' || 'lion_royal_crown' => 110.0 / 70.0,
      'hero' || 'fox_emerald_cape' || 'lion_scarlet_cape' => 107.0 / 76.0,
      'wings' || 'monster_jet_wings' => 136.0 / 76.0,
      'star' ||
      'fox_compass_badge' ||
      'lion_roar_badge' ||
      'monster_orb_badge' =>
        101.0 / 83.0,
      'boot_left' ||
      'boot_right' ||
      'fox_boot_left' ||
      'fox_boot_right' ||
      'lion_boot_left' ||
      'lion_boot_right' ||
      'monster_boot_left' ||
      'monster_boot_right' =>
        64.0 / 55.0,
      'rainbow_boots' ||
      'fox_swift_boots' ||
      'lion_trail_boots' ||
      'monster_comet_boots' =>
        104.0 / 70.0,
      _ => 1.2,
    };
  }

  @override
  Widget build(BuildContext context) {
    final h = height ?? (width / defaultAspectFor(outfitId));
    return CustomPaint(
      size: Size(width, h),
      painter: _RealisticOutfitPainter(
        outfitId: outfitId,
        showCastShadow: showCastShadow,
        swayRadians: swayRadians,
        shimmerPhase: shimmerPhase,
      ),
    );
  }
}

class _RealisticOutfitPainter extends CustomPainter {
  final String outfitId;
  final bool showCastShadow;
  final double swayRadians;
  final double shimmerPhase;

  const _RealisticOutfitPainter({
    required this.outfitId,
    required this.showCastShadow,
    required this.swayRadians,
    required this.shimmerPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (outfitId) {
      case 'safari':
      case 'lion_safari_hat':
        _paintSafariHat(canvas, size);
      case 'fox_leaf_cap':
        _paintStyledCap(
          canvas,
          size,
          topLight: const Color(0xFF4ADE80),
          midColor: const Color(0xFF16A34A),
          darkColor: const Color(0xFF14532D),
          accentColor: const Color(0xFFFACC15),
          hasAntenna: false,
        );
      case 'monster_bolt_cap':
        _paintStyledCap(
          canvas,
          size,
          topLight: const Color(0xFFC084FC),
          midColor: const Color(0xFF7C3AED),
          darkColor: const Color(0xFF4C1D95),
          accentColor: const Color(0xFF38BDF8),
          hasAntenna: true,
        );
      case 'wizard':
        _paintWizardHat(canvas, size);
      case 'monster_galaxy_helm':
        _paintStyledCap(
          canvas,
          size,
          topLight: const Color(0xFF67E8F9),
          midColor: const Color(0xFF0284C7),
          darkColor: const Color(0xFF1E3A8A),
          accentColor: const Color(0xFFFDE047),
          hasAntenna: true,
        );
      case 'crown':
      case 'lion_royal_crown':
        _paintRoyalCrown(canvas, size);
      case 'fox_acorn_crown':
        _paintTintedCrown(
          canvas,
          size,
          baseColors: const [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFB45309)],
          gemColor: const Color(0xFF22C55E),
          gemHi: const Color(0xFFBBF7D0),
        );
      case 'cool':
        _paintCoolSunglasses(canvas, size);
      case 'fox_sun_specs':
        _paintCustomGlasses(
          canvas,
          size,
          frameColors: const [Color(0xFFFB923C), Color(0xFFEA580C)],
          lensColors: const [Color(0xFF38BDF8), Color(0xFF0369A1), Color(0xFF0C4A6E)],
        );
      case 'lion_amber_shades':
        _paintCustomGlasses(
          canvas,
          size,
          frameColors: const [Color(0xFFFACC15), Color(0xFFB45309)],
          lensColors: const [Color(0xFFFDE68A), Color(0xFF92400E), Color(0xFF451A03)],
        );
      case 'monster_cyber_visor':
        _paintCyberVisor(canvas, size);
      case 'hero':
        _paintHeroCape(canvas, size);
      case 'fox_emerald_cape':
        _paintTintedCape(
          canvas,
          size,
          colors: const [Color(0xFF4ADE80), Color(0xFF16A34A), Color(0xFF14532D)],
          trimColor: const Color(0xFFFDE047),
        );
      case 'lion_scarlet_cape':
        _paintTintedCape(
          canvas,
          size,
          colors: const [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFF881337)],
          trimColor: const Color(0xFFFACC15),
        );
      case 'wings':
        _paintSkyWings(canvas, size);
      case 'monster_jet_wings':
        _paintCyberJetpack(canvas, size);
      case 'star':
      case 'lion_roar_badge':
        _paintStarBadge(canvas, size);
      case 'fox_compass_badge':
        _paintCompassBadge(canvas, size);
      case 'monster_orb_badge':
        _paintNovaBadge(canvas, size);
      case 'boot_left':
        _paintSingleBoot(canvas, size, isRight: false);
      case 'boot_right':
        _paintSingleBoot(canvas, size, isRight: true);
      case 'fox_boot_left':
        _paintThemedBoot(canvas, size, isRight: false, primary: const Color(0xFF10B981), dark: const Color(0xFF065F46), cuff: const Color(0xFFF59E0B));
      case 'fox_boot_right':
        _paintThemedBoot(canvas, size, isRight: true, primary: const Color(0xFF10B981), dark: const Color(0xFF065F46), cuff: const Color(0xFFF59E0B));
      case 'lion_boot_left':
        _paintThemedBoot(canvas, size, isRight: false, primary: const Color(0xFFF59E0B), dark: const Color(0xFF92400E), cuff: const Color(0xFFDC2626));
      case 'lion_boot_right':
        _paintThemedBoot(canvas, size, isRight: true, primary: const Color(0xFFF59E0B), dark: const Color(0xFF92400E), cuff: const Color(0xFFDC2626));
      case 'monster_boot_left':
        _paintThemedBoot(canvas, size, isRight: false, primary: const Color(0xFF8B5CF6), dark: const Color(0xFF4C1D95), cuff: const Color(0xFF22D3EE));
      case 'monster_boot_right':
        _paintThemedBoot(canvas, size, isRight: true, primary: const Color(0xFF8B5CF6), dark: const Color(0xFF4C1D95), cuff: const Color(0xFF22D3EE));
      case 'rainbow_boots':
        _paintBootPair(canvas, size);
      case 'fox_swift_boots':
        _paintThemedBootPair(canvas, size, primary: const Color(0xFF10B981), dark: const Color(0xFF065F46), cuff: const Color(0xFFF59E0B));
      case 'lion_trail_boots':
        _paintThemedBootPair(canvas, size, primary: const Color(0xFFF59E0B), dark: const Color(0xFF92400E), cuff: const Color(0xFFDC2626));
      case 'monster_comet_boots':
        _paintThemedBootPair(canvas, size, primary: const Color(0xFF8B5CF6), dark: const Color(0xFF4C1D95), cuff: const Color(0xFF22D3EE));
    }
  }

  void _paintSafariHat(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showCastShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.04, h * 0.56, w * 0.92, h * 0.44),
        Paint()
          ..color = const Color(0xFF3E2723).withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }

    // Brim base with 3D curved thickness
    final brimRect = Rect.fromLTWH(w * 0.02, h * 0.52, w * 0.96, h * 0.42);
    canvas.drawOval(
      brimRect.shift(Offset(0, h * 0.04)),
      Paint()..color = const Color(0xFFB5894C),
    );
    canvas.drawOval(
      brimRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDE4A6), Color(0xFFE7BD74), Color(0xFFC6934B)],
        ).createShader(brimRect),
    );

    // Pith helmet dome
    final domePath = Path()
      ..moveTo(w * 0.17, h * 0.68)
      ..cubicTo(w * 0.19, h * 0.16, w * 0.36, h * 0.10, w * 0.50, h * 0.10)
      ..cubicTo(w * 0.64, h * 0.10, w * 0.81, h * 0.16, w * 0.83, h * 0.68)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.17, h * 0.68)
      ..close();
    canvas.drawPath(
      domePath,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.28, -0.35),
          radius: 0.95,
          colors: [Color(0xFFFFF0C7), Color(0xFFE9C27B), Color(0xFFB9863D)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Top button
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.10), width: w * 0.14, height: h * 0.10),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF3CC), Color(0xFFC89143)],
        ).createShader(Rect.fromLTWH(w * 0.43, h * 0.05, w * 0.14, h * 0.10)),
    );

    // Leather hat band + golden explorer pin
    final bandPath = Path()
      ..moveTo(w * 0.168, h * 0.54)
      ..quadraticBezierTo(w * 0.50, h * 0.72, w * 0.832, h * 0.54)
      ..lineTo(w * 0.835, h * 0.67)
      ..quadraticBezierTo(w * 0.50, h * 0.84, w * 0.165, h * 0.67)
      ..close();
    canvas.drawPath(
      bandPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF783F1D), Color(0xFF9C5427), Color(0xFF5D2F14)],
        ).createShader(Rect.fromLTWH(0, h * 0.5, w, h * 0.35)),
    );

    // Brass badge clasp on right side
    final pinCenter = Offset(w * 0.68, h * 0.65);
    canvas.drawCircle(pinCenter, w * 0.055, Paint()..color = const Color(0xFF5D2F14));
    canvas.drawCircle(
      pinCenter,
      w * 0.042,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFFF59D), Color(0xFFF59E0B)],
        ).createShader(Rect.fromCircle(center: pinCenter, radius: w * 0.042)),
    );
  }

  void _paintWizardHat(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showCastShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.04, h * 0.65, w * 0.92, h * 0.34),
        Paint()
          ..color = const Color(0xFF1E1B4B).withValues(alpha: 0.34)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }

    // Thick 3D brim
    final brimRect = Rect.fromLTWH(w * 0.03, h * 0.60, w * 0.94, h * 0.36);
    canvas.drawOval(
      brimRect.shift(Offset(0, h * 0.045)),
      Paint()..color = const Color(0xFF4C1D95),
    );
    canvas.drawOval(
      brimRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC4B5FD), Color(0xFF7C3AED), Color(0xFF5B21B6)],
        ).createShader(brimRect),
    );

    // Curved 3D wizard cone with slumped tip
    final conePath = Path()
      ..moveTo(w * 0.21, h * 0.72)
      ..cubicTo(w * 0.28, h * 0.38, w * 0.40, h * 0.07, w * 0.56, h * 0.05)
      ..cubicTo(w * 0.65, h * 0.04, w * 0.72, h * 0.14, w * 0.78, h * 0.24)
      ..cubicTo(w * 0.72, h * 0.25, w * 0.65, h * 0.22, w * 0.62, h * 0.26)
      ..cubicTo(w * 0.70, h * 0.42, w * 0.77, h * 0.58, w * 0.80, h * 0.72)
      ..quadraticBezierTo(w * 0.50, h * 0.84, w * 0.21, h * 0.72)
      ..close();
    canvas.drawPath(
      conePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD8B4FE), Color(0xFF8B5CF6), Color(0xFF4C1D95)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Glossy specular ridge highlight along left cone fold
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.34, h * 0.52)
        ..quadraticBezierTo(w * 0.43, h * 0.23, w * 0.53, h * 0.11),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.38),
    );

    // Lavender belt + 3D gold buckle
    final beltPath = Path()
      ..moveTo(w * 0.22, h * 0.60)
      ..quadraticBezierTo(w * 0.50, h * 0.73, w * 0.78, h * 0.60)
      ..lineTo(w * 0.80, h * 0.72)
      ..quadraticBezierTo(w * 0.50, h * 0.84, w * 0.20, h * 0.72)
      ..close();
    canvas.drawPath(
      beltPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF472B6), Color(0xFFC084FC), Color(0xFF9333EA)],
        ).createShader(Rect.fromLTWH(0, h * 0.58, w, h * 0.26)),
    );

    // Golden stars on cone
    _drawMiniStar(canvas, Offset(w * 0.41, h * 0.42), w * 0.075, const Color(0xFFFDE047));
    _drawMiniStar(canvas, Offset(w * 0.62, h * 0.49), w * 0.055, const Color(0xFFFEF08A));

    // Gold buckle
    final buckleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.72), width: w * 0.19, height: h * 0.20),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(
      buckleRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.048
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF59D), Color(0xFFF59E0B)],
        ).createShader(buckleRect.outerRect),
    );
  }

  void _paintRoyalCrown(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showCastShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.14, h * 0.72, w * 0.72, h * 0.24),
        Paint()
          ..color = const Color(0xFF451A03).withValues(alpha: 0.34)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    // Back velvet cushion inside crown
    canvas.drawOval(
      Rect.fromLTWH(w * 0.20, h * 0.38, w * 0.60, h * 0.42),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFEF4444), Color(0xFF991B1B)],
        ).createShader(Rect.fromLTWH(w * 0.20, h * 0.38, w * 0.60, h * 0.42)),
    );

    // Crown 5-peak golden silhouette
    final crown = Path()
      ..moveTo(w * 0.16, h * 0.82)
      ..lineTo(w * 0.09, h * 0.28)
      ..lineTo(w * 0.30, h * 0.46)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.70, h * 0.46)
      ..lineTo(w * 0.91, h * 0.28)
      ..lineTo(w * 0.84, h * 0.82)
      ..quadraticBezierTo(w * 0.50, h * 0.94, w * 0.16, h * 0.82)
      ..close();

    canvas.drawPath(
      crown.shift(Offset(0, h * 0.04)),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF59D), Color(0xFFFACC15), Color(0xFFD97706)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Golden pearls on crown tips
    for (final pt in [
      Offset(w * 0.09, h * 0.26),
      Offset(w * 0.50, h * 0.13),
      Offset(w * 0.91, h * 0.26),
    ]) {
      canvas.drawCircle(
        pt,
        w * 0.055,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [Colors.white, Color(0xFFFDE047), Color(0xFFD97706)],
          ).createShader(Rect.fromCircle(center: pt, radius: w * 0.055)),
      );
    }

    // Center emerald gem + ruby side gems
    _drawGem(canvas, Offset(w * 0.50, h * 0.68), w * 0.075, const Color(0xFF10B981), const Color(0xFFA7F3D0));
    _drawGem(canvas, Offset(w * 0.29, h * 0.66), w * 0.052, const Color(0xFF38BDF8), const Color(0xFFBAE6FD));
    _drawGem(canvas, Offset(w * 0.71, h * 0.66), w * 0.052, const Color(0xFFF43F5E), const Color(0xFFFECDD3));
  }

  void _paintCoolSunglasses(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (showCastShadow) {
      for (final cx in [w * 0.26, w * 0.74]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, h * 0.56), width: w * 0.42, height: h * 0.80),
            Radius.circular(h * 0.26),
          ),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.34)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }
    }

    // Sleek 3D dark-indigo / obsidian frame
    final framePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4F46E5), Color(0xFF312E81), Color(0xFF1E1B4B)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Bridge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.14, w * 0.24, h * 0.24),
        Radius.circular(h * 0.10),
      ),
      framePaint,
    );

    for (final leftSide in [true, false]) {
      final lx = leftSide ? w * 0.02 : w * 0.54;
      final outer = RRect.fromRectAndCorners(
        Rect.fromLTWH(lx, h * 0.06, w * 0.44, h * 0.86),
        topLeft: Radius.circular(h * 0.22),
        topRight: Radius.circular(h * 0.22),
        bottomLeft: Radius.circular(h * 0.42),
        bottomRight: Radius.circular(h * 0.42),
      );
      canvas.drawRRect(outer, framePaint);

      final inner = outer.deflate(h * 0.12);
      canvas.drawRRect(
        inner,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF0F172A), Color(0xFF334155)],
          ).createShader(inner.outerRect),
      );

      // Diagonal glossy lens reflection
      canvas.save();
      canvas.clipRRect(inner);
      final glintOffset = (shimmerPhase - 0.5) * w * 0.06;
      final glint = Path()
        ..moveTo(inner.left + inner.width * 0.18 + glintOffset, inner.top - 4)
        ..lineTo(inner.left + inner.width * 0.44 + glintOffset, inner.top - 4)
        ..lineTo(inner.left + inner.width * 0.14 + glintOffset, inner.bottom + 4)
        ..lineTo(inner.left - inner.width * 0.08 + glintOffset, inner.bottom + 4)
        ..close();
      canvas.drawPath(
        glint,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.45),
              const Color(0xFF93C5FD).withValues(alpha: 0.18),
            ],
          ).createShader(inner.outerRect),
      );
      canvas.restore();
    }
  }

  void _paintHeroCape(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final flutter = math.sin(swayRadians * 6.0) * w * 0.04;

    // Flowing fabric behind character
    final capePath = Path()
      ..moveTo(w * 0.24, h * 0.08)
      ..quadraticBezierTo(w * 0.50, h * 0.14, w * 0.76, h * 0.08)
      ..cubicTo(w * 0.88 + flutter, h * 0.36, w * 0.96 + flutter, h * 0.74, w * 0.94 + flutter, h * 0.96)
      ..quadraticBezierTo(w * 0.50 + flutter * 0.5, h * 0.88, w * 0.06 + flutter, h * 0.96)
      ..cubicTo(w * 0.04 + flutter, h * 0.74, w * 0.12 + flutter, h * 0.36, w * 0.24, h * 0.08)
      ..close();

    canvas.drawPath(
      capePath.shift(const Offset(0, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawPath(
      capePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFB7185), Color(0xFFE11D48), Color(0xFF881337)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Subtle vertical cloth folds
    for (final fx in [0.34, 0.66]) {
      canvas.drawLine(
        Offset(w * fx, h * 0.20),
        Offset(w * (fx + (fx < 0.5 ? -0.05 : 0.05)) + flutter, h * 0.90),
        Paint()
          ..color = const Color(0xFF881337).withValues(alpha: 0.35)
          ..strokeWidth = w * 0.03
          ..strokeCap = StrokeCap.round,
      );
    }

    // Gold clasps + cord
    canvas.drawArc(
      Rect.fromLTWH(w * 0.34, h * 0.05, w * 0.32, h * 0.16),
      0.15,
      math.pi - 0.30,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFDE047),
    );
    for (final bx in [0.34, 0.66]) {
      final c = Offset(w * bx, h * 0.12);
      canvas.drawCircle(
        c,
        w * 0.055,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [Color(0xFFFFF9C4), Color(0xFFF59E0B)],
          ).createShader(Rect.fromCircle(center: c, radius: w * 0.055)),
      );
    }
  }

  void _paintSkyWings(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final flap = math.sin(swayRadians * 7.0) * 0.10;

    for (final isRight in [false, true]) {
      canvas.save();
      final pivot = Offset(w * (isRight ? 0.56 : 0.44), h * 0.52);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate((isRight ? 1 : -1) * flap);
      if (isRight) canvas.scale(-1, 1);

      final wing = Path()
        ..moveTo(0, 0)
        ..cubicTo(-w * 0.18, -h * 0.45, -w * 0.44, -h * 0.42, -w * 0.44, -h * 0.08)
        ..cubicTo(-w * 0.42, h * 0.10, -w * 0.34, h * 0.22, -w * 0.26, h * 0.24)
        ..cubicTo(-w * 0.24, h * 0.34, -w * 0.15, h * 0.36, -w * 0.08, h * 0.28)
        ..quadraticBezierTo(-w * 0.02, h * 0.22, 0, 0)
        ..close();

      canvas.drawPath(
        wing.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0xFF0369A1).withValues(alpha: 0.26)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        wing,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFBAE6FD), Color(0xFF60A5FA)],
          ).createShader(Rect.fromLTWH(-w * 0.45, -h * 0.45, w * 0.45, h * 0.85)),
      );
      canvas.drawPath(
        wing,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = const Color(0xFFFDE047),
      );
      canvas.restore();
    }
  }

  void _paintStarBadge(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = math.min(size.width, size.height) * 0.46;

    if (showCastShadow) {
      _drawStarShape(
        canvas,
        Offset(cx, cy + 2.5),
        r,
        Paint()
          ..color = const Color(0xFF451A03).withValues(alpha: 0.32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    _drawStarShape(
      canvas,
      Offset(cx, cy),
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.9,
          colors: [Color(0xFFFFF9C4), Color(0xFFFACC15), Color(0xFFD97706)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );
    _drawStarShape(
      canvas,
      Offset(cx, cy),
      r * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.78),
    );
  }

  void _paintBootPair(Canvas canvas, Size size) {
    final halfW = size.width * 0.46;
    canvas.save();
    _paintSingleBoot(canvas, Size(halfW, size.height), isRight: false);
    canvas.translate(size.width * 0.54, 0);
    _paintSingleBoot(canvas, Size(halfW, size.height), isRight: true);
    canvas.restore();
  }

  void _paintSingleBoot(Canvas canvas, Size size, {required bool isRight}) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    if (isRight) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    if (showCastShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.04, h * 0.80, w * 0.92, h * 0.22),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Boot body (facing left by default)
    final boot = Path()
      ..moveTo(w * 0.26, h * 0.14)
      ..lineTo(w * 0.86, h * 0.14)
      ..lineTo(w * 0.88, h * 0.84)
      ..quadraticBezierTo(w * 0.45, h * 0.96, w * 0.08, h * 0.86)
      ..cubicTo(w * 0.04, h * 0.62, w * 0.16, h * 0.54, w * 0.28, h * 0.50)
      ..close();

    canvas.drawPath(
      boot,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFFB7185),
            Color(0xFFF59E0B),
            Color(0xFF4ADE80),
            Color(0xFF38BDF8),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Yellow puffy toe cap
    canvas.drawOval(
      Rect.fromLTWH(w * 0.05, h * 0.58, w * 0.36, h * 0.30),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFFF9C4), Color(0xFFFACC15), Color(0xFFEAB308)],
        ).createShader(Rect.fromLTWH(w * 0.05, h * 0.58, w * 0.36, h * 0.30)),
    );

    // Magenta top cuff
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.06, w * 0.68, h * 0.20),
        Radius.circular(h * 0.10),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF472B6), Color(0xFFA21CAF)],
        ).createShader(Rect.fromLTWH(w * 0.22, h * 0.06, w * 0.68, h * 0.20)),
    );

    // Cream laces
    for (final ly in [0.34, 0.44, 0.54]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, h * ly, w * 0.24, h * 0.065),
          Radius.circular(h * 0.03),
        ),
        Paint()..color = const Color(0xFFFFF8DC),
      );
    }

    canvas.restore();
  }

  void _paintStyledCap(
    Canvas canvas,
    Size size, {
    required Color topLight,
    required Color midColor,
    required Color darkColor,
    required Color accentColor,
    required bool hasAntenna,
  }) {
    final w = size.width;
    final h = size.height;
    if (showCastShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.08, h * 0.56, w * 0.84, h * 0.38),
        Paint()
          ..color = darkColor.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    final dome = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..cubicTo(w * 0.18, h * 0.14, w * 0.82, h * 0.14, w * 0.86, h * 0.72)
      ..quadraticBezierTo(w * 0.50, h * 0.86, w * 0.14, h * 0.72)
      ..close();
    canvas.drawPath(
      dome,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topLight, midColor, darkColor],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.16, h * 0.62, w * 0.82, h * 0.26),
      Paint()..color = darkColor,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.44),
      w * 0.09,
      Paint()..color = accentColor,
    );
    if (hasAntenna) {
      canvas.drawLine(
        Offset(w * 0.50, h * 0.20),
        Offset(w * 0.50, h * 0.06),
        Paint()
          ..color = accentColor
          ..strokeWidth = w * 0.045
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(Offset(w * 0.50, h * 0.06), w * 0.065, Paint()..color = accentColor);
    }
  }

  void _paintTintedCrown(
    Canvas canvas,
    Size size, {
    required List<Color> baseColors,
    required Color gemColor,
    required Color gemHi,
  }) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.14, h * 0.84)
      ..lineTo(w * 0.10, h * 0.26)
      ..lineTo(w * 0.34, h * 0.54)
      ..lineTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.66, h * 0.54)
      ..lineTo(w * 0.90, h * 0.26)
      ..lineTo(w * 0.86, h * 0.84)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: baseColors,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    _drawGem(canvas, Offset(w * 0.50, h * 0.64), w * 0.075, gemColor, gemHi);
    _drawGem(canvas, Offset(w * 0.50, h * 0.12), w * 0.05, gemColor, gemHi);
  }

  void _paintCustomGlasses(
    Canvas canvas,
    Size size, {
    required List<Color> frameColors,
    required List<Color> lensColors,
  }) {
    final w = size.width;
    final h = size.height;
    final framePaint = Paint()
      ..shader = LinearGradient(colors: frameColors)
          .createShader(Rect.fromLTWH(0, 0, w, h));
    for (final left in [w * 0.04, w * 0.55]) {
      final outer = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, h * 0.10, w * 0.41, h * 0.80),
        Radius.circular(h * 0.26),
      );
      canvas.drawRRect(outer, framePaint);
      final inner = RRect.fromRectAndRadius(
        Rect.fromLTWH(left + w * 0.04, h * 0.20, w * 0.33, h * 0.60),
        Radius.circular(h * 0.20),
      );
      canvas.drawRRect(
        inner,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: lensColors,
          ).createShader(inner.outerRect),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.26, w * 0.16, h * 0.18),
        Radius.circular(h * 0.06),
      ),
      framePaint,
    );
  }

  void _paintCyberVisor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final visor = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.12, w * 0.92, h * 0.74),
      Radius.circular(h * 0.36),
    );
    canvas.drawRRect(
      visor,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF06B6D4), Color(0xFF3B82F6), Color(0xFF8B5CF6)],
        ).createShader(visor.outerRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.09, h * 0.22, w * 0.82, h * 0.54),
        Radius.circular(h * 0.26),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF67E8F9), Color(0xFF1E3A8A)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawLine(
      Offset(w * 0.18, h * 0.36),
      Offset(w * 0.42, h * 0.36),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = h * 0.09
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintTintedCape(
    Canvas canvas,
    Size size, {
    required List<Color> colors,
    required Color trimColor,
  }) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.translate(w * 0.50, 0);
    canvas.rotate(swayRadians);
    canvas.translate(-w * 0.50, 0);
    final cape = Path()
      ..moveTo(w * 0.26, h * 0.08)
      ..lineTo(w * 0.74, h * 0.08)
      ..lineTo(w * 0.94, h * 0.92)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.06, h * 0.92)
      ..close();
    canvas.drawPath(
      cape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.12), w * 0.075, Paint()..color = trimColor);
    canvas.restore();
  }

  void _paintCyberJetpack(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (final x in [w * 0.12, w * 0.64]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, h * 0.12, w * 0.24, h * 0.62),
          Radius.circular(w * 0.10),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF38BDF8), Color(0xFF6366F1)],
          ).createShader(Rect.fromLTWH(x, h * 0.12, w * 0.24, h * 0.62)),
      );
      canvas.drawOval(
        Rect.fromLTWH(x + w * 0.04, h * 0.72, w * 0.16, h * 0.22),
        Paint()..color = const Color(0xFFFACC15),
      );
    }
  }

  void _paintCompassBadge(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = math.min(size.width, size.height) * 0.42;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFACC15));
    canvas.drawCircle(c, r * 0.74, Paint()..color = const Color(0xFF1E3A8A));
    _drawStarShape(canvas, c, r * 0.54, Paint()..color = const Color(0xFF4ADE80));
  }

  void _paintNovaBadge(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = math.min(size.width, size.height) * 0.42;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF67E8F9), Color(0xFF8B5CF6), Color(0xFF4C1D95)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    _drawMiniStar(canvas, c, r * 0.45, Colors.white);
  }

  void _paintThemedBootPair(
    Canvas canvas,
    Size size, {
    required Color primary,
    required Color dark,
    required Color cuff,
  }) {
    final halfW = size.width * 0.48;
    canvas.save();
    _paintThemedBoot(canvas, Size(halfW, size.height), isRight: false, primary: primary, dark: dark, cuff: cuff);
    canvas.restore();
    canvas.save();
    canvas.translate(size.width * 0.52, 0);
    _paintThemedBoot(canvas, Size(halfW, size.height), isRight: true, primary: primary, dark: dark, cuff: cuff);
    canvas.restore();
  }

  void _paintThemedBoot(
    Canvas canvas,
    Size size, {
    required bool isRight,
    required Color primary,
    required Color dark,
    required Color cuff,
  }) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    if (isRight) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final upper = Path()
      ..moveTo(w * 0.24, h * 0.14)
      ..lineTo(w * 0.84, h * 0.14)
      ..lineTo(w * 0.86, h * 0.84)
      ..lineTo(w * 0.16, h * 0.84)
      ..quadraticBezierTo(w * 0.04, h * 0.68, w * 0.24, h * 0.54)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..shader = LinearGradient(colors: [primary, dark])
            .createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.06, w * 0.68, h * 0.20),
        Radius.circular(h * 0.09),
      ),
      Paint()..color = cuff,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.80, w * 0.82, h * 0.14),
        Radius.circular(h * 0.06),
      ),
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  void _drawMiniStar(Canvas canvas, Offset center, double r, Color color) {
    _drawStarShape(canvas, center, r, Paint()..color = color);
  }

  void _drawGem(Canvas canvas, Offset center, double r, Color main, Color hi) {
    canvas.drawCircle(
      center,
      r * 1.18,
      Paint()..color = const Color(0xFF92400E),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          colors: [hi, main],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _drawStarShape(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    const points = 5;
    final innerR = r * 0.48;
    for (int i = 0; i < points * 2; i++) {
      final rad = i.isEven ? r : innerR;
      final a = -math.pi / 2 + (i * math.pi / points);
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RealisticOutfitPainter oldDelegate) =>
      oldDelegate.outfitId != outfitId ||
      oldDelegate.swayRadians != swayRadians ||
      oldDelegate.shimmerPhase != shimmerPhase;
}
