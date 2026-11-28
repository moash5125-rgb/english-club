import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/kids_state_manager.dart';
import 'animated_fox_mascot.dart';
import 'precision_outfit_widgets.dart';
import 'rive_mascot_widget.dart';

bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Calibrated anchor specification placing each 3D outfit piece onto an exact
/// anatomical landmark of a character sprite/artboard.
class _OutfitAnchor {
  final double leftFrac;
  final double topFrac;
  final double widthFrac;
  final double angle;

  const _OutfitAnchor({
    required this.leftFrac,
    required this.topFrac,
    required this.widthFrac,
    this.angle = 0.0,
  });

  Widget buildPositioned(
    double bodyW,
    double bodyH,
    String outfitId, {
    double swayRadians = 0.0,
    double shimmerPhase = 0.35,
  }) {
    final w = bodyW * widthFrac;
    return Positioned(
      left: bodyW * leftFrac,
      top: bodyH * topFrac,
      width: w,
      child: Transform.rotate(
        angle: angle,
        child: RealisticOutfitPiece(
          outfitId: outfitId,
          width: w,
          swayRadians: swayRadians,
          shimmerPhase: shimmerPhase,
        ),
      ),
    );
  }
}

/// Realistic oval contact shadow that reacts to jump height so characters look
/// physically grounded on pedestals, islands, and boards.
class _GroundedContactShadow extends StatelessWidget {
  final double width;
  final double liftPx;

  const _GroundedContactShadow({
    required this.width,
    required this.liftPx,
  });

  @override
  Widget build(BuildContext context) {
    final heightScale = (1.0 - (liftPx.abs() / 46.0)).clamp(0.55, 1.0);
    return IgnorePointer(
      child: Container(
        width: width * 0.66 * heightScale,
        height: math.max(8.0, width * 0.11 * heightScale),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(
            Radius.elliptical(width * 0.66, math.max(8.0, width * 0.11)),
          ),
          gradient: RadialGradient(
            colors: [
              const Color(0xFF0F172A).withValues(alpha: 0.30 * heightScale),
              const Color(0xFF0F172A).withValues(alpha: 0.12 * heightScale),
              Colors.transparent,
            ],
            stops: const [0.0, 0.58, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Burst of soft golden sparkles rendered briefly on character tap or celebration.
class _TapSparkleBurst extends StatelessWidget {
  final double progress;
  final double size;

  const _TapSparkleBurst({
    required this.progress,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (progress <= 0.01 || progress >= 0.99) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(
        size: Size(size, size),
        painter: _TapSparklePainter(progress: progress),
      ),
    );
  }
}

class _TapSparklePainter extends CustomPainter {
  final double progress;
  const _TapSparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.45;
    final maxR = size.width * 0.52;
    final alpha = (1.0 - progress).clamp(0.0, 1.0);

    for (int i = 0; i < 8; i++) {
      final a = (i / 8.0) * 2 * math.pi + 0.35;
      final r = maxR * (0.28 + 0.72 * Curves.easeOut.transform(progress));
      final pt = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
      final starR = (5.5 - progress * 3.5).clamp(1.5, 6.0);
      final color = i.isEven
          ? const Color(0xFFFDE047).withValues(alpha: alpha)
          : const Color(0xFF38BDF8).withValues(alpha: alpha);
      final paint = Paint()..color = color;
      final path = Path();
      for (int p = 0; p < 8; p++) {
        final rad = p.isEven ? starR : starR * 0.36;
        final pa = p * math.pi / 4.0;
        final v = Offset(pt.dx + math.cos(pa) * rad, pt.dy + math.sin(pa) * rad);
        if (p == 0) {
          path.moveTo(v.dx, v.dy);
        } else {
          path.lineTo(v.dx, v.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TapSparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Interactive 3D-perspective wrapper providing touch tilt, squash-and-stretch
/// hop physics, grounded shadow, and tap sparkle reaction while preserving
/// the character's original Pixar-realistic rendering.
class _InteractiveCharacterRig extends StatefulWidget {
  final double width;
  final double height;
  final bool isHappy;
  final bool isThinking;
  final String reactTriggerKey;
  final VoidCallback? onTap;
  final Widget Function(
    BuildContext context,
    double idleBreath,
    double hopValue,
    double swayRadians,
    double shimmerPhase,
  ) builder;

  const _InteractiveCharacterRig({
    required this.width,
    required this.height,
    required this.isHappy,
    required this.isThinking,
    required this.reactTriggerKey,
    this.onTap,
    required this.builder,
  });

  @override
  State<_InteractiveCharacterRig> createState() => _InteractiveCharacterRigState();
}

class _InteractiveCharacterRigState extends State<_InteractiveCharacterRig>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _hopCtrl;
  Offset _touchTilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _hopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    if (_isWidgetTestBinding) {
      _idleCtrl.value = 0.25;
    } else {
      _idleCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _InteractiveCharacterRig oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isWidgetTestBinding &&
        ((widget.isHappy && !oldWidget.isHappy) ||
            widget.reactTriggerKey != oldWidget.reactTriggerKey)) {
      _hopCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    _hopCtrl.dispose();
    super.dispose();
  }

  void _updateTilt(Offset localPos) {
    if (widget.width <= 0 || widget.height <= 0) return;
    final nx = ((localPos.dx / widget.width) * 2 - 1).clamp(-1.0, 1.0);
    final ny = ((localPos.dy / widget.height) * 2 - 1).clamp(-1.0, 1.0);
    setState(() => _touchTilt = Offset(nx, ny));
  }

  void _triggerTap() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    if (!_isWidgetTestBinding) {
      _hopCtrl.forward(from: 0.0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _updateTilt(e.localPosition),
      onPointerMove: (e) => _updateTilt(e.localPosition),
      onPointerUp: (_) => setState(() => _touchTilt = Offset.zero),
      onPointerCancel: (_) => setState(() => _touchTilt = Offset.zero),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _triggerTap,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idleCtrl, _hopCtrl]),
          builder: (context, _) {
            final breath = math.sin(_idleCtrl.value * math.pi);
            final hop = math.sin(_hopCtrl.value * math.pi);
            final liftY = -breath * 3.5 - hop * 15.0;
            final tiltZ = widget.isThinking
                ? -0.065
                : (widget.isHappy
                    ? math.sin(_hopCtrl.value * 2 * math.pi) * 0.055 +
                        (breath - 0.5) * 0.022
                    : (breath - 0.5) * 0.024);
            final scaleX = 1.0 + breath * 0.014 - hop * 0.038;
            final scaleY = 1.0 + breath * 0.022 + hop * 0.058;
            final rotY = -_touchTilt.dx * 0.16;
            final rotX = _touchTilt.dy * 0.10;
            final sway = (breath - 0.5) * 0.25 + hop * 0.45;

            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateX(rotX)
              ..rotateY(rotY)
              ..rotateZ(tiltZ)
              ..scale(scaleX, scaleY, 1.0);

            return SizedBox(
              width: widget.width,
              height: widget.height,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: -2,
                    child: _GroundedContactShadow(
                      width: widget.width,
                      liftPx: liftY,
                    ),
                  ),
                  if (widget.isHappy)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFFEF08A)
                                    .withValues(alpha: 0.44 + breath * 0.14),
                                const Color(0xFF4ADE80).withValues(alpha: 0.14),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Transform.translate(
                    offset: Offset(0, liftY),
                    child: Transform(
                      alignment: Alignment.bottomCenter,
                      transform: transform,
                      child: widget.builder(
                        context,
                        breath,
                        hop,
                        sway,
                        _idleCtrl.value,
                      ),
                    ),
                  ),
                  if (_hopCtrl.value > 0.02 && _hopCtrl.value < 0.98)
                    Positioned.fill(
                      child: _TapSparkleBurst(
                        progress: _hopCtrl.value,
                        size: widget.width,
                      ),
                    ),
                  if (widget.isThinking)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFBAE6FD),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '?',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0284C7),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Explorer Fox Mascot (`Trixie`) preserving the realistic 3D `fox_explorer.png`
/// render with grounded shadow, 3D interactive touch tilt, hop sparkles, and
/// precision-calibrated 3D outfits.
class ExplorerFoxAvatar extends StatelessWidget {
  final double width;
  final double height;
  final bool isHappy;
  final bool isThinking;
  final String? equippedHat; // null, 'safari', 'wizard', 'crown'
  final String? equippedGlasses; // null, 'cool'
  final String? equippedCape; // null, 'hero', 'wings'
  final String? equippedBoots; // null, 'rainbow_boots'
  final String? equippedBadge; // null, 'star'
  final VoidCallback? onTap;

  const ExplorerFoxAvatar({
    super.key,
    this.width = 140,
    this.height = 160,
    this.isHappy = false,
    this.isThinking = false,
    this.equippedHat,
    this.equippedGlasses,
    this.equippedCape,
    this.equippedBoots,
    this.equippedBadge,
    this.onTap,
  });

  static const _hatWizard =
      _OutfitAnchor(leftFrac: 0.30, topFrac: -0.085, widthFrac: 0.56, angle: 0.12);
  static const _hatCrown =
      _OutfitAnchor(leftFrac: 0.35, topFrac: -0.032, widthFrac: 0.44, angle: 0.115);
  static const _hatSafariPin =
      _OutfitAnchor(leftFrac: 0.65, topFrac: 0.155, widthFrac: 0.145, angle: 0.32);
  static const _glassesCool =
      _OutfitAnchor(leftFrac: 0.245, topFrac: 0.326, widthFrac: 0.585, angle: 0.105);
  static const _capeHero =
      _OutfitAnchor(leftFrac: -0.02, topFrac: 0.495, widthFrac: 1.04);
  static const _capeWings =
      _OutfitAnchor(leftFrac: -0.18, topFrac: 0.42, widthFrac: 1.36);
  static const _badgeStar =
      _OutfitAnchor(leftFrac: 0.385, topFrac: 0.525, widthFrac: 0.175);
  static const _bootLeft =
      _OutfitAnchor(leftFrac: 0.175, topFrac: 0.872, widthFrac: 0.275);
  static const _bootRight =
      _OutfitAnchor(leftFrac: 0.580, topFrac: 0.872, widthFrac: 0.285);

  @override
  Widget build(BuildContext context) {
    const double imgAspect = 573.0 / 1011.0;
    double bodyW = height * imgAspect;
    double bodyH = height;
    if (bodyW > width) {
      bodyW = width;
      bodyH = bodyW / imgAspect;
    }

    final reactKey =
        '${equippedHat}_${equippedGlasses}_${equippedCape}_${equippedBoots}_$equippedBadge';

    return _InteractiveCharacterRig(
      width: width,
      height: height,
      isHappy: isHappy,
      isThinking: isThinking,
      reactTriggerKey: reactKey,
      onTap: onTap,
      builder: (context, breath, hop, sway, shimmerPhase) {
        return SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: bodyW,
              height: bodyH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (equippedCape == 'hero' || equippedCape == 'fox_emerald_cape')
                    _capeHero.buildPositioned(
                      bodyW,
                      bodyH,
                      equippedCape!,
                      swayRadians: sway,
                    )
                  else if (equippedCape == 'wings')
                    _capeWings.buildPositioned(
                      bodyW,
                      bodyH,
                      'wings',
                      swayRadians: sway,
                    ),

                  Positioned.fill(
                    child: Image.asset(
                      'assets/kids_v2/fox_explorer.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => AnimatedFoxMascot(
                        width: bodyW,
                        height: bodyH,
                        isHappy: isHappy,
                        isThinking: isThinking,
                      ),
                    ),
                  ),

                  if (equippedHat == 'wizard')
                    _hatWizard.buildPositioned(bodyW, bodyH, 'wizard')
                  else if (equippedHat == 'crown' || equippedHat == 'fox_acorn_crown')
                    _hatCrown.buildPositioned(bodyW, bodyH, equippedHat!)
                  else if (equippedHat == 'safari' || equippedHat == 'fox_leaf_cap')
                    _hatSafariPin.buildPositioned(
                      bodyW,
                      bodyH,
                      equippedHat == 'fox_leaf_cap' ? 'fox_compass_badge' : 'star',
                    ),

                  if (equippedGlasses == 'cool' || equippedGlasses == 'fox_sun_specs')
                    _glassesCool.buildPositioned(
                      bodyW,
                      bodyH,
                      equippedGlasses!,
                      shimmerPhase: shimmerPhase,
                    ),

                  if (equippedBadge == 'star' || equippedBadge == 'fox_compass_badge')
                    _badgeStar.buildPositioned(bodyW, bodyH, equippedBadge!),

                  if (equippedBoots == 'rainbow_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'boot_right'),
                  ] else if (equippedBoots == 'fox_swift_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'fox_boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'fox_boot_right'),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Interactive Animated Explorer Lion Cub (`Leo`) keeping his realistic 3D
/// `lion_base.png` / `lion_explorer.png` renders with calibrated 3D accessories.
class ExplorerLionAvatar extends StatelessWidget {
  final double width;
  final double height;
  final bool isHappy;
  final bool isThinking;
  final String? equippedHat; // null, 'safari', 'wizard', 'crown'
  final String? equippedGlasses; // null, 'cool'
  final String? equippedCape; // null, 'hero', 'wings'
  final String? equippedBoots; // null, 'rainbow_boots'
  final String? equippedBadge; // null, 'star'
  final VoidCallback? onTap;

  const ExplorerLionAvatar({
    super.key,
    this.width = 160,
    this.height = 230,
    this.isHappy = false,
    this.isThinking = false,
    this.equippedHat,
    this.equippedGlasses,
    this.equippedCape,
    this.equippedBoots,
    this.equippedBadge,
    this.onTap,
  });

  static const _hatWizard =
      _OutfitAnchor(leftFrac: 0.21, topFrac: -0.095, widthFrac: 0.66, angle: 0.11);
  static const _hatCrown =
      _OutfitAnchor(leftFrac: 0.28, topFrac: -0.048, widthFrac: 0.48, angle: 0.11);
  static const _glassesCool =
      _OutfitAnchor(leftFrac: 0.225, topFrac: 0.256, widthFrac: 0.56, angle: 0.125);
  static const _capeHero =
      _OutfitAnchor(leftFrac: -0.03, topFrac: 0.435, widthFrac: 1.06);
  static const _capeWings =
      _OutfitAnchor(leftFrac: -0.17, topFrac: 0.38, widthFrac: 1.34);
  static const _badgeStar =
      _OutfitAnchor(leftFrac: 0.42, topFrac: 0.615, widthFrac: 0.17);
  static const _bootLeft =
      _OutfitAnchor(leftFrac: 0.130, topFrac: 0.862, widthFrac: 0.31);
  static const _bootRight =
      _OutfitAnchor(leftFrac: 0.565, topFrac: 0.865, widthFrac: 0.31);

  @override
  Widget build(BuildContext context) {
    final isSafariMode =
        equippedHat == 'safari' || equippedHat == 'lion_safari_hat';
    final lionAsset = isSafariMode
        ? 'assets/kids_v2/lion_explorer.png'
        : 'assets/kids_v2/lion_base.png';

    const double imgAspect = 0.655;
    double bodyW = height * imgAspect;
    double bodyH = height;
    if (bodyW > width) {
      bodyW = width;
      bodyH = bodyW / imgAspect;
    }

    final reactKey =
        '${equippedHat}_${equippedGlasses}_${equippedCape}_${equippedBoots}_$equippedBadge';

    return _InteractiveCharacterRig(
      width: width,
      height: height,
      isHappy: isHappy,
      isThinking: isThinking,
      reactTriggerKey: reactKey,
      onTap: onTap,
      builder: (context, breath, hop, sway, shimmerPhase) {
        return SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: bodyW,
              height: bodyH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (equippedCape == 'hero' || equippedCape == 'lion_scarlet_cape')
                    _capeHero.buildPositioned(
                      bodyW,
                      bodyH,
                      equippedCape!,
                      swayRadians: sway,
                    )
                  else if (equippedCape == 'wings')
                    _capeWings.buildPositioned(
                      bodyW,
                      bodyH,
                      'wings',
                      swayRadians: sway,
                    ),

                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: Image.asset(
                        lionAsset,
                        key: ValueKey(lionAsset),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  if (equippedHat == 'wizard')
                    _hatWizard.buildPositioned(bodyW, bodyH, 'wizard')
                  else if (equippedHat == 'crown' || equippedHat == 'lion_royal_crown')
                    _hatCrown.buildPositioned(bodyW, bodyH, equippedHat!),

                  if (equippedGlasses == 'cool' || equippedGlasses == 'lion_amber_shades')
                    _glassesCool.buildPositioned(
                      bodyW,
                      bodyH,
                      equippedGlasses!,
                      shimmerPhase: shimmerPhase,
                    ),

                  if (equippedBadge == 'star' || equippedBadge == 'lion_roar_badge')
                    _badgeStar.buildPositioned(bodyW, bodyH, equippedBadge!),

                  if (equippedBoots == 'rainbow_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'boot_right'),
                  ] else if (equippedBoots == 'lion_trail_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'lion_boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'lion_boot_right'),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Interactive Animated Pink/Red Rive Monster Avatar (`Bloop`) preserving
/// `cute_red_monster.riv` (`idle`/`giggle`) with rigged 3D outfits locked to
/// the character transform and grounded contact shadow.
class ExplorerMonsterAvatar extends StatefulWidget {
  final double width;
  final double height;
  final bool isHappy;
  final bool isThinking;
  final String? equippedHat; // null, 'safari', 'wizard', 'crown'
  final String? equippedGlasses; // null, 'cool'
  final String? equippedCape; // null, 'hero', 'wings'
  final String? equippedBoots; // null, 'rainbow_boots'
  final String? equippedBadge; // null, 'star'
  final VoidCallback? onTap;

  const ExplorerMonsterAvatar({
    super.key,
    this.width = 175,
    this.height = 205,
    this.isHappy = false,
    this.isThinking = false,
    this.equippedHat,
    this.equippedGlasses,
    this.equippedCape,
    this.equippedBoots,
    this.equippedBadge,
    this.onTap,
  });

  @override
  State<ExplorerMonsterAvatar> createState() => _ExplorerMonsterAvatarState();
}

class _ExplorerMonsterAvatarState extends State<ExplorerMonsterAvatar> {
  final RiveMascotController _riveController = RiveMascotController();
  bool _isExcited = false;

  static const _hatSafari =
      _OutfitAnchor(leftFrac: 0.28, topFrac: 0.145, widthFrac: 0.44);
  static const _hatWizard =
      _OutfitAnchor(leftFrac: 0.24, topFrac: 0.045, widthFrac: 0.52);
  static const _hatCrown =
      _OutfitAnchor(leftFrac: 0.30, topFrac: 0.085, widthFrac: 0.40);
  static const _glassesCool =
      _OutfitAnchor(leftFrac: 0.30, topFrac: 0.395, widthFrac: 0.40);
  static const _capeHero =
      _OutfitAnchor(leftFrac: 0.18, topFrac: 0.52, widthFrac: 0.64);
  static const _capeWings =
      _OutfitAnchor(leftFrac: 0.08, topFrac: 0.45, widthFrac: 0.84);
  static const _badgeStar =
      _OutfitAnchor(leftFrac: 0.43, topFrac: 0.61, widthFrac: 0.14);
  static const _bootLeft =
      _OutfitAnchor(leftFrac: 0.30, topFrac: 0.805, widthFrac: 0.18);
  static const _bootRight =
      _OutfitAnchor(leftFrac: 0.52, topFrac: 0.805, widthFrac: 0.18);

  void _triggerGiggle() {
    _riveController.fireReaction();
    if (mounted) setState(() => _isExcited = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _isExcited = false);
    });
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    const double monsterAspect = 500.0 / 559.0;
    double bodyW = widget.height * monsterAspect;
    double bodyH = widget.height;
    if (bodyW > widget.width) {
      bodyW = widget.width;
      bodyH = bodyW / monsterAspect;
    }

    final reactKey =
        '${widget.equippedHat}_${widget.equippedGlasses}_${widget.equippedCape}_${widget.equippedBoots}_${widget.equippedBadge}';

    return _InteractiveCharacterRig(
      width: widget.width,
      height: widget.height,
      isHappy: widget.isHappy || _isExcited,
      isThinking: widget.isThinking,
      reactTriggerKey: reactKey,
      onTap: _triggerGiggle,
      builder: (context, breath, hop, sway, shimmerPhase) {
        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: SizedBox(
              width: bodyW,
              height: bodyH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (widget.equippedCape == 'hero')
                    _capeHero.buildPositioned(
                      bodyW,
                      bodyH,
                      'hero',
                      swayRadians: sway,
                    )
                  else if (widget.equippedCape == 'wings' || widget.equippedCape == 'monster_jet_wings')
                    _capeWings.buildPositioned(
                      bodyW,
                      bodyH,
                      widget.equippedCape!,
                      swayRadians: sway,
                    ),

                  Positioned.fill(
                    child: RiveMascotWidget.cuteRedMonster(
                      width: bodyW,
                      height: bodyH,
                      isHappy: widget.isHappy || _isExcited,
                      showStageBackdrop: false,
                      controller: _riveController,
                    ),
                  ),

                  if (widget.equippedHat == 'safari' || widget.equippedHat == 'monster_bolt_cap')
                    _hatSafari.buildPositioned(bodyW, bodyH, widget.equippedHat!)
                  else if (widget.equippedHat == 'wizard' || widget.equippedHat == 'monster_galaxy_helm')
                    _hatWizard.buildPositioned(bodyW, bodyH, widget.equippedHat!)
                  else if (widget.equippedHat == 'crown')
                    _hatCrown.buildPositioned(bodyW, bodyH, 'crown'),

                  if (widget.equippedGlasses == 'cool' || widget.equippedGlasses == 'monster_cyber_visor')
                    _glassesCool.buildPositioned(
                      bodyW,
                      bodyH,
                      widget.equippedGlasses!,
                      shimmerPhase: shimmerPhase,
                    ),

                  if (widget.equippedBadge == 'star' || widget.equippedBadge == 'monster_orb_badge')
                    _badgeStar.buildPositioned(bodyW, bodyH, widget.equippedBadge!),

                  if (widget.equippedBoots == 'rainbow_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'boot_right'),
                  ] else if (widget.equippedBoots == 'monster_comet_boots') ...[
                    _bootLeft.buildPositioned(bodyW, bodyH, 'monster_boot_left'),
                    _bootRight.buildPositioned(bodyW, bodyH, 'monster_boot_right'),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Renders whichever Explorer buddy (`lion`, `fox`, or `monster`), outfits,
/// and custom name (`Trixie`, `Leo`, `Bloop`, or custom) the user saved in
/// `My Explorer`, reacting live to `KidsStateManager.instance.revision`.
class ActiveExplorerAvatar extends StatelessWidget {
  final double width;
  final double height;
  final bool isHappy;
  final bool isThinking;
  final bool showNameBadge;
  final VoidCallback? onTap;

  const ActiveExplorerAvatar({
    super.key,
    this.width = 88,
    this.height = 128,
    this.isHappy = true,
    this.isThinking = false,
    this.showNameBadge = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: KidsStateManager.instance.revision,
      builder: (context, _, __) {
        final state = KidsStateManager.instance;
        final buddy = state.getSelectedBuddy();
        final outfits = state.getEquippedOutfits();
        final name = state.getBuddyName(buddy);

        final Widget avatar = switch (buddy) {
          'lion' => ExplorerLionAvatar(
              key: const ValueKey('active_explorer_lion'),
              width: width,
              height: height,
              isHappy: isHappy,
              isThinking: isThinking,
              equippedHat: outfits['hat'],
              equippedGlasses: outfits['glasses'],
              equippedCape: outfits['cape'],
              equippedBoots: outfits['boots'],
              equippedBadge: outfits['badge'],
              onTap: onTap,
            ),
          'monster' => ExplorerMonsterAvatar(
              key: const ValueKey('active_explorer_monster'),
              width: width,
              height: height,
              isHappy: isHappy,
              isThinking: isThinking,
              equippedHat: outfits['hat'],
              equippedGlasses: outfits['glasses'],
              equippedCape: outfits['cape'],
              equippedBoots: outfits['boots'],
              equippedBadge: outfits['badge'],
              onTap: onTap,
            ),
          _ => ExplorerFoxAvatar(
              key: const ValueKey('active_explorer_fox'),
              width: width,
              height: height,
              isHappy: isHappy,
              isThinking: isThinking,
              equippedHat: outfits['hat'],
              equippedGlasses: outfits['glasses'],
              equippedCape: outfits['cape'],
              equippedBoots: outfits['boots'],
              equippedBadge: outfits['badge'],
              onTap: onTap,
            ),
        };

        if (!showNameBadge) return avatar;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            avatar,
            const SizedBox(height: 2),
            Container(
              constraints: BoxConstraints(maxWidth: width + 18),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    offset: Offset(0, 1.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  maxLines: 1,
                  style: GoogleFonts.fredoka(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4A2810),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Crisp 2D playful portrait pose badge for Floating Glass Coach overlays,
/// Thought Bubbles, Mistake Explanations, and Child Progress Journal —
/// zero heavy 3D/Rive surface required.
class BuddyPortraitBadge extends StatelessWidget {
  final String? buddyId;
  final double size;
  final Color borderColor;
  final bool cheerfulGlow;

  const BuddyPortraitBadge({
    super.key,
    this.buddyId,
    this.size = 56,
    this.borderColor = Colors.white,
    this.cheerfulGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBuddy = buddyId ?? KidsStateManager.instance.getSelectedBuddy();
    final (Color bgTop, Color bgBottom, String? asset, String emoji) =
        switch (resolvedBuddy) {
      'lion' => (
          const Color(0xFFFEF08A),
          const Color(0xFFF59E0B),
          'assets/kids_v2/lion_base.png',
          '🦁',
        ),
      'monster' => (
          const Color(0xFFFBCFE8),
          const Color(0xFFEC4899),
          null,
          '👾',
        ),
      _ => (
          const Color(0xFFBAE6FD),
          const Color(0xFF38BDF8),
          'assets/kids_v2/fox_explorer.png',
          '🦊',
        ),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgTop, bgBottom],
        ),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: cheerfulGlow
            ? [
                BoxShadow(
                  color: bgBottom.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: asset == null
          ? Center(
              child: CustomPaint(
                size: Size(size * 0.78, size * 0.78),
                painter: _MiniMonsterPortraitPainter(),
              ),
            )
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => Center(
                child: Text(
                  emoji,
                  style: TextStyle(fontSize: size * 0.56),
                ),
              ),
            ),
    );
  }
}

class _MiniMonsterPortraitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.5, h * 0.54);
    // Cute purple/coral monster body
    canvas.drawCircle(
      c,
      w * 0.42,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFF8FAB), Color(0xFFF43F5E), Color(0xFFBE123C)],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.42)),
    );
    // Twin horns
    for (final x in [w * 0.30, w * 0.70]) {
      canvas.drawCircle(Offset(x, h * 0.16), w * 0.085, Paint()..color = const Color(0xFFFDE047));
    }
    // Cheerful eyes
    for (final x in [w * 0.36, w * 0.64]) {
      canvas.drawCircle(Offset(x, h * 0.46), w * 0.11, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x + w * 0.015, h * 0.47), w * 0.055, Paint()..color = const Color(0xFF1E293B));
      canvas.drawCircle(Offset(x + w * 0.03, h * 0.44), w * 0.022, Paint()..color = Colors.white);
    }
    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.64), width: w * 0.36, height: h * 0.22),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.065
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
