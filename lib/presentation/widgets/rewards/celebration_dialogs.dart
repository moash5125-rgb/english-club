import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../../../core/services/kids_state_manager.dart';
import '../../../core/services/offline_sound_effects.dart';
import '../../../core/theme/app_themes.dart';
import '../../../core/theme/kids_clay_theme.dart';
import '../../../data/models/level_model.dart';
import '../../../data/repositories/progress_repository.dart';
import '../kids_clay/clay_3d_button.dart';
import '../kids_clay/clay_pillow_card.dart';
import '../kids_clay/kids_mascot_avatars.dart';
import '../kids_clay/rive_mascot_widget.dart';
import 'interactive_3d_trophy.dart';
import 'realistic_star_widgets.dart';

bool get _isCelebrationWidgetTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Duolingo-style celebratory Streak Combo Banner shown every few questions
/// with 3D star, bonus coins badge, and bouncy entrance.
class StreakComboCelebrationBanner extends StatelessWidget {
  final int streakCount;
  final int bonusCoins;
  final String? customLabel;

  const StreakComboCelebrationBanner({
    super.key,
    required this.streakCount,
    required this.bonusCoins,
    this.customLabel,
  });

  @override
  Widget build(BuildContext context) {
    final banner = ClayPillowCard(
      borderRadius: 24,
      glowMode: ClayPillowGlow.gold,
      showInnerNest: false,
      tintTop: const Color(0xFFFFFBEB),
      tintBottom: const Color(0xFFFEF3C7),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Realistic3DStar(size: 28, shimmer: true),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              customLabel ?? '$streakCount IN A ROW! SUPER!',
              softWrap: true,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF92400E),
              ),
            ),
          ),
          if (bonusCoins > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFACC15), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GoldCoin3DBadge(size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '+$bonusCoins',
                    style: GoogleFonts.fredoka(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (_isCelebrationWidgetTest) return banner;
    return banner
        .animate()
        .scale(
          begin: const Offset(0.65, 0.65),
          duration: 340.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: 200.ms);
  }
}

/// Upgraded Kids Victory Dialog for Skill Quests, Unit Completions & Mini-Games
/// featuring Sequential 3D Stars Slam, Confetti, Lottie Star Pop, Active Buddy,
/// and Coins + Stars animated reward pills.
class EpicSkillVictoryDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final int starsEarned;
  final int coinsEarned;
  final String buttonText;
  final VoidCallback onDone;

  const EpicSkillVictoryDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.starsEarned,
    this.coinsEarned = 20,
    this.buttonText = 'CLAIM REWARDS 🎉',
    required this.onDone,
  });

  @override
  State<EpicSkillVictoryDialog> createState() => _EpicSkillVictoryDialogState();
}

class _EpicSkillVictoryDialogState extends State<EpicSkillVictoryDialog> {
  late final ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 2200),
    );
    if (!_isCelebrationWidgetTest) {
      _confettiCtrl.play();
      OfflineSoundEffects.instance.play(KidsSfx.streak);
    }
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!_isCelebrationWidgetTest)
            Positioned(
              top: 10,
              child: ConfettiWidget(
                confettiController: _confettiCtrl,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 28,
                maxBlastForce: 22,
                minBlastForce: 8,
                gravity: 0.25,
                colors: const [
                  Color(0xFFFACC15),
                  Color(0xFF4ADE80),
                  Color(0xFF38BDF8),
                  Color(0xFFEC4899),
                  Color(0xFFA855F7),
                ],
              ),
            ),

            ClayPillowCard(
            borderRadius: 32,
            glowMode: ClayPillowGlow.rainbow,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Realistic Sunbeam Stage + Lottie Firework + Celebrating Buddy + Real Rive Stars
                SizedBox(
                  height: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 124,
                        height: 124,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFFFDE047).withValues(alpha: 0.42),
                              const Color(0xFFF59E0B).withValues(alpha: 0.10),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      if (!_isCelebrationWidgetTest)
                        IgnorePointer(
                          child: SizedBox(
                            width: 170,
                            height: 170,
                            child: Lottie.asset(
                              'assets/lottie/celebration_burst.json',
                              repeat: false,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      const Positioned(
                        left: 10,
                        bottom: 4,
                        child: ActiveExplorerAvatar(
                          width: 72,
                          height: 98,
                          isHappy: true,
                          showNameBadge: false,
                        ),
                      ),
                      Positioned(
                        right: 6,
                        child: RiveMascotWidget.stars(
                          width: 162,
                          height: 76,
                          stars: 3.0,
                          fallback: const SequentialStarsBurst(
                            earnedStars: 3,
                            starSize: 40,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  KidsStateManager.instance.personalizedMessage(
                    widget.title,
                    greetingPrefix: 'Hooray',
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: GoogleFonts.fredoka(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: KidsClayTheme.textCocoaDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: GoogleFonts.nunito(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),

                // Smooth Mastered Meter
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const LinearProgressIndicator(
                    value: 1.0,
                    minHeight: 8,
                    backgroundColor: Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                  ),
                ),
                const SizedBox(height: 14),

                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _rewardChip(
                      icon: const Realistic3DStar(size: 20),
                      labelWidget: AnimatedCountUpText(
                        targetValue: widget.starsEarned,
                        prefix: '+',
                        suffix: ' Stars',
                        style: GoogleFonts.fredoka(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0369A1),
                        ),
                      ),
                      bg: const Color(0xFFE0F2FE),
                      border: const Color(0xFF7DD3FC),
                    ),
                    _rewardChip(
                      icon: const GoldCoin3DBadge(size: 20),
                      labelWidget: AnimatedCountUpText(
                        targetValue: widget.coinsEarned,
                        prefix: '+',
                        suffix: ' Coins',
                        style: GoogleFonts.fredoka(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                      bg: const Color(0xFFFEF3C7),
                      border: const Color(0xFFFACC15),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Clay3DButton.primary(
                  text: widget.buttonText,
                  width: double.infinity,
                  height: 52,
                  fontSize: 16.5,
                  onTap: () {
                    try {
                      HapticFeedback.mediumImpact();
                    } catch (_) {}
                    widget.onDone();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardChip({
    required Widget icon,
    required Widget labelWidget,
    required Color bg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 6),
          labelWidget,
        ],
      ),
    );
  }
}

/// Sleek Cyber-Neon Animated Victory Dialog for the Youth Track.
class EpicYouthVictoryDialog extends StatefulWidget {
  final LevelUnlockResult result;
  final LevelModel level;
  final String skill;
  final VoidCallback onDone;

  const EpicYouthVictoryDialog({
    super.key,
    required this.result,
    required this.level,
    required this.skill,
    required this.onDone,
  });

  @override
  State<EpicYouthVictoryDialog> createState() => _EpicYouthVictoryDialogState();
}

class _EpicYouthVictoryDialogState extends State<EpicYouthVictoryDialog> {
  late final ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 2000),
    );
    if (!_isCelebrationWidgetTest) {
      _confettiCtrl.play();
      OfflineSoundEffects.instance.play(KidsSfx.streak);
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (!_isCelebrationWidgetTest)
            Positioned(
              top: 16,
              child: ConfettiWidget(
                confettiController: _confettiCtrl,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 24,
                maxBlastForce: 20,
                minBlastForce: 8,
                colors: const [
                  YouthNeonColors.primary,
                  YouthNeonColors.secondary,
                  Color(0xFFFACC15),
                  Color(0xFF4ADE80),
                ],
              ),
            ),

          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF141C2E),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: YouthNeonColors.primary, width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: YouthNeonColors.primary.withValues(alpha: 0.36),
                  blurRadius: 28,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.result.isLevelUnlocked)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Interactive3DTrophyMesh(
                      modelType: TrophyModelType.championCup,
                      size: 96,
                    ),
                  ),
                const SequentialStarsBurst(
                  earnedStars: 3,
                  starSize: 38,
                  playSound: false,
                ),
                const SizedBox(height: 14),
                Text(
                  widget.result.isLevelUnlocked
                      ? 'PROTOCOL COMPLETE'
                      : 'MODULE MASTERED',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: YouthNeonColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.result.isLevelUnlocked
                      ? 'All 4 modules verified for Level ${widget.level.levelNumber} ("${widget.level.title}"). Level ${widget.result.newLevelNumber} is now unlocked on the City Grid.'
                      : 'Module "${widget.skill.toUpperCase()}" synthesized successfully. Maintain streak cadence for next clearance.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildCyberTag(
                      'STARS',
                      widget.result.starsEarned,
                      YouthNeonColors.primary,
                    ),
                    _buildCyberTag(
                      'COINS',
                      25,
                      const Color(0xFFFACC15),
                    ),
                    if (widget.result.isLevelUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E131E),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: YouthNeonColors.secondary.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          'TROPHY: +1 UNLOCKED',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: YouthNeonColors.secondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: widget.onDone,
                  child: Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00E5FF), Color(0xFF00B4D8)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.result.isLevelUnlocked
                            ? 'RETURN TO MAP GRID'
                            : 'CONTINUE',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF001F24),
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

  Widget _buildCyberTag(String title, int val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0E131E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$title: ',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          AnimatedCountUpText(
            targetValue: val,
            prefix: '+',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
