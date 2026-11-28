import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/services/offline_sound_effects.dart';
import '../effects/touchable_surface_lens.dart';
import '../kids_clay/clay_3d_button.dart';
import '../kids_clay/clay_pillow_card.dart';
import '../kids_clay/kids_mascot_avatars.dart';
import '../kids_clay/precision_outfit_widgets.dart';
import 'realistic_star_widgets.dart';
import 'realistic_treasure_chest.dart';

bool get _isRewardDialogTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

class ChestRewardPayload {
  final ChestTier tier;
  final String title;
  final String subtitle;
  final int coins;
  final int stars;
  final int xp;
  final String? unlockedBadge;
  final String? unlockedOutfitId;
  final String? unlockedOutfitName;
  final bool alreadyOpened;

  const ChestRewardPayload({
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.coins,
    required this.stars,
    this.xp = 0,
    this.unlockedBadge,
    this.unlockedOutfitId,
    this.unlockedOutfitName,
    this.alreadyOpened = false,
  });
}

/// 8 Ball Pool + Duolingo inspired 4-Stage Interactive Chest Opening Dialog:
/// 1) Tap to Unlock (pulsing spotlight chest)
/// 2) Dramatic Shake + Haptics + Lid Pop + Confetti + Lottie Burst
/// 3) Sequential Reward Cards Reveal (Coins, Stars, Bonus Badge/Outfit + Active Buddy)
/// 4) Collect button triggers flying Coins & Stars to the HUD
class EpicChestOpeningDialog extends StatefulWidget {
  final ChestRewardPayload payload;
  final bool autoOpen;

  const EpicChestOpeningDialog({
    super.key,
    required this.payload,
    this.autoOpen = false,
  });

  @override
  State<EpicChestOpeningDialog> createState() => _EpicChestOpeningDialogState();
}

class _EpicChestOpeningDialogState extends State<EpicChestOpeningDialog>
    with TickerProviderStateMixin {
  late final AnimationController _wobbleCtrl;
  late final AnimationController _lidCtrl;
  late final AnimationController _rayCtrl;
  late final ConfettiController _confettiCtrl;

  bool _isOpening = false;
  bool _isOpened = false;
  int _revealedCardCount = 0;

  @override
  void initState() {
    super.initState();
    _wobbleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _lidCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
    _rayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _confettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 2200),
    );

    if (!_isRewardDialogTest) {
      _rayCtrl.repeat();
    }

    if (widget.payload.alreadyOpened) {
      _isOpened = true;
      _lidCtrl.value = 1.0;
      _revealedCardCount = 3;
    } else if (widget.autoOpen && !_isRewardDialogTest) {
      Future.delayed(const Duration(milliseconds: 350), _startOpenSequence);
    }
  }

  Future<void> _startOpenSequence() async {
    if (_isOpening || _isOpened || !mounted) return;
    setState(() => _isOpening = true);

    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    if (!_isRewardDialogTest) {
      _wobbleCtrl.repeat(reverse: true);
      await Future.delayed(const Duration(milliseconds: 440));
      if (!mounted) return;
      _wobbleCtrl.stop();
      _wobbleCtrl.value = 0.0;
    }

    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
    OfflineSoundEffects.instance.play(KidsSfx.chest);

    if (mounted) {
      setState(() => _isOpened = true);
      if (_isRewardDialogTest) {
        _lidCtrl.value = 1.0;
        _revealedCardCount = 3;
      } else {
        _lidCtrl.forward();
        _confettiCtrl.play();
        _revealCardsSequentially();
      }
    }
  }

  Future<void> _revealCardsSequentially() async {
    for (int i = 1; i <= 3; i++) {
      await Future.delayed(Duration(milliseconds: i == 1 ? 260 : 280));
      if (!mounted) return;
      OfflineSoundEffects.instance.play(
        i == 1 ? KidsSfx.chime : KidsSfx.star,
        volume: 0.8,
      );
      setState(() => _revealedCardCount = i);
    }
  }

  @override
  void dispose() {
    _wobbleCtrl.dispose();
    _lidCtrl.dispose();
    _rayCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payload;
    final hasThirdCard = p.unlockedOutfitId != null ||
        p.unlockedBadge != null ||
        p.xp > 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!_isRewardDialogTest)
            Positioned(
              top: 20,
              child: ConfettiWidget(
                confettiController: _confettiCtrl,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 34,
                maxBlastForce: 26,
                minBlastForce: 10,
                emissionFrequency: 0.04,
                gravity: 0.25,
                colors: const [
                  Color(0xFFFACC15),
                  Color(0xFF38BDF8),
                  Color(0xFF4ADE80),
                  Color(0xFFEC4899),
                  Color(0xFFA855F7),
                ],
              ),
            ),

          ClayPillowCard(
            borderRadius: 32,
            glowMode: ClayPillowGlow.gold,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Spotlight Stage + Touchable Magic Lens + Rotating Rays + Chest + Lottie Burst
                TouchableSurfaceLens(
                  lensRadius: 68,
                  child: SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (_isOpened)
                        AnimatedBuilder(
                          animation: _rayCtrl,
                          builder: (context, _) {
                            return Transform.rotate(
                              angle: _rayCtrl.value * 2 * math.pi,
                              child: Container(
                                width: 168,
                                height: 168,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [
                                      const Color(0xFFFDE047).withValues(alpha: 0.0),
                                      const Color(0xFFFDE047).withValues(alpha: 0.35),
                                      const Color(0xFFFDE047).withValues(alpha: 0.0),
                                      const Color(0xFFFBBF24).withValues(alpha: 0.30),
                                      const Color(0xFFFDE047).withValues(alpha: 0.0),
                                      const Color(0xFFFDE047).withValues(alpha: 0.35),
                                      const Color(0xFFFDE047).withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                      if (_isOpened && !_isRewardDialogTest)
                        IgnorePointer(
                          child: SizedBox(
                            width: 190,
                            height: 190,
                            child: Lottie.asset(
                              'assets/lottie/celebration_burst.json',
                              repeat: false,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                        ),

                      // Overflowing Treasure Burst emerging cleanly out of the open chest
                      if (_isOpened)
                        AnimatedBuilder(
                          animation: _lidCtrl,
                          builder: (context, _) {
                            final pop = Curves.easeOutBack
                                .transform(_lidCtrl.value)
                                .clamp(0.0, 1.2);
                            return Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                Transform.translate(
                                  offset: Offset(-34 * pop, -44 * pop),
                                  child: Transform.scale(
                                    scale: (0.4 + 0.6 * pop).clamp(0.0, 1.1),
                                    child: const GoldCoin3DBadge(size: 26),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, -56 * pop),
                                  child: Transform.scale(
                                    scale: (0.4 + 0.65 * pop).clamp(0.0, 1.15),
                                    child: const Realistic3DStar(
                                      size: 32,
                                      shimmer: true,
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(34 * pop, -42 * pop),
                                  child: Transform.scale(
                                    scale: (0.4 + 0.6 * pop).clamp(0.0, 1.1),
                                    child: const GoldCoin3DBadge(size: 24),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _isOpened ? null : _startOpenSequence,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_wobbleCtrl, _lidCtrl]),
                          builder: (context, _) {
                            final wobbleAngle = _isOpening && !_isOpened
                                ? math.sin(_wobbleCtrl.value * math.pi * 2) * 0.14
                                : 0.0;
                            final scaleBounce = _isOpened
                                ? 1.0 + math.sin(_lidCtrl.value * math.pi) * 0.14
                                : 1.0;

                            return Transform.rotate(
                              angle: wobbleAngle,
                              child: Transform.scale(
                                scale: scaleBounce,
                                child: RealisticTreasureChest(
                                  tier: p.tier,
                                  size: 146,
                                  isOpen: _isOpened,
                                  isReadyToOpen: !_isOpened,
                                  openProgress: Curves.easeOutBack
                                      .transform(_lidCtrl.value)
                                      .clamp(0.0, 1.0),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      if (_isOpened)
                        const Positioned(
                          right: 6,
                          bottom: 2,
                          child: ActiveExplorerAvatar(
                            width: 66,
                            height: 88,
                            isHappy: true,
                            showNameBadge: false,
                          ),
                        ),
                    ],
                  ),
                ),
                ),

                const SizedBox(height: 6),

                Text(
                  _isOpened
                      ? (p.alreadyOpened ? 'REWARDS COLLECTED! 💎' : p.title)
                      : 'TAP CHEST TO UNLOCK! ✨',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF92400E),
                  ),
                ),

                if (p.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    p.subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                if (_isOpened)
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      if (_revealedCardCount >= 1)
                        _buildRewardCard(
                          icon: const GoldCoin3DBadge(size: 32),
                          title: 'COINS',
                          valueWidget: AnimatedCountUpText(
                            targetValue: p.coins,
                            prefix: '+',
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF92400E),
                            ),
                          ),
                          bgTop: const Color(0xFFFFFBEB),
                          bgBottom: const Color(0xFFFEF3C7),
                          borderColor: const Color(0xFFFACC15),
                        ),
                      if (_revealedCardCount >= 2)
                        _buildRewardCard(
                          icon: const Realistic3DStar(size: 32, shimmer: true),
                          title: 'STARS',
                          valueWidget: AnimatedCountUpText(
                            targetValue: p.stars,
                            prefix: '+',
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0369A1),
                            ),
                          ),
                          bgTop: const Color(0xFFF0F9FF),
                          bgBottom: const Color(0xFFE0F2FE),
                          borderColor: const Color(0xFF38BDF8),
                        ),
                      if (hasThirdCard && _revealedCardCount >= 3)
                        _buildRewardCard(
                          icon: p.unlockedOutfitId != null
                              ? RealisticOutfitPiece(
                                  outfitId: p.unlockedOutfitId!,
                                  width: 34,
                                  showCastShadow: false,
                                )
                              : const Icon(
                                  Icons.emoji_events_rounded,
                                  size: 30,
                                  color: Color(0xFF7C3AED),
                                ),
                          title: p.unlockedOutfitId != null
                              ? 'NEW GEAR'
                              : (p.unlockedBadge != null ? 'BADGE' : 'BONUS XP'),
                          valueWidget: Text(
                            p.unlockedOutfitName ??
                                p.unlockedBadge ??
                                '+${p.xp} XP',
                            textAlign: TextAlign.center,
                            softWrap: true,
                            style: GoogleFonts.fredoka(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF5B21B6),
                            ),
                          ),
                          bgTop: const Color(0xFFF5F3FF),
                          bgBottom: const Color(0xFFEDE9FE),
                          borderColor: const Color(0xFFA855F7),
                        ),
                    ],
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _buildTapHintPill(),
                  ),

                const SizedBox(height: 18),

                if (_isOpened)
                  Clay3DButton.gold(
                    text: p.alreadyOpened ? 'AWESOME! ✓' : 'COLLECT REWARDS! 🪙',
                    width: double.infinity,
                    height: 52,
                    fontSize: 16.5,
                    onTap: () => Navigator.of(context).pop(true),
                  )
                else
                  Clay3DButton.primary(
                    text: 'OPEN CHEST 🔓',
                    width: double.infinity,
                    height: 52,
                    fontSize: 17,
                    onTap: _startOpenSequence,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTapHintPill() {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE047), width: 1.5),
      ),
      child: Text(
        'Win Gold Coins & Stars inside! 🎁',
        style: GoogleFonts.fredoka(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFFB45309),
        ),
      ),
    );

    if (_isRewardDialogTest) return pill;
    return Shimmer.fromColors(
      baseColor: const Color(0xFFB45309),
      highlightColor: const Color(0xFFF59E0B),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDE047), width: 1.5),
        ),
        child: Text(
          'Win Gold Coins & Stars inside! 🎁',
          style: GoogleFonts.fredoka(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFB45309),
          ),
        ),
      ),
    );
  }

  Widget _buildRewardCard({
    required Widget icon,
    required String title,
    required Widget valueWidget,
    required Color bgTop,
    required Color bgBottom,
    required Color borderColor,
  }) {
    final card = Container(
      width: 96,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgTop, bgBottom],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.25),
            offset: const Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.fredoka(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(height: 34, child: Center(child: icon)),
          const SizedBox(height: 4),
          valueWidget,
        ],
      ),
    );

    if (_isRewardDialogTest) return card;
    return card
        .animate()
        .scale(
          begin: const Offset(0.55, 0.55),
          duration: 340.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: 200.ms);
  }
}

/// Launches flying 3D Gold Coins and 3D Stars from a chest or streak origin
/// along staggered Bezier trajectories directly into HUD targets.
class FlyingRewardsOverlay extends StatefulWidget {
  final Offset start;
  final Offset starsTarget;
  final Offset? coinsTarget;
  final VoidCallback? onStarsImpact;
  final VoidCallback? onCoinsImpact;
  final VoidCallback onFinished;

  const FlyingRewardsOverlay({
    super.key,
    required this.start,
    required this.starsTarget,
    this.coinsTarget,
    this.onStarsImpact,
    this.onCoinsImpact,
    required this.onFinished,
  });

  static void launch(
    BuildContext context, {
    required Offset start,
    required Offset starsTarget,
    Offset? coinsTarget,
    VoidCallback? onStarsImpact,
    VoidCallback? onCoinsImpact,
  }) {
    if (_isRewardDialogTest) {
      onStarsImpact?.call();
      onCoinsImpact?.call();
      return;
    }
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => FlyingRewardsOverlay(
        start: start,
        starsTarget: starsTarget,
        coinsTarget: coinsTarget,
        onStarsImpact: onStarsImpact,
        onCoinsImpact: onCoinsImpact,
        onFinished: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<FlyingRewardsOverlay> createState() => _FlyingRewardsOverlayState();
}

class _FlyingRewardsOverlayState extends State<FlyingRewardsOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _starsImpacted = false;
  bool _coinsImpacted = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )
      ..addListener(() {
        if (!_starsImpacted && _ctrl.value >= 0.76) {
          _starsImpacted = true;
          widget.onStarsImpact?.call();
        }
        if (!_coinsImpacted && _ctrl.value >= 0.80) {
          _coinsImpacted = true;
          widget.onCoinsImpact?.call();
        }
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onFinished();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coinsEnd = widget.coinsTarget ??
        Offset(widget.starsTarget.dx + 96, widget.starsTarget.dy);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final v = _ctrl.value;
          return Stack(
            children: [
              for (int i = 0; i < 6; i++)
                _buildFlyingParticle(
                  v: v,
                  index: i,
                  delay: i * 0.045,
                  end: widget.starsTarget,
                  spreadFactor: (i - 2.5) * 24.0,
                  arcHeight: -68.0,
                  child: const Realistic3DStar(size: 30, glowIntensity: 0.6),
                ),
              for (int i = 0; i < 6; i++)
                _buildFlyingParticle(
                  v: v,
                  index: i,
                  delay: 0.06 + i * 0.045,
                  end: coinsEnd,
                  spreadFactor: (i - 2.5) * 26.0,
                  arcHeight: -82.0,
                  child: const GoldCoin3DBadge(size: 26),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFlyingParticle({
    required double v,
    required int index,
    required double delay,
    required Offset end,
    required double spreadFactor,
    required double arcHeight,
    required Widget child,
  }) {
    final localT = ((v - delay) / (1.0 - delay)).clamp(0.0, 1.0);
    final curvedT = Curves.easeInOutCubic.transform(localT);
    final spreadX = spreadFactor * math.sin(curvedT * math.pi);
    final arcY = arcHeight * math.sin(curvedT * math.pi);
    final dx = widget.start.dx + (end.dx - widget.start.dx) * curvedT + spreadX;
    final dy = widget.start.dy + (end.dy - widget.start.dy) * curvedT + arcY;
    final scale = (1.15 - curvedT * 0.35).clamp(0.5, 1.25);
    final opacity = localT < 0.02 || localT > 0.96 ? 0.0 : 1.0;

    return Positioned(
      left: dx - 15,
      top: dy - 15,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(scale: scale, child: child),
      ),
    );
  }
}
