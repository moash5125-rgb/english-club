import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/models/user_progress_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/clay_skeleton_loader.dart';
import '../../../widgets/kids_clay/glass_coach_and_bubbles.dart';
import '../../../widgets/kids_clay/unit_picker_sheet.dart';
import '../../../widgets/kids_level_milestone_celebration_dialog.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';
import '../../../widgets/rewards/chest_reward_dialog.dart';
import '../../../widgets/rewards/interactive_3d_trophy.dart';
import '../../../widgets/rewards/realistic_star_widgets.dart';
import '../../../widgets/rewards/realistic_treasure_chest.dart';
import 'chest_quest_challenge_screen.dart';
import 'kids_bubble_pop_screen.dart';
import 'kids_coloring_game_screen.dart';
import 'kids_exercise_screen.dart';
import 'kids_leo_wardrobe_screen.dart';
import 'kids_matching_game_screen.dart';
import 'kids_phonics_video_screen.dart';
import 'kids_progress_journal_screen.dart';
import 'kids_speaking_quest_screen.dart';
import 'kids_storybook_screen.dart';
import 'kids_word_monster_screen.dart';
import 'letter_tracing_sketch_screen.dart';
import 'parent_hub_screen.dart';
import 'unit_media_theater_screen.dart';

/// Lush 3D Clay Island 8-Unit Adventure Map (matching Reference Image 1)
/// Features:
/// - ZERO white blocking banner at top — opens straight into sky, floating 3D HUD capsules & green terrain
/// - Layered 3D hills, earthen rims, blue river/pond with lily pads & wooden plank bridges, 3D pine/round trees & flowers
/// - 8 Candy 3D Cushion Stepping-Stone Pill Nodes (Units 1..8) with 3 floating gold stars & Rainbow Glow active node
/// - Interactive Rive Fox (`fox_character.riv` 'fox 3' clean artboard) cheering beside the active node
/// - Rainbow 3D Treasure Chests at milestone hills (`duolingo_chest.riv` / `chest_animation.riv`)
/// - Frosted Bottom Tab Bar (`Map | Games | Pets | Rewards`)
class KidsLevelSkillsScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final KidsSavedLocation? autoResumeLocation;

  const KidsLevelSkillsScreen({
    super.key,
    required this.level,
    this.autoResumeLocation,
  });

  @override
  ConsumerState<KidsLevelSkillsScreen> createState() =>
      _KidsLevelSkillsScreenState();
}

class _KidsLevelSkillsScreenState extends ConsumerState<KidsLevelSkillsScreen> {
  List<UserProgressModel> _progressList = [];
  bool _isLoading = true;
  bool _handledAutoResume = false;
  int _bottomTabIndex = 0; // 0 = Map, 1 = Games, 2 = Rewards
  late final List<KidsUnitSpec> _units;
  final ScrollController _mapScrollController = ScrollController();
  final GlobalKey _starsCapsuleKey = GlobalKey();
  final GlobalKey _coinsCapsuleKey = GlobalKey();
  bool _starsPulse = false;
  bool _coinsPulse = false;
  bool _showGlassCoachTip = true;

  @override
  void initState() {
    super.initState();
    _units = KidsUnitsCatalog.getUnitsForLevel(widget.level.levelNumber);
    KidsStateManager.instance.setLastLevel(widget.level.levelNumber);
    _loadProgress();
    if (widget.autoResumeLocation != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _launchSavedLocation(widget.autoResumeLocation!);
      });
    }
  }

  @override
  void dispose() {
    _mapScrollController.dispose();
    super.dispose();
  }

  Future<void> _launchSavedLocation(KidsSavedLocation loc) async {
    if (_handledAutoResume || !mounted) return;
    _handledAutoResume = true;
    Widget target;
    switch (loc.activityType) {
      case 'speaking_quest':
        target = KidsSpeakingQuestScreen(
          level: widget.level,
          initialIndex: loc.itemIndex,
        );
        break;
      case 'letter_tracing':
        target = LetterTracingSketchScreen(
          level: widget.level,
          initialLetterIndex: loc.itemIndex,
        );
        break;
      case 'word_fox':
        target = KidsWordMonsterScreen(
          level: widget.level,
          initialIndex: loc.itemIndex,
        );
        break;
      case 'matching':
        target = KidsMatchingGameScreen(
          level: widget.level,
          initialRound: loc.itemIndex,
        );
        break;
      case 'bubbles':
        target = KidsBubblePopScreen(
          level: widget.level,
          initialIndex: loc.itemIndex,
        );
        break;
      case 'coloring':
        target = KidsColoringGameScreen(
          level: widget.level,
          initialIndex: loc.itemIndex,
        );
        break;
      case 'storybook':
        target = KidsStorybookScreen(
          level: widget.level,
          initialPage: loc.itemIndex,
        );
        break;
      case 'videos':
        target = KidsPhonicsVideoScreen(
          level: widget.level,
          initialGroupIndex: loc.itemIndex,
        );
        break;
      default:
        target = KidsExerciseScreen(
          level: widget.level,
          skill: loc.skill ?? 'listening',
          initialIndex: loc.itemIndex,
        );
        break;
    }

    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => target));
    if (mounted) _loadProgress();
  }

  Future<void> _loadProgress() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    if (user != null) {
      final progressRepo = ref.read(progressRepositoryProvider);
      final list =
          await progressRepo.getLevelProgress(user.id, widget.level.id);
      if (mounted) {
        setState(() {
          _progressList = list;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isSkillCompleted(String skill) {
    return _progressList.any(
      (p) => p.skill.toLowerCase() == skill.toLowerCase() && p.completed,
    );
  }

  int _countCompletedQuests() {
    int c = 0;
    if (_isSkillCompleted('listening')) c++;
    if (_isSkillCompleted('speaking')) c++;
    if (_isSkillCompleted('writing')) c++;
    if (_isSkillCompleted('reading')) c++;
    return c;
  }

  Future<void> _openFullSkill(String skill) async {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    Widget screen;
    if (skill.toLowerCase() == 'writing') {
      screen = LetterTracingSketchScreen(level: widget.level);
    } else if (skill.toLowerCase() == 'speaking') {
      screen = KidsSpeakingQuestScreen(level: widget.level);
    } else {
      screen = KidsExerciseScreen(level: widget.level, skill: skill);
    }

    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    await _loadProgress();
  }

  Future<void> _openMiniGame(Widget gameScreen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => gameScreen));
    await _loadProgress();
  }

  Widget _buildUnitFeaturedGameScreen(KidsUnitSpec unit) {
    switch (unit.featuredGame) {
      case KidsUnitGameKind.wordFox:
        return KidsWordMonsterScreen(
          level: widget.level,
          unit: unit,
          customPuzzles: unit.wordFoxPuzzles,
          unitTitle: 'Unit ${unit.unitNumber}: ${unit.title}',
        );
      case KidsUnitGameKind.matching:
        return KidsMatchingGameScreen(
          level: widget.level,
          unit: unit,
          singleRoundMode: true,
        );
      case KidsUnitGameKind.bubbles:
        return KidsBubblePopScreen(
          level: widget.level,
          unit: unit,
          customChallenges: unit.bubbleChallenges,
          unitTitle: 'Unit ${unit.unitNumber}: ${unit.title}',
        );
      case KidsUnitGameKind.coloring:
        return KidsColoringGameScreen(
          level: widget.level,
          unit: unit,
        );
      case KidsUnitGameKind.videos:
        return KidsPhonicsVideoScreen(
          level: widget.level,
          unit: unit,
        );
      case KidsUnitGameKind.storybook:
        return KidsStorybookScreen(
          level: widget.level,
          unit: unit,
        );
    }
  }

  Future<void> _runGuidedUnitBurst(KidsUnitSpec unit) async {
    final unitLabel = 'Unit ${unit.unitNumber}: ${unit.title}';

    final okListen = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KidsExerciseScreen(
          level: widget.level,
          skill: 'listening',
          sliceStart: unit.listenStart,
          sliceEnd: unit.listenEnd,
          unitTitle: '$unitLabel • Listen',
        ),
      ),
    );
    if (okListen != true || !mounted) {
      await _loadProgress();
      return;
    }

    final okTrace = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LetterTracingSketchScreen(
          level: widget.level,
          sliceStart: unit.traceStart,
          sliceEnd: unit.traceEnd,
          unitTitle: '$unitLabel • Trace',
        ),
      ),
    );
    if (okTrace != true || !mounted) {
      await _loadProgress();
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _buildUnitFeaturedGameScreen(unit)),
    );
    if (!mounted) return;

    final okQuiz = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KidsExerciseScreen(
          level: widget.level,
          skill: 'reading',
          sliceStart: unit.readStart,
          sliceEnd: unit.readEnd,
          unitTitle: '$unitLabel • Quiz',
        ),
      ),
    );
    if (okQuiz != true || !mounted) {
      await _loadProgress();
      return;
    }

    await _markUnitMastered(unit);
  }

  Future<void> _markUnitMastered(KidsUnitSpec unit) async {
    final lvl = widget.level.levelNumber;
    await KidsStateManager.instance.markUnitCompleted(lvl, unit.unitNumber);
    ref.read(sessionProvider.notifier).awardStars(20);
    await KidsStateManager.instance.addExplorerCoins(25);
    await KidsStateManager.instance.addStarsToChestPool(20);

    final completedUnits = KidsStateManager.instance.getCompletedUnitsCount(lvl);

    if (completedUnits >= 8 && mounted) {
      final session = ref.read(sessionProvider);
      final userId = session.user?.id ?? 'guest';
      try {
        final progressRepo = ref.read(progressRepositoryProvider);
        late final dynamic unlockResult;
        for (final skill in ['listening', 'speaking', 'writing', 'reading']) {
          unlockResult = await progressRepo.completeSkillAndCheckLevelUnlock(
            userId: userId,
            levelId: widget.level.id,
            track: 'kids',
            levelNumber: lvl,
            skill: skill,
            score: 100,
            starsEarned: 25,
          );
        }
        ref.read(sessionProvider.notifier).updateUser(unlockResult.updatedUser);
        if (mounted && unlockResult.isLevelUnlocked == true) {
          await KidsStateManager.instance.addExplorerCoins(75);
          await KidsStateManager.instance.addStarsToChestPool(60);
          if (!mounted) return;
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => KidsLevelMilestoneCelebrationDialog(
              level: widget.level,
              nextLevelNumber: unlockResult.newLevelNumber ?? (lvl + 1),
              starsEarned: 60,
              coinsEarned: 75,
              onContinueToNextLevel: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
              },
              onBackToMap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
              },
            ),
          );
          return;
        }
      } catch (e) {
        debugPrint('[KidsLevelSkillsScreen] Full level unlock sync note: $e');
      }
    }

    if (mounted) {
      await _showUnitVictorySheet(unit);
      await _loadProgress();
    }
  }

  Future<void> _showUnitVictorySheet(KidsUnitSpec unit) async {
    OfflineSoundEffects.instance.play(KidsSfx.streak);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EpicSkillVictoryDialog(
        title: 'UNIT ${unit.unitNumber} COMPLETE! ${unit.badgeEmoji}',
        subtitle: unit.title,
        starsEarned: 20,
        coinsEarned: 25,
        buttonText: 'KEEP GOING 🚀',
        onDone: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  ChestTier _tierForUnitChest(int unitNumber) {
    if (unitNumber >= 8) return ChestTier.rainbow;
    if (unitNumber >= 4) return ChestTier.gold;
    return ChestTier.silver;
  }

  Future<void> _openChestReward(
    KidsUnitSpec precedingUnit, {
    Offset? chestGlobalOrigin,
  }) async {
    final lvl = widget.level.levelNumber;
    final alreadyOpened =
        KidsStateManager.instance.isChestOpened(lvl, precedingUnit.unitNumber);
    final tier = _tierForUnitChest(precedingUnit.unitNumber);
    final rewardCoins = tier == ChestTier.rainbow
        ? 100
        : (tier == ChestTier.gold ? 75 : 50);
    final rewardStars = tier == ChestTier.rainbow ? 40 : 25;

    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}

    OfflineSoundEffects.instance.play(KidsSfx.chest);

    if (!mounted) return;
    final collected = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EpicChestOpeningDialog(
        payload: ChestRewardPayload(
          tier: tier,
          title: 'TREASURE UNLOCKED! 🎁',
          subtitle: 'Unit ${precedingUnit.unitNumber} Milestone Chest',
          coins: rewardCoins,
          stars: rewardStars,
          unlockedBadge: 'Island Explorer',
          alreadyOpened: alreadyOpened,
        ),
      ),
    );

    if (collected == true && mounted) {
      if (!alreadyOpened) {
        await KidsStateManager.instance
            .markChestOpened(lvl, precedingUnit.unitNumber);
        await KidsStateManager.instance.addExplorerCoins(rewardCoins);
        await KidsStateManager.instance.addStarsToChestPool(rewardStars);
        await KidsStateManager.instance.unlockBadge('Island Explorer');
        ref.read(sessionProvider.notifier).awardStars(rewardStars);
        _launchFlyingStarsToHud(chestGlobalOrigin);
      } else {
        OfflineSoundEffects.instance.play(KidsSfx.star);
      }
    }
  }

  Future<void> _openMagicStarChest({Offset? origin}) async {
    if (!KidsStateManager.instance.isStarChestReady()) return;
    OfflineSoundEffects.instance.play(KidsSfx.chest);
    if (!mounted) return;
    final collected = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const EpicChestOpeningDialog(
        payload: ChestRewardPayload(
          tier: ChestTier.gold,
          title: 'MAGIC STAR CHEST! ⭐',
          subtitle: '50 Stars Milestone Reward',
          coins: 80,
          stars: 15,
          xp: 40,
        ),
      ),
    );
    if (collected == true && mounted) {
      await KidsStateManager.instance.claimStarChest(bonusCoins: 80);
      ref.read(sessionProvider.notifier).awardStars(15);
      _launchFlyingStarsToHud(origin);
    }
  }

  void _launchFlyingStarsToHud(Offset? startGlobal) {
    if (!mounted) return;

    final screenSize = MediaQuery.of(context).size;
    final origin = startGlobal ??
        Offset(screenSize.width * 0.5, screenSize.height * 0.52);

    Offset starsTarget = Offset(screenSize.width * 0.24, 48);
    final starsBox =
        _starsCapsuleKey.currentContext?.findRenderObject() as RenderBox?;
    if (starsBox != null && starsBox.hasSize) {
      starsTarget = starsBox.localToGlobal(starsBox.size.center(Offset.zero));
    }

    Offset coinsTarget = Offset(screenSize.width * 0.48, 48);
    final coinsBox =
        _coinsCapsuleKey.currentContext?.findRenderObject() as RenderBox?;
    if (coinsBox != null && coinsBox.hasSize) {
      coinsTarget = coinsBox.localToGlobal(coinsBox.size.center(Offset.zero));
    }

    FlyingRewardsOverlay.launch(
      context,
      start: origin,
      starsTarget: starsTarget,
      coinsTarget: coinsTarget,
      onStarsImpact: () {
        OfflineSoundEffects.instance.play(KidsSfx.star);
        if (mounted) {
          setState(() => _starsPulse = true);
          Future.delayed(const Duration(milliseconds: 360), () {
            if (mounted) setState(() => _starsPulse = false);
          });
        }
      },
      onCoinsImpact: () {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
        if (mounted) {
          setState(() => _coinsPulse = true);
          Future.delayed(const Duration(milliseconds: 360), () {
            if (mounted) setState(() => _coinsPulse = false);
          });
        }
      },
    );
  }

  void _showUnitLauncherSheet(KidsUnitSpec unit, bool isCompleted) {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(12),
        child: ClayCreamBoard(
          borderRadius: 32,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFC79E),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ClayPillowCard(
                    width: 68,
                    height: 68,
                    borderRadius: 22,
                    padding: EdgeInsets.zero,
                    glowMode: isCompleted ? ClayPillowGlow.green : ClayPillowGlow.rainbow,
                    child: Center(
                      child: Text(
                        unit.badgeEmoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: unit.color,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'UNIT ${unit.unitNumber} OF 8',
                                style: GoogleFonts.fredoka(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (isCompleted) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                size: 17,
                                color: KidsClayTheme.actionGreen,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unit.title,
                          style: GoogleFonts.fredoka(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: KidsClayTheme.textCocoaDark,
                          ),
                        ),
                        Text(
                          unit.subtitle,
                          style: GoogleFonts.nunito(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF8B6540),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Clay3DButton(
                text: isCompleted ? 'REPLAY UNIT BURST 🔄' : 'START UNIT ADVENTURE ▶',
                width: double.infinity,
                height: 54,
                fontSize: 16.5,
                surfaceColor: unit.color,
                lipColor: unit.lipColor,
                onTap: () {
                  Navigator.of(ctx).pop();
                  _runGuidedUnitBurst(unit);
                },
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Or pick a cushioned mini-activity:',
                  style: GoogleFonts.fredoka(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7A4B22),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _unitActivityPillowChip(
                    label: '🎧 Listen',
                    accent: const Color(0xFF0284C7),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => KidsExerciseScreen(
                            level: widget.level,
                            skill: 'listening',
                            sliceStart: unit.listenStart,
                            sliceEnd: unit.listenEnd,
                            unitTitle: 'Unit ${unit.unitNumber} • Listen',
                          ),
                        ),
                      );
                      if (ok == true) _markUnitMastered(unit);
                    },
                  ),
                  _unitActivityPillowChip(
                    label: '🎤 Speak',
                    accent: const Color(0xFFEA580C),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => KidsSpeakingQuestScreen(
                            level: widget.level,
                            customWords: unit.speakingWords,
                            unitTitle: 'Unit ${unit.unitNumber} • Speak',
                          ),
                        ),
                      );
                      if (ok == true) _markUnitMastered(unit);
                    },
                  ),
                  _unitActivityPillowChip(
                    label: '✍️ Trace',
                    accent: const Color(0xFF9333EA),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => LetterTracingSketchScreen(
                            level: widget.level,
                            sliceStart: unit.traceStart,
                            sliceEnd: unit.traceEnd,
                            unitTitle: 'Unit ${unit.unitNumber} • Trace',
                          ),
                        ),
                      );
                      if (ok == true) _markUnitMastered(unit);
                    },
                  ),
                  _unitActivityPillowChip(
                    label: '📝 Quiz',
                    accent: const Color(0xFF16A34A),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => KidsExerciseScreen(
                            level: widget.level,
                            skill: 'reading',
                            sliceStart: unit.readStart,
                            sliceEnd: unit.readEnd,
                            unitTitle: 'Unit ${unit.unitNumber} • Quiz',
                          ),
                        ),
                      );
                      if (ok == true) _markUnitMastered(unit);
                    },
                  ),
                  _unitActivityPillowChip(
                    label: '🎮 ${unit.featuredGameLabel}',
                    accent: const Color(0xFFDB2777),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await _openMiniGame(_buildUnitFeaturedGameScreen(unit));
                    },
                  ),
                  _unitActivityPillowChip(
                    label: '🎵 Song & Cinema',
                    accent: const Color(0xFF0284C7),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => UnitMediaTheaterScreen(unit: unit),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitActivityPillowChip({
    required String label,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return ClayPillowCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      showInnerNest: false,
      onTap: onTap,
      child: Text(
        label,
        style: GoogleFonts.fredoka(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: accent,
        ),
      ),
    );
  }

  int _findActiveUnitNumber() {
    final lvl = widget.level.levelNumber;
    for (int u = 1; u <= 8; u++) {
      if (!KidsStateManager.instance.isUnitCompleted(lvl, u)) {
        return u;
      }
    }
    return 8;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final isAdmin = session.isAdmin || (session.user?.role == 'admin');
    final user = session.user;
    final totalStars = user?.stars ?? 120;
    final streak = user?.streak ?? 5;
    final completedQuests = _countCompletedQuests();

    return Scaffold(
      backgroundColor: const Color(0xFF38BDF8),
      body: _isLoading
          ? const AcademyLoadingSkeleton(label: 'Preparing Level Quests...')
          : ValueListenableBuilder<int>(
              valueListenable: KidsStateManager.instance.revision,
              builder: (context, _, __) {
                final lvlNum = widget.level.levelNumber;
                final solvedQuestions =
                    KidsStateManager.instance.getSolvedQuestionsCount(lvlNum);
                final completedUnits =
                    KidsStateManager.instance.getCompletedUnitsCount(lvlNum);
                final activeUnitNum = _findActiveUnitNumber();
                final savedLoc =
                    KidsStateManager.instance.getLastSavedLocation();
                final hasLevelResume =
                    savedLoc != null && savedLoc.levelNumber == lvlNum;

                return Stack(
                  children: [
                    // 1. Full-Screen Sky Gradient (zero big white boards!)
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF38BDF8),
                              Color(0xFF7DD3FC),
                              Color(0xFF4ADE80),
                            ],
                            stops: [0.0, 0.25, 0.85],
                          ),
                        ),
                      ),
                    ),

                    // 2. Main Tab View (Map / Skills & Games / Rewards)
                    Positioned.fill(
                      child: SafeArea(
                        bottom: false,
                        child: Column(
                          children: [
                            // Subtle Top Floating Image-1 HUD Bar isolated cleanly above map viewport
                            RepaintBoundary(
                              child: _buildImage1FloatingHud(
                                stars: totalStars,
                                streak: streak,
                                completedUnits: completedUnits,
                                lvlNum: lvlNum,
                                hasResume: hasLevelResume,
                                onResumeTap: () {
                                  if (savedLoc != null) {
                                    _handledAutoResume = false;
                                    _launchSavedLocation(savedLoc);
                                  }
                                },
                              ),
                            ),

                            // Active Body
                            Expanded(
                              child: _bottomTabIndex == 1
                                  ? _buildClassicSkillsAndGamesBody(
                                      completedQuests: completedQuests,
                                      solvedQuestions: solvedQuestions,
                                      isAdmin: isAdmin,
                                    )
                                  : _bottomTabIndex == 2
                                      ? _buildRewardsTabBody(lvlNum, isAdmin)
                                      : _buildFullGreenIslandPath(
                                          lvlNum: lvlNum,
                                          activeUnitNum: activeUnitNum,
                                          isAdmin: isAdmin,
                                        ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Temporary Contextual Glass Coach Card (fades out cleanly after showing written tip)
                    Positioned(
                      top: 96,
                      left: 14,
                      right: 14,
                      child: SafeArea(
                        bottom: false,
                        child: FloatingGlassCoachOverlay(
                          title: 'Explorer Guide 🧭',
                          message: KidsStateManager.instance.personalizedMessage(
                            'Tap your next glowing unit circle to begin, or tap your buddy beside the path for a quick hint!',
                          ),
                          visible: _showGlassCoachTip && _bottomTabIndex == 0,
                          onDismiss: () {
                            if (mounted) {
                              setState(() => _showGlassCoachTip = false);
                            }
                          },
                        ),
                      ),
                    ),

                    // 3. Frosted 3D Bottom Nav Dock (Image 1 exact style!)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: SafeArea(
                        top: false,
                        child: _buildFrostedBottomDock(),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  /// Top Floating Sky HUD (2-tier balanced layout so nothing crowds or overlaps!)
  Widget _buildImage1FloatingHud({
    required int stars,
    required int streak,
    required int completedUnits,
    required int lvlNum,
    required bool hasResume,
    required VoidCallback onResumeTap,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Circular Sky-Blue Back Button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF93C5FD), Color(0xFF3B82F6)],
                    ),
                    border: Border.all(color: Colors.white, width: 2.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF1D4ED8),
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Balanced Center Capsules
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: _starsPulse ? 1.18 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: KeyedSubtree(
                          key: _starsCapsuleKey,
                          child: _buildGlossySkyCapsule(
                            icon: const Realistic3DStar(size: 19),
                            value: '$stars',
                            colors: const [Color(0xFFBAE6FD), Color(0xFF60A5FA)],
                            lipColor: const Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedScale(
                        scale: _coinsPulse ? 1.18 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const KidsLeoWardrobeScreen(),
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: _coinsCapsuleKey,
                            child: _buildGlossySkyCapsule(
                              icon: const GoldCoin3DBadge(size: 18),
                              value: '${KidsStateManager.instance.getExplorerCoins()}',
                              colors: const [Color(0xFFFDE68A), Color(0xFFF59E0B)],
                              lipColor: const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildGlossySkyCapsule(
                        icon: const Text('🔥', style: TextStyle(fontSize: 14)),
                        value: '$streak',
                        colors: const [Color(0xFFBAE6FD), Color(0xFF60A5FA)],
                        lipColor: const Color(0xFF2563EB),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Compact Progress & Mistakes Journal Button
              GestureDetector(
                onTap: () {
                  OfflineSoundEffects.instance.play(KidsSfx.tap);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const KidsProgressJournalScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFC4B5FD), Color(0xFF7C3AED)],
                    ),
                    border: Border.all(color: Colors.white, width: 1.8),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF5B21B6),
                        offset: Offset(0, 2.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Purple Parents Pill
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ParentHubScreen()),
                  );
                },
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFD8B4FE), Color(0xFF9333EA)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF6B21A8),
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Parents',
                        style: GoogleFonts.fredoka(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.lock_rounded,
                        size: 11.5,
                        color: Color(0xFFE9D5FF),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Second Tier: Level Info Tag + Optional Resume Rocket (uncluttered & clean!)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.38),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.75), width: 1.2),
                ),
                child: Text(
                  'Level $lvlNum • ${widget.level.title} ($completedUnits/8 Units)',
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0C4A6E),
                  ),
                ),
              ),
              if (hasResume)
                GestureDetector(
                  onTap: onResumeTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 1.6),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF15803D),
                          offset: Offset(0, 2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'Resume',
                          style: GoogleFonts.fredoka(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlossySkyCapsule({
    required Widget icon,
    required String value,
    required List<Color> colors,
    required Color lipColor,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: lipColor,
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: const [
                Shadow(color: Color(0x55000000), offset: Offset(0, 1.5), blurRadius: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Exact measured fractional (x%, y%) centers along the sandy road bends
  // of `assets/kids_v2/kids_island_map_bg.png` (from bottom Unit 1 to summit Unit 8),
  // spaciously distributed so ZERO pills or stars overlap vertically!
  static const List<Offset> _roadWaypoints = [
    Offset(0.36, 0.912), // Unit 1: bottom S-curve road
    Offset(0.70, 0.788), // Unit 2: lower-right bend
    Offset(0.38, 0.665), // Unit 3: lakefront left turn
    Offset(0.72, 0.545), // Unit 4: right meadow bend
    Offset(0.42, 0.432), // Unit 5: wooden bridge crossing
    Offset(0.72, 0.338), // Unit 6: sandy loop above bridge
    Offset(0.36, 0.246), // Unit 7: waterfall cliff bend
    Offset(0.56, 0.168), // Unit 8: summit crest road (clearly below Chest 4!)
  ];

  // Scenic non-overlapping pedestals beside milestone bends (after Units 2, 4, 6, 8)
  static const List<Offset> _chestWaypoints = [
    Offset(0.18, 0.782),
    Offset(0.18, 0.538),
    Offset(0.18, 0.330),
    Offset(0.79, 0.084),
  ];

  /// Scrollable Full-Art 3D Green Island Trail Map + 8 Candy Stepping Nodes
  Widget _buildFullGreenIslandPath({
    required int lvlNum,
    required int activeUnitNum,
    required bool isAdmin,
  }) {
    final screenH = MediaQuery.of(context).size.height;

    return ClipRect(
      child: SingleChildScrollView(
        controller: _mapScrollController,
        reverse: true, // Opens at bottom (Unit 1), scrolls upward to summit Unit 8!
        physics: const BouncingScrollPhysics(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          const double topSkyExtension = 112.0;
          const double bottomGrassExtension = 98.0;
          final double mapImageHeight = math.max(screenH * 1.72, width * 3.12);
          final double totalCanvasHeight =
              topSkyExtension + mapImageHeight + bottomGrassExtension;

          final nodePositions = List<Offset>.generate(_units.length, (idx) {
            final wp = _roadWaypoints[idx.clamp(0, _roadWaypoints.length - 1)];
            return Offset(
              width * wp.dx,
              topSkyExtension + mapImageHeight * wp.dy,
            );
          });

          int chestCounter = 0;

          return SizedBox(
            width: width,
            height: totalCanvasHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Top sky seamless extension above image top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: topSkyExtension + 4,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF0B85EE), Color(0xFF0F94FD)],
                      ),
                    ),
                  ),
                ),

                // Bottom lush grass seamless extension behind Frosted Bottom Dock
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: bottomGrassExtension + 6,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF538E07), Color(0xFF3E6805)],
                      ),
                    ),
                  ),
                ),

                // Authentic User-Supplied 3D Pixar Island Road Landscape
                Positioned(
                  top: topSkyExtension,
                  left: 0,
                  right: 0,
                  height: mapImageHeight,
                  child: Image.asset(
                    'assets/kids_v2/kids_island_map_bg.png',
                    fit: BoxFit.fill,
                    width: width,
                    height: mapImageHeight,
                  ),
                ),

                // Milestone Rainbow Treasure Chests after Units 2, 4, 6, 8
                for (int idx = 0; idx < _units.length; idx++)
                  if (_units[idx].hasChestAfter)
                    Builder(
                      builder: (_) {
                        final wp = _chestWaypoints[
                            (chestCounter++).clamp(0, _chestWaypoints.length - 1)];
                        final chestPos = Offset(
                          width * wp.dx,
                          topSkyExtension + mapImageHeight * wp.dy,
                        );
                        return _buildPositionedChest(
                          unit: _units[idx],
                          pos: chestPos,
                          width: width,
                          lvlNum: lvlNum,
                          isAdmin: isAdmin,
                        );
                      },
                    ),

                // The 8 Glossy 3D Candy Stepping-Stone Cushion Nodes
                for (int idx = 0; idx < _units.length; idx++)
                  _buildPositionedUnitSteppingStone(
                    unit: _units[idx],
                    pos: nodePositions[idx],
                    lvlNum: lvlNum,
                    isActiveUnit: _units[idx].unitNumber == activeUnitNum,
                    isAdmin: isAdmin,
                    screenWidth: width,
                  ),
              ],
            ),
          );
        },
      ),
    ),
    );
  }

  Widget _buildPositionedChest({
    required KidsUnitSpec unit,
    required Offset pos,
    required double width,
    required int lvlNum,
    required bool isAdmin,
  }) {
    final isUnitDone =
        KidsStateManager.instance.isUnitCompleted(lvlNum, unit.unitNumber);
    final isUnlocked = isAdmin || isUnitDone;
    final isOpened =
        KidsStateManager.instance.isChestOpened(lvlNum, unit.unitNumber);

    final chestX = (pos.dx - 38).clamp(10.0, width - 92.0);
    final chestY = pos.dy - 40;

    return Positioned(
      left: chestX,
      top: chestY,
      child: RepaintBoundary(
        child: GestureDetector(
          onTapUp: (details) async {
            if (!isUnlocked) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF0F172A),
                  content: Text(
                    KidsStateManager.instance.personalizedMessage(
                      'Finish Unit ${unit.unitNumber} first to open this Treasure Chest! 🎁',
                    ),
                    style: GoogleFonts.fredoka(color: Colors.white),
                  ),
                ),
              );
              return;
            }
            if (!isOpened) {
              final passed = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => ChestQuestChallengeScreen(
                    levelNumber: lvlNum,
                    unit: unit,
                  ),
                ),
              );
              if (passed != true || !mounted) return;
            }
            _openChestReward(unit, chestGlobalOrigin: details.globalPosition);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: isUnlocked ? 1.0 : 0.82,
                child: RealisticTreasureChest(
                  tier: _tierForUnitChest(unit.unitNumber),
                  size: 74,
                  isOpen: isOpened,
                  isLocked: !isUnlocked,
                  isReadyToOpen: isUnlocked && !isOpened,
                ),
              ),
              if (isUnlocked && !isOpened)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    'OPEN +25 ⭐',
                    style: GoogleFonts.fredoka(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                )
              else if (isOpened)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: Text(
                    'Opened ✓',
                    style: GoogleFonts.fredoka(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPositionedUnitSteppingStone({
    required KidsUnitSpec unit,
    required Offset pos,
    required int lvlNum,
    required bool isActiveUnit,
    required bool isAdmin,
    required double screenWidth,
  }) {
    final isCompleted =
        KidsStateManager.instance.isUnitCompleted(lvlNum, unit.unitNumber);
    final prevDone = unit.unitNumber == 1 ||
        KidsStateManager.instance
            .isUnitCompleted(lvlNum, unit.unitNumber - 1);
    final isUnlocked = isAdmin || isCompleted || prevDone;

    // Image 1 exact candy node palette
    final List<List<Color>> candySurface = [
      [const Color(0xFFFF7AA2), const Color(0xFFEC4899), const Color(0xFFBE185D)], // Pink
      [const Color(0xFF67D1FF), const Color(0xFF0EA5E9), const Color(0xFF0369A1)], // Sky Blue
      [const Color(0xFF86EFAC), const Color(0xFF22C55E), const Color(0xFF15803D)], // Fresh Green
      [const Color(0xFFC4B5FD), const Color(0xFF60A5FA), const Color(0xFF7C3AED)], // Magic Iris Glow
    ];
    final palette = candySurface[(unit.unitNumber - 1) % candySurface.length];

    final stoneLeft = (pos.dx - 48).clamp(10.0, screenWidth - 110.0);
    final stoneTop = pos.dy - 46;

    // Keep companion cleanly opposite unit stepping stone AND safely clear of milestone chests
    final foxOnRight = pos.dx < screenWidth * 0.56;
    final foxLeft = foxOnRight ? (screenWidth * 0.78 - 42) : (screenWidth * 0.30 - 42);

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Tactile 3D Stepping-Stone Pill (Image 1 exact pedestal + glossy top + 3 stars)
          Positioned(
            left: stoneLeft,
            top: stoneTop,
            child: RepaintBoundary(
              child: GestureDetector(
            onTap: () {
              if (!isUnlocked) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF0F172A),
                    content: Text(
                      'Finish Unit ${unit.unitNumber - 1} first (or use Admin) 🌟',
                      style: GoogleFonts.fredoka(color: Colors.white),
                    ),
                  ),
                );
                return;
              }
              _showUnitLauncherSheet(unit, isCompleted);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 3 Floating Gold Stars above completed nodes (Image 1!)
                if (isCompleted)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.star_rounded, color: Color(0xFFFFCA28), size: 22),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 26),
                      ),
                      Icon(Icons.star_rounded, color: Color(0xFFFFCA28), size: 22),
                    ],
                  )
                else if (isActiveUnit)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFD6B98A),
                          offset: Offset(0, 2.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      'PLAY!',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF9333EA),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 12),

                // Cream Stone Outer Base + Colored 3D Cushion Top (Image 1 exact style!)
                Container(
                  width: 96,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4DE),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white, width: 2.2),
                    boxShadow: [
                      const BoxShadow(
                        color: Color(0xFF3E6B24),
                        offset: Offset(0, 6),
                        blurRadius: 0,
                      ),
                      if (isActiveUnit)
                        BoxShadow(
                          color: Colors.white.withOpacity(0.75),
                          blurRadius: 0,
                          spreadRadius: 3,
                        ),
                    ],
                  ),
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isUnlocked
                            ? [palette[0], palette[1]]
                            : [const Color(0xFFCBD5E1), const Color(0xFF94A3B8)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: isUnlocked ? palette[2] : const Color(0xFF64748B),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 4,
                          left: 14,
                          right: 14,
                          height: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.38),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isUnlocked)
                              const Icon(Icons.lock_rounded, color: Colors.white, size: 22)
                            else ...[
                              Text(
                                '${unit.unitNumber}',
                                style: GoogleFonts.fredoka(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x55000000),
                                      offset: Offset(0, 2),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                unit.badgeEmoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Subtle Pill Unit Subtitle tag underneath (scales cleanly so Unit 8 never truncates!)
                const SizedBox(height: 5),
                Container(
                  constraints: const BoxConstraints(maxWidth: 138),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E8).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x2A000000),
                        offset: Offset(0, 1.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    KidsStateManager.instance
                                .getUnitMediaConfig(lvlNum, unit.unitNumber)
                                ?.customTitle
                                .trim()
                                .isNotEmpty ==
                            true
                        ? KidsStateManager.instance
                            .getUnitMediaConfig(lvlNum, unit.unitNumber)!
                            .customTitle
                        : unit.title,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: GoogleFonts.fredoka(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF4A2810),
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ).animate(delay: (unit.unitNumber * 45).ms).scale(
                  begin: const Offset(0.85, 0.85),
                  duration: 320.ms,
                  curve: Curves.easeOutBack,
                ),
            ),
          ),
        ),

        // Interactive Buddy beside Active Unit with tap-triggered Thought Bubble (`💭`)
        if (isActiveUnit)
          Positioned(
            left: foxLeft.clamp(6.0, screenWidth - 96.0),
            top: stoneTop - 8,
            child: RepaintBoundary(
              child: BuddyThoughtBubbleAnchor(
                avatarWidth: 80,
                avatarHeight: 114,
                autoHintOnMount: false,
                bubbleOnRight: foxLeft < screenWidth * 0.45,
                message: KidsStateManager.instance.personalizedMessage(
                  'Tap Unit ${unit.unitNumber}: "${unit.title}" to start your lesson & song!',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Frosted Glassy Bottom Dock matching Image 1: [Map | Games | Pets | Rewards]
  Widget _buildFrostedBottomDock() {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFF93C5FD),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDockTabItem(
            icon: Icons.map_rounded,
            emoji: '🗺️',
            label: 'Map',
            color: const Color(0xFF0EA5E9),
            isSelected: _bottomTabIndex == 0,
            onTap: () => setState(() => _bottomTabIndex = 0),
          ),
          _buildDockTabItem(
            icon: Icons.sports_esports_rounded,
            emoji: '🎮',
            label: 'Games',
            color: const Color(0xFF9333EA),
            isSelected: _bottomTabIndex == 1,
            onTap: () => setState(() => _bottomTabIndex = 1),
          ),
          _buildDockTabItem(
            icon: Icons.pets_rounded,
            emoji: '🦁',
            label: 'Explorer',
            color: const Color(0xFFEA580C),
            isSelected: false,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KidsLeoWardrobeScreen(),
                ),
              );
            },
          ),
          _buildDockTabItem(
            icon: Icons.card_giftcard_rounded,
            emoji: '🎁',
            label: 'Rewards',
            color: const Color(0xFFEC4899),
            isSelected: _bottomTabIndex == 2,
            onTap: () => setState(() => _bottomTabIndex = 2),
          ),
        ],
      ),
    );
  }

  Widget _buildDockTabItem({
    required IconData icon,
    required String emoji,
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        try {
          HapticFeedback.selectionClick();
        } catch (_) {}
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.4) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            Text(
              label,
              style: GoogleFonts.fredoka(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? color : const Color(0xFF1E3A8A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tab 2: Classic 4 Quests + All 7 Games presented completely as Creamy Pillow Cards!
  Widget _buildClassicSkillsAndGamesBody({
    required int completedQuests,
    required int solvedQuestions,
    required bool isAdmin,
  }) {
    final unlockedMatch =
        isAdmin || completedQuests >= 1 || solvedQuestions >= 5;
    final unlockedBubbles =
        isAdmin || completedQuests >= 1 || solvedQuestions >= 10;
    final unlockedTrace =
        isAdmin || completedQuests >= 2 || solvedQuestions >= 10;
    final unlockedColor =
        isAdmin || completedQuests >= 2 || solvedQuestions >= 15;
    final unlockedStory =
        isAdmin || completedQuests >= 3 || solvedQuestions >= 20;
    final unlockedTv =
        isAdmin || completedQuests >= 3 || solvedQuestions >= 20;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
      child: ClayCreamBoard(
        borderRadius: 30,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Level ${widget.level.levelNumber} Skills & Arcade',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF4E2A12),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.count(
                physics: const BouncingScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  _buildSkillPillowCard(
                    title: 'Listening',
                    subtitle: 'Hear & Learn',
                    emoji: '🎧',
                    accent: const Color(0xFF0284C7),
                    isCompleted: _isSkillCompleted('listening'),
                    onTap: () => _openFullSkill('listening'),
                  ),
                  _buildSkillPillowCard(
                    title: 'Speaking',
                    subtitle: 'Tap & Say',
                    emoji: '🎤',
                    accent: const Color(0xFFEA580C),
                    isCompleted: _isSkillCompleted('speaking'),
                    onTap: () => _openFullSkill('speaking'),
                  ),
                  _buildSkillPillowCard(
                    title: 'Tracing',
                    subtitle: 'Trace & Write',
                    emoji: '✍️',
                    accent: const Color(0xFF9333EA),
                    isCompleted: _isSkillCompleted('writing'),
                    onTap: () => _openFullSkill('writing'),
                  ),
                  _buildSkillPillowCard(
                    title: 'Quiz Quest',
                    subtitle: 'Full Level Quiz',
                    emoji: '🌟',
                    accent: const Color(0xFF16A34A),
                    isCompleted: _isSkillCompleted('reading'),
                    onTap: () => _openFullSkill('reading'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'All 7 Curriculum Games 🎮',
              style: GoogleFonts.fredoka(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF4E2A12),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 76,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildGamePillowPill(
                    label: 'Word Buddy',
                    emoji: '🦊',
                    color: const Color(0xFFE11D48),
                    isLocked: false,
                    unlockHint: '',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Word Buddy',
                      gameEmoji: '🦊',
                      accentColor: const Color(0xFFE11D48),
                      builder: (u) => KidsWordMonsterScreen(
                        level: widget.level,
                        unit: u,
                        customPuzzles: u.wordFoxPuzzles,
                        unitTitle: 'Unit ${u.unitNumber}: ${u.title}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Match',
                    emoji: '🃏',
                    color: const Color(0xFF16A34A),
                    isLocked: !unlockedMatch,
                    unlockHint: 'Answer 5 questions to unlock Match Cards!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Match Cards',
                      gameEmoji: '🃏',
                      accentColor: const Color(0xFF16A34A),
                      builder: (u) => KidsMatchingGameScreen(
                        level: widget.level,
                        unit: u,
                        singleRoundMode: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Bubbles',
                    emoji: '🫧',
                    color: const Color(0xFF0EA5E9),
                    isLocked: !unlockedBubbles,
                    unlockHint: 'Answer 10 questions to unlock Bubble Pop!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Bubble Pop',
                      gameEmoji: '🫧',
                      accentColor: const Color(0xFF0EA5E9),
                      builder: (u) => KidsBubblePopScreen(
                        level: widget.level,
                        unit: u,
                        customChallenges: u.bubbleChallenges,
                        unitTitle: 'Unit ${u.unitNumber}: ${u.title}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Trace',
                    emoji: '✏️',
                    color: const Color(0xFFEA580C),
                    isLocked: !unlockedTrace,
                    unlockHint: 'Finish 2 quests to unlock Tracing!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Letter Tracing',
                      gameEmoji: '✏️',
                      accentColor: const Color(0xFFEA580C),
                      builder: (u) => LetterTracingSketchScreen(
                        level: widget.level,
                        unit: u,
                        unitTitle: 'Unit ${u.unitNumber} • Trace',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Color',
                    emoji: '🎨',
                    color: const Color(0xFFEC4899),
                    isLocked: !unlockedColor,
                    unlockHint: 'Finish 2 quests to unlock Coloring!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Color & Paint',
                      gameEmoji: '🎨',
                      accentColor: const Color(0xFFEC4899),
                      builder: (u) => KidsColoringGameScreen(
                        level: widget.level,
                        unit: u,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Story',
                    emoji: '📖',
                    color: const Color(0xFFD97706),
                    isLocked: !unlockedStory,
                    unlockHint: 'Finish 3 quests to unlock Storybook!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Storybook',
                      gameEmoji: '📖',
                      accentColor: const Color(0xFFD97706),
                      builder: (u) => KidsStorybookScreen(
                        level: widget.level,
                        unit: u,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildGamePillowPill(
                    label: 'Watch TV',
                    emoji: '📺',
                    color: const Color(0xFF9333EA),
                    isLocked: !unlockedTv,
                    unlockHint: 'Finish 3 quests to unlock Phonics TV!',
                    onTap: () => _launchUnitScopedGame(
                      gameTitle: 'Phonics TV',
                      gameEmoji: '📺',
                      accentColor: const Color(0xFF9333EA),
                      builder: (u) => KidsPhonicsVideoScreen(
                        level: widget.level,
                        unit: u,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUnitScopedGame({
    required String gameTitle,
    required String gameEmoji,
    required Color accentColor,
    required Widget Function(KidsUnitSpec unit) builder,
  }) async {
    final session = ref.read(sessionProvider);
    final isAdmin = session.isAdmin || (session.user?.role == 'admin');
    final activeUnitNum = _findActiveUnitNumber();
    final pickedUnit = await UnitPickerSheet.show(
      context: context,
      levelNumber: widget.level.levelNumber,
      gameTitle: gameTitle,
      gameEmoji: gameEmoji,
      accentColor: accentColor,
      units: _units,
      activeUnitNumber: activeUnitNum,
      isAdmin: isAdmin,
    );
    if (pickedUnit == null || !mounted) return;
    await _openMiniGame(builder(pickedUnit));
  }

  /// Tab 3: Magic Star Chest, Explorer Rank & Milestone Treasure Chests
  Widget _buildRewardsTabBody(int lvlNum, bool isAdmin) {
    final milestoneUnits = _units.where((u) => u.hasChestAfter).toList();
    final totalStars = ref.watch(sessionProvider).user?.stars ?? 120;
    final starPool = KidsStateManager.instance.getStarChestPool();
    const starTarget = KidsStateManager.starChestTarget;
    final starReady = starPool >= starTarget;
    final starProgress = (starPool / starTarget).clamp(0.0, 1.0);
    final rank = KidsStateManager.instance.getExplorerRank(totalStars);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
      child: ClayCreamBoard(
        borderRadius: 30,
        padding: const EdgeInsets.all(16),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                const Realistic3DStar(size: 38, shimmer: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${rank.emoji} ${rank.title}',
                        style: GoogleFonts.fredoka(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4E2A12),
                        ),
                      ),
                      Text(
                        'Level $lvlNum Treasure Chests & 3D Vault',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF8B6540),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Magic Star Chest Card (Turn earned Stars into Big Coin Chests!)
            GestureDetector(
              onTapUp: starReady
                  ? (d) => _openMagicStarChest(origin: d.globalPosition)
                  : null,
              child: ClayPillowCard(
                borderRadius: 24,
                glowMode:
                    starReady ? ClayPillowGlow.rainbow : ClayPillowGlow.gold,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    RealisticTreasureChest(
                      tier: ChestTier.gold,
                      size: 62,
                      isReadyToOpen: starReady,
                      isLocked: false,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            starReady
                                ? 'MAGIC STAR CHEST READY! 🎁'
                                : 'Magic Star Chest ($starPool/$starTarget ⭐)',
                            style: GoogleFonts.fredoka(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: starProgress,
                              minHeight: 10,
                              backgroundColor: const Color(0xFFFDE68A),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                starReady
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFF59E0B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            starReady
                                ? 'Tap to open & win +80 Coins!'
                                : 'Collect ${starTarget - starPool} more Stars to unlock +80 Coins!',
                            style: GoogleFonts.nunito(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF8B6540),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            // Interactive 360° 3D Trophy Vault (Zero WebView, 60-120fps Android & PWA)
            Interactive3DTrophyShowcase(totalStars: totalStars),
            const SizedBox(height: 14),

            for (int i = 0; i < milestoneUnits.length; i++)
              Builder(
                builder: (context) {
                  final u = milestoneUnits[i];
                  final done = KidsStateManager.instance
                      .isUnitCompleted(lvlNum, u.unitNumber);
                  final opened = KidsStateManager.instance
                      .isChestOpened(lvlNum, u.unitNumber);
                  final canOpen = isAdmin || done;
                  final tier = _tierForUnitChest(u.unitNumber);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ClayPillowCard(
                      borderRadius: 24,
                      glowMode: opened
                          ? ClayPillowGlow.green
                          : (canOpen ? ClayPillowGlow.gold : ClayPillowGlow.none),
                      onTap: canOpen ? () => _openChestReward(u) : null,
                      child: Row(
                        children: [
                          RealisticTreasureChest(
                            tier: tier,
                            size: 64,
                            isOpen: opened,
                            isLocked: !canOpen,
                            isReadyToOpen: canOpen && !opened,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Treasure Chest #${i + 1}',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF4E2A12),
                                  ),
                                ),
                                Text(
                                  opened
                                      ? 'Opened & Collected Rewards ✅'
                                      : (canOpen
                                          ? 'Ready! Tap to open Treasure 🎁'
                                          : 'Complete Unit ${u.unitNumber} to unlock 🔐'),
                                  style: GoogleFonts.nunito(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF8B6540),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillPillowCard({
    required String title,
    required String subtitle,
    required String emoji,
    required Color accent,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return ClayPillowCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(12),
      glowMode: isCompleted ? ClayPillowGlow.rainbow : ClayPillowGlow.none,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.play_circle_fill_rounded,
                color: isCompleted ? KidsClayTheme.actionGreen : accent,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF4E2A12),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subtitle,
              style: GoogleFonts.nunito(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF8B6540),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamePillowPill({
    required String label,
    required String emoji,
    required Color color,
    required bool isLocked,
    required String unlockHint,
    required VoidCallback onTap,
  }) {
    return ClayPillowCard(
      width: 88,
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      showInnerNest: false,
      onTap: () {
        if (isLocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF1E293B),
              behavior: SnackBarBehavior.floating,
              content: Text(
                unlockHint,
                style: GoogleFonts.fredoka(color: Colors.white),
              ),
            ),
          );
          return;
        }
        onTap();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLocked ? '🔒' : emoji,
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.fredoka(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isLocked ? const Color(0xFF94A3B8) : color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
