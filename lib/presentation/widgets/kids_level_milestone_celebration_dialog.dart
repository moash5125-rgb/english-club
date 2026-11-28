import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../../core/services/kids_state_manager.dart';
import '../../core/services/offline_sound_effects.dart';
import '../../core/theme/kids_clay_theme.dart';
import '../../core/widgets/tactile_press.dart';
import '../../data/models/level_model.dart';
import 'kids_clay/clay_3d_button.dart';
import 'kids_clay/kids_mascot_avatars.dart';
import 'kids_clay/rive_mascot_widget.dart';
import 'rewards/realistic_star_widgets.dart';
import 'rewards/realistic_treasure_chest.dart';

bool get _isMilestoneWidgetTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

class KidsLevelMilestoneCelebrationDialog extends StatefulWidget {
  final LevelModel level;
  final int nextLevelNumber;
  final int starsEarned;
  final int coinsEarned;
  final VoidCallback onContinueToNextLevel;
  final VoidCallback onBackToMap;

  const KidsLevelMilestoneCelebrationDialog({
    super.key,
    required this.level,
    required this.nextLevelNumber,
    required this.starsEarned,
    this.coinsEarned = 75,
    required this.onContinueToNextLevel,
    required this.onBackToMap,
  });

  @override
  State<KidsLevelMilestoneCelebrationDialog> createState() =>
      _KidsLevelMilestoneCelebrationDialogState();
}

class _KidsLevelMilestoneCelebrationDialogState
    extends State<KidsLevelMilestoneCelebrationDialog>
    with TickerProviderStateMixin {
  late final AnimationController _badgeController;
  late final Animation<double> _badgeScale;
  late final AnimationController _rotationController;
  late final ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();

    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _badgeScale = CurvedAnimation(
      parent: _badgeController,
      curve: Curves.elasticOut,
    );

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _confettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 2800),
    );

    if (_isMilestoneWidgetTest) {
      _badgeController.value = 1.0;
    } else {
      _badgeController.forward();
      _rotationController.repeat();
      _confettiCtrl.play();
      OfflineSoundEffects.instance.play(KidsSfx.chest);
    }

    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
    // Written celebration & fanfare chime only (zero celebration TTS voiceover).
  }

  @override
  void dispose() {
    _badgeController.dispose();
    _rotationController.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!_isMilestoneWidgetTest)
            Positioned(
              top: 10,
              child: ConfettiWidget(
                confettiController: _confettiCtrl,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 40,
                maxBlastForce: 28,
                minBlastForce: 10,
                gravity: 0.24,
                colors: const [
                  Color(0xFFFACC15),
                  Color(0xFFFF6D00),
                  Color(0xFF4ADE80),
                  Color(0xFF38BDF8),
                  Color(0xFFEC4899),
                  Color(0xFFA855F7),
                ],
              ),
            ),

          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFFBEB),
                ],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: const Color(0xFFFFD54F),
                width: 3.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF9500).withValues(alpha: 0.35),
                  blurRadius: 36,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Rotating Sunburst + Open 3D Rainbow Treasure Chest + Lottie + Active Buddy
                SizedBox(
                  width: 240,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedBuilder(
                        animation: _rotationController,
                        builder: (context, _) {
                          return Transform.rotate(
                            angle: _rotationController.value * 2 * pi,
                            child: Container(
                              width: 142,
                              height: 142,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    const Color(0xFFFFE082).withValues(alpha: 0.0),
                                    const Color(0xFFFFE082).withValues(alpha: 0.65),
                                    const Color(0xFFFFD54F).withValues(alpha: 0.0),
                                    const Color(0xFFFFE082).withValues(alpha: 0.55),
                                    const Color(0xFFFFD54F).withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      if (!_isMilestoneWidgetTest)
                        IgnorePointer(
                          child: SizedBox(
                            width: 180,
                            height: 180,
                            child: Lottie.asset(
                              'assets/lottie/celebration_burst.json',
                              repeat: false,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),

                      ScaleTransition(
                        scale: _badgeScale,
                        child: const RealisticTreasureChest(
                          tier: ChestTier.rainbow,
                          size: 142,
                          isOpen: true,
                          isReadyToOpen: true,
                        ),
                      ),

                      const Positioned(
                        right: 4,
                        bottom: 0,
                        child: ActiveExplorerAvatar(
                          width: 72,
                          height: 98,
                          isHappy: true,
                          showNameBadge: false,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // 2. Real Rive 3-Star Celebration Banner
                RiveMascotWidget.stars(
                  width: 170,
                  height: 68,
                  stars: 3.0,
                  fallback: const SequentialStarsBurst(
                    earnedStars: 3,
                    starSize: 40,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'LEVEL ${widget.level.levelNumber} COMPLETE! 🎉',
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: GoogleFonts.fredoka(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: KidsClayTheme.textCocoaDark,
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  KidsStateManager.instance.personalizedMessage(
                    'You mastered ${widget.level.title}! Level ${widget.nextLevelNumber} is now unlocked!',
                    greetingPrefix: 'Hooray',
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 16),

                // 3. Animated Reward Pills (+Coins, +Stars, +XP)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _pill(
                      icon: const GoldCoin3DBadge(size: 19),
                      value: widget.coinsEarned,
                      suffix: ' Coins',
                      bg: const Color(0xFFFEF3C7),
                      border: const Color(0xFFFACC15),
                      fg: const Color(0xFFB45309),
                    ),
                    _pill(
                      icon: const Realistic3DStar(size: 19),
                      value: widget.starsEarned,
                      suffix: ' Stars',
                      bg: const Color(0xFFE0F2FE),
                      border: const Color(0xFF7DD3FC),
                      fg: const Color(0xFF0369A1),
                    ),
                    _pill(
                      icon: const Icon(
                        Icons.bolt_rounded,
                        size: 18,
                        color: Color(0xFF16A34A),
                      ),
                      value: 30,
                      suffix: ' XP',
                      bg: const Color(0xFFDCFCE7),
                      border: const Color(0xFF86EFAC),
                      fg: const Color(0xFF166534),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                if (widget.nextLevelNumber <= 5)
                  Clay3DButton.primary(
                    text: 'CONTINUE ➔',
                    width: double.infinity,
                    height: 52,
                    fontSize: 17,
                    onTap: () {
                      try {
                        HapticFeedback.mediumImpact();
                      } catch (_) {}
                      widget.onContinueToNextLevel();
                    },
                  ),

                const SizedBox(height: 10),

                TactilePress(
                  onTap: () {
                    try {
                      HapticFeedback.lightImpact();
                    } catch (_) {}
                    widget.onBackToMap();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        'Back to Island Map 🗺️',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill({
    required Widget icon,
    required int value,
    required String suffix,
    required Color bg,
    required Color border,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 5),
          AnimatedCountUpText(
            targetValue: value,
            prefix: '+',
            suffix: suffix,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
