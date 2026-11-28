import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/glass_coach_and_bubbles.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';

/// Interactive Word Phonics Game (Image 4 Lush Meadow Monster Edition)
/// Features the full-size interactive `cute_red_monster.riv` (`State Machine 1`),
/// cushioned 3D `ClayPillowCard` clue plaque, carved wooden letter tray with dashed
/// glowing slot, playful tilted `ClayPuffyLetter` options, 5 Curriculum Levels,
/// 5-in-a-row streak celebrations, and Deep Auto-Resume.
class KidsWordMonsterScreen extends StatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int? initialIndex;
  final List<Map<String, dynamic>>? customPuzzles;
  final String? unitTitle;

  const KidsWordMonsterScreen({
    super.key,
    this.level,
    this.unit,
    this.initialIndex,
    this.customPuzzles,
    this.unitTitle,
  });

  @override
  State<KidsWordMonsterScreen> createState() => _KidsWordMonsterScreenState();
}

class _KidsWordMonsterScreenState extends State<KidsWordMonsterScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _stars = 100;
  int _streak = 0;
  int _wrongAttemptsOnPuzzle = 0;
  bool _showStreakCelebration = false;
  bool _hintActive = false;
  String? _selectedLetter;
  bool _isSuccess = false;
  bool _isError = false;
  late final AnimationController _bounceController;
  late List<Map<String, dynamic>> _puzzles;
  List<String> _shuffledOptions = [];

  // ---------------------------------------------------------------------------
  // 5 Progressive Curricula Puzzles
  // ---------------------------------------------------------------------------
  static const Map<int, List<Map<String, dynamic>>> _curriculumPuzzles = {
    // LEVEL 1: Alphabet Phonics (A-Z) — Identify initial / final letter
    1: [
      {
        'targetWord': 'APPLE',
        'slots': ['?', 'P', 'P', 'L', 'E'],
        'missing': 'A',
        'emoji': '🍎',
        'options': ['A', 'B', 'C', 'O', 'E'],
      },
      {
        'targetWord': 'BEAR',
        'slots': ['?', 'E', 'A', 'R'],
        'missing': 'B',
        'emoji': '🧸',
        'options': ['B', 'D', 'P', 'R', 'T'],
      },
      {
        'targetWord': 'CAT',
        'slots': ['?', 'A', 'T'],
        'missing': 'C',
        'emoji': '🐱',
        'options': ['C', 'K', 'S', 'G', 'B'],
      },
      {
        'targetWord': 'DOG',
        'slots': ['?', 'O', 'G'],
        'missing': 'D',
        'emoji': '🐶',
        'options': ['D', 'B', 'P', 'T', 'G'],
      },
      {
        'targetWord': 'FISH',
        'slots': ['F', 'I', 'S', '?'],
        'missing': 'H',
        'emoji': '🐟',
        'options': ['H', 'S', 'T', 'F', 'N'],
      },
      {
        'targetWord': 'SUN',
        'slots': ['?', 'U', 'N'],
        'missing': 'S',
        'emoji': '☀️',
        'options': ['S', 'C', 'Z', 'T', 'N'],
      },
    ],

    // LEVEL 2: Short Vowels & CVC Word Families — Missing middle vowel, first, or chunk ending
    2: [
      {
        'targetWord': 'CAT',
        'slots': ['C', '?', 'T'],
        'missing': 'A',
        'emoji': '🐱',
        'options': ['A', 'E', 'I', 'O', 'U'],
      },
      {
        'targetWord': 'BED',
        'slots': ['?', 'E', 'D'],
        'missing': 'B',
        'emoji': '🛏️',
        'options': ['B', 'D', 'P', 'T', 'M'],
      },
      {
        'targetWord': 'PIG',
        'slots': ['P', 'I', '?'],
        'missing': 'G',
        'emoji': '🐷',
        'options': ['G', 'D', 'T', 'B', 'K'],
      },
      {
        'targetWord': 'SUN',
        'slots': ['S', '?', 'N'],
        'missing': 'U',
        'emoji': '☀️',
        'options': ['U', 'A', 'O', 'I', 'E'],
      },
      {
        'targetWord': 'BAT',
        'slots': ['B', '?'],
        'missing': 'AT',
        'emoji': '🦇',
        'options': ['AT', 'AN', 'IG', 'ED', 'OP'],
      },
      {
        'targetWord': 'FAN',
        'slots': ['F', '?'],
        'missing': 'AN',
        'emoji': '🪭',
        'options': ['AN', 'AT', 'UG', 'OX', 'EN'],
      },
    ],

    // LEVEL 3: Long Vowels & Magic E — Missing 'E' at end, long vowel, or vowel teams
    3: [
      {
        'targetWord': 'CAKE',
        'slots': ['C', 'A', 'K', '?'],
        'missing': 'E',
        'emoji': '🎂',
        'options': ['E', 'A', 'O', 'I', 'U'],
      },
      {
        'targetWord': 'BIKE',
        'slots': ['B', '?', 'K', 'E'],
        'missing': 'I',
        'emoji': '🚲',
        'options': ['I', 'A', 'E', 'O', 'Y'],
      },
      {
        'targetWord': 'ROSE',
        'slots': ['R', 'O', 'S', '?'],
        'missing': 'E',
        'emoji': '🌹',
        'options': ['E', 'Y', 'A', 'O', 'S'],
      },
      {
        'targetWord': 'RAIN',
        'slots': ['R', '?', 'N'],
        'missing': 'AI',
        'emoji': '🌧️',
        'options': ['AI', 'AY', 'EE', 'OA', 'EA'],
      },
      {
        'targetWord': 'BOAT',
        'slots': ['B', '?', 'T'],
        'missing': 'OA',
        'emoji': '⛵',
        'options': ['OA', 'OW', 'AI', 'EE', 'OO'],
      },
    ],

    // LEVEL 4: Consonant Blends & Digraphs — Missing 2-letter blend or digraph
    4: [
      {
        'targetWord': 'STAR',
        'slots': ['?', 'A', 'R'],
        'missing': 'ST',
        'emoji': '⭐',
        'options': ['ST', 'SP', 'BL', 'CL', 'TR'],
      },
      {
        'targetWord': 'SHIP',
        'slots': ['?', 'I', 'P'],
        'missing': 'SH',
        'emoji': '🚢',
        'options': ['SH', 'CH', 'TH', 'WH', 'PH'],
      },
      {
        'targetWord': 'DUCK',
        'slots': ['D', 'U', '?'],
        'missing': 'CK',
        'emoji': '🦆',
        'options': ['CK', 'SH', 'CH', 'TH', 'ST'],
      },
      {
        'targetWord': 'FROG',
        'slots': ['?', 'O', 'G'],
        'missing': 'FR',
        'emoji': '🐸',
        'options': ['FR', 'FL', 'DR', 'GR', 'BR'],
      },
      {
        'targetWord': 'CLOCK',
        'slots': ['?', 'O', 'C', 'K'],
        'missing': 'CL',
        'emoji': '⏰',
        'options': ['CL', 'CR', 'FL', 'GL', 'BL'],
      },
    ],

    // LEVEL 5: Advanced Phonics & Bossy R — Missing combinations like 'ar', 'or', 'oo'
    5: [
      {
        'targetWord': 'CAR',
        'slots': ['C', '?'],
        'missing': 'AR',
        'emoji': '🚗',
        'options': ['AR', 'OR', 'ER', 'IR', 'UR'],
      },
      {
        'targetWord': 'FORK',
        'slots': ['F', '?', 'K'],
        'missing': 'OR',
        'emoji': '🍴',
        'options': ['OR', 'AR', 'IR', 'UR', 'ER'],
      },
      {
        'targetWord': 'CORN',
        'slots': ['C', '?', 'N'],
        'missing': 'OR',
        'emoji': '🌽',
        'options': ['OR', 'AR', 'OO', 'OU', 'ER'],
      },
      {
        'targetWord': 'SPOON',
        'slots': ['S', 'P', '?', 'N'],
        'missing': 'OO',
        'emoji': '🥄',
        'options': ['OO', 'OU', 'AR', 'OR', 'EA'],
      },
      {
        'targetWord': 'CLOUD',
        'slots': ['C', 'L', '?', 'D'],
        'missing': 'OU',
        'emoji': '☁️',
        'options': ['OU', 'OI', 'OW', 'OO', 'AU'],
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    final lvlNum = widget.level?.levelNumber ?? 1;
    final unitPuzzles = widget.customPuzzles ?? widget.unit?.wordFoxPuzzles;
    _puzzles = (unitPuzzles != null && unitPuzzles.isNotEmpty)
        ? unitPuzzles
        : (_curriculumPuzzles[lvlNum] ?? _curriculumPuzzles[1]!);

    final isUnitScoped =
        (unitPuzzles != null && unitPuzzles.isNotEmpty) || widget.unit != null;
    final savedIdx = isUnitScoped
        ? (widget.initialIndex ?? 0)
        : (widget.initialIndex ??
            KidsStateManager.instance.getActivityIndex(lvlNum, 'word_fox'));
    _currentIndex = savedIdx.clamp(0, _puzzles.length - 1);

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _setupCurrentPuzzle();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    OfflineSpeechService.instance.stopTts();
    super.dispose();
  }

  void _setupCurrentPuzzle() {
    final puzzle = _puzzles[_currentIndex];
    // Shuffle options dynamically so correct answer is NEVER in the same place!
    final rawOptions = List<String>.from(puzzle['options'] as List<String>);
    rawOptions.shuffle(Random());

    setState(() {
      _shuffledOptions = rawOptions;
      _selectedLetter = null;
      _isSuccess = false;
      _isError = false;
      _wrongAttemptsOnPuzzle = 0;
      _showStreakCelebration = false;
      _hintActive = false;
    });

    final lvlNum = widget.level?.levelNumber ?? 1;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvlNum,
      activityType: 'word_fox',
      itemIndex: _currentIndex,
      label: 'Lv.$lvlNum Word Fox ${_currentIndex + 1}/${_puzzles.length}',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentPuzzle();
    });
  }

  Future<void> _speakCurrentPuzzle() async {
    await OfflineSpeechService.instance.stopTts();
    // Written prompt guides the learner; spoken audio stays on explicit word tap only.
  }

  Future<void> _useHint() async {
    if (_isSuccess) return;
    setState(() => _hintActive = true);
    OfflineSoundEffects.instance.play(KidsSfx.tap);
  }

  Future<void> _showPauseDialog() async {
    await OfflineSpeechService.instance.stopTts();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: ClayCreamBoard(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Game Paused',
                  style: GoogleFonts.fredoka(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF4A250B),
                  ),
                ),
                const SizedBox(height: 18),
                Clay3DButton.primary(
                  text: 'KEEP PLAYING',
                  width: double.infinity,
                  height: 50,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
                const SizedBox(height: 12),
                Clay3DButton(
                  text: 'BACK TO MAP',
                  width: double.infinity,
                  height: 48,
                  surfaceColor: const Color(0xFFFF7043),
                  lipColor: const Color(0xFFC62828),
                  highlightColor: const Color(0xFFFFAB91),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onOptionTapped(String opt) async {
    if (_isSuccess) return;

    final puzzle = _puzzles[_currentIndex];
    final lvlNum = widget.level?.levelNumber ?? 1;

    await OfflineSpeechService.instance.stopTts();

    if (opt.toUpperCase() == (puzzle['missing'] as String).toUpperCase()) {
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}

      final newStreak = _streak + 1;
      final hitFiveStreak = newStreak > 0 && newStreak % 5 == 0;
      final hitCombo = hitFiveStreak || (newStreak > 0 && newStreak % 3 == 0);
      final bonusCoins = hitFiveStreak ? 20 : (hitCombo ? 5 : 2);
      final earnedStars = hitFiveStreak ? 15 : 5;
      KidsStateManager.instance.incrementSolvedQuestions(lvlNum);
      KidsStateManager.instance.addExplorerCoins(bonusCoins);
      KidsStateManager.instance.addStarsToChestPool(earnedStars);

      if (hitFiveStreak) {
        OfflineSoundEffects.instance.play(KidsSfx.streak);
      } else if (hitCombo) {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
      }

      setState(() {
        _selectedLetter = opt;
        _isSuccess = true;
        _isError = false;
        _streak = newStreak;
        _stars += earnedStars;
        _showStreakCelebration = hitCombo;
      });

      if (hitFiveStreak) {
        OfflineSoundEffects.instance.play(KidsSfx.streak);
      } else if (hitCombo) {
        OfflineSoundEffects.instance.play(KidsSfx.star);
      } else {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
      }
    } else {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}

      setState(() {
        _isError = true;
        _streak = 0;
        _wrongAttemptsOnPuzzle++;
        _showStreakCelebration = false;
      });

      OfflineSoundEffects.instance.play(KidsSfx.oops);
      final targetWord = (puzzle['targetWord'] as String).toUpperCase();
      final missing = (puzzle['missing'] as String).toUpperCase();
      final slotString = (puzzle['slots'] as List<String>).join(' ');
      KidsStateManager.instance.recordMistake(
        levelNumber: lvlNum,
        skill: 'Word Monster',
        question: 'Complete word: $slotString ($targetWord)',
        chosenAnswer: opt,
        correctAnswer: missing,
        tip: 'Look at "$slotString" to make "$targetWord": fill "$missing".',
      );
      if (_wrongAttemptsOnPuzzle >= 2 && mounted) {
        RepeatedMistakeDialog.show(
          context,
          questionText: 'Fill the blank in "$slotString"',
          chosenAnswer: opt,
          remainingTries: 2,
          explanationText:
              'Say the target word "$targetWord" out loud slowly and match the missing letter in "$slotString"!',
        );
      }

      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) {
          setState(() => _isError = false);
        }
      });
    }
  }

  void _nextPuzzle() async {
    await OfflineSpeechService.instance.stopTts();
    final lvlNum = widget.level?.levelNumber ?? 1;
    if (_currentIndex < _puzzles.length - 1) {
      _currentIndex++;
      _setupCurrentPuzzle();
    } else {
      await KidsStateManager.instance.setActivityIndex(lvlNum, 'word_fox', 0);
      await KidsStateManager.instance.addExplorerCoins(20);
      await KidsStateManager.instance.addStarsToChestPool(15);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => EpicSkillVictoryDialog(
          title:
              '${KidsStateManager.instance.getBuddyName(KidsStateManager.instance.getSelectedBuddy()).toUpperCase()} WORD MASTER! 🌟',
          subtitle:
              'You solved all phonics puzzles in ${widget.unitTitle ?? (widget.unit != null ? 'Unit ${widget.unit!.unitNumber}: ${widget.unit!.title}' : 'Level $lvlNum')}!',
          starsEarned: 15,
          coinsEarned: 20,
          onDone: () => Navigator.of(ctx).pop(),
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[_currentIndex];
    final slots = puzzle['slots'] as List<String>;
    final targetWord = (puzzle['targetWord'] as String).toUpperCase();
    final missingLetter = (puzzle['missing'] as String).toUpperCase();
    final progress = (_currentIndex + 1) / _puzzles.length.clamp(1, 999);

    return Scaffold(
      backgroundColor: const Color(0xFFB3E5FC),
      body: Stack(
        children: [
          // 1. Full-Screen Sunny Sky + Rolling Green Meadow + Flowers Backdrop (Image 4)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bounceController,
              builder: (context, _) => CustomPaint(
                painter: _MeadowMonsterWorldPainter(
                  swayValue: _bounceController.value,
                ),
              ),
            ),
          ),

          // 2. Interactive Foreground Column
          SafeArea(
            child: Column(
              children: [
                // Top HUD Bar: Gold Star Capsule | Wooden Rainbow Progress Bar | Wooden Pause Circle
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      // Star Badge Capsule
                      _buildStarHudPill(),
                      const SizedBox(width: 10),
                      // Wooden Striped Timer/Progress Bar
                      Expanded(child: _buildWoodenProgressBar(progress)),
                      const SizedBox(width: 10),
                      // Circular Wooden Pause Button (with back/exit modal)
                      _buildWoodenCircleButton(
                        icon: Icons.pause_rounded,
                        size: 46,
                        fillColors: const [Color(0xFFD99B66), Color(0xFFB36F3A)],
                        onTap: _showPauseDialog,
                      ),
                    ],
                  ),
                ),

                if (widget.unitTitle != null || widget.unit != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFFDE047), width: 1.5),
                      ),
                      child: Text(
                        widget.unitTitle ??
                            'Unit ${widget.unit!.unitNumber}: ${widget.unit!.title}',
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4A250B),
                        ),
                      ),
                    ),
                  ),

                // Main Play Area: Hero Monster + Cushion Plaque + Wooden Letter Tray + Candy Letters
                Expanded(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 4),

                            // Hero Cute Red Monster (Full Rive State Machine 1) + Cushioned Clue Card
                            SizedBox(
                              height: 250,
                              width: double.infinity,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                clipBehavior: Clip.none,
                                children: [
                                  // Meadow foot shadow
                                  Positioned(
                                    bottom: 8,
                                    child: Container(
                                      width: 146,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF14532D).withOpacity(0.28),
                                        borderRadius: const BorderRadius.all(
                                          Radius.elliptical(146, 22),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Full-Size Cute Red Monster from `assets/rive/cute_red_monster.riv`
                                  Positioned(
                                    bottom: 42,
                                    child: AnimatedBuilder(
                                      animation: _bounceController,
                                      builder: (context, child) {
                                        final bounce = _bounceController.value * 4.5;
                                        return Transform.translate(
                                          offset: Offset(0, -bounce),
                                          child: child,
                                        );
                                      },
                                      child: ActiveExplorerAvatar(
                                        width: 176,
                                        height: 200,
                                        isHappy: _isSuccess,
                                        isThinking: _hintActive,
                                        showNameBadge: false,
                                      ),
                                    ),
                                  ),

                                  // Cushioned Cream Pillow Clue Card Held by the Monster
                                  Positioned(
                                    bottom: 4,
                                    child: GestureDetector(
                                      onTap: _speakCurrentPuzzle,
                                      child: ClayPillowCard(
                                        width: 118,
                                        height: 112,
                                        borderRadius: 24,
                                        padding: const EdgeInsets.all(12),
                                        glowMode: _isSuccess
                                            ? ClayPillowGlow.rainbow
                                            : ClayPillowGlow.none,
                                        child: Image.asset(
                                          'assets/phonics/items/${targetWord.toLowerCase()}.png',
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) => Center(
                                            child: Text(
                                              (puzzle['emoji'] as String?) ?? '🌟',
                                              style: const TextStyle(fontSize: 54),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Gentle Sad Error Pill
                                  if (_isError)
                                    Positioned(
                                      top: 0,
                                      child: ClayPillowCard(
                                        borderRadius: 16,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        glowMode: ClayPillowGlow.coral,
                                        showInnerNest: false,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text('🥺', style: TextStyle(fontSize: 18)),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Try again!',
                                              style: GoogleFonts.fredoka(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFFE11D48),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // 3D Carved Wooden Letter Tray (`[C][A][ ]`)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFCB8E58), Color(0xFF9C5D2D)],
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: const Color(0xFFF3C693),
                                  width: 3,
                                ),
                                boxShadow: [
                                  const BoxShadow(
                                    color: Color(0xFF6B3A18),
                                    offset: Offset(0, 6),
                                    blurRadius: 0,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.24),
                                    offset: const Offset(0, 10),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(slots.length, (i) {
                                    final slot = slots[i];
                                    final isMissingSlot = slot == '?';
                                    final display =
                                        isMissingSlot ? (_selectedLetter ?? '?') : slot;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                                      child: isMissingSlot
                                          ? _buildMissingSlotTile(
                                              display,
                                              isFilled: _selectedLetter != null,
                                            )
                                          : _buildStaticLetterTile(display, i),
                                    );
                                  }),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Playful Puffy Letter Choices / Success NEXT Button
                            if (_isSuccess)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 34),
                                child: Clay3DButton.primary(
                                  text: _currentIndex < _puzzles.length - 1
                                      ? 'NEXT ➔'
                                      : 'FINISH 🌟',
                                  width: double.infinity,
                                  height: 58,
                                  fontSize: 21,
                                  onTap: _nextPuzzle,
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Wrap(
                                  spacing: 14,
                                  runSpacing: 10,
                                  alignment: WrapAlignment.center,
                                  children: List.generate(_shuffledOptions.length, (idx) {
                                    final opt = _shuffledOptions[idx];
                                    final isHintTarget = _hintActive &&
                                        opt.toUpperCase() == missingLetter;
                                    return _buildPuffyChoiceLetter(
                                      opt,
                                      idx,
                                      isHinted: isHintTarget,
                                    );
                                  }),
                                ),
                              ),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),

                      if (_showStreakCelebration)
                        Positioned(
                          top: 6,
                          left: 16,
                          right: 16,
                          child: IgnorePointer(
                            child: Center(
                              child: StreakComboCelebrationBanner(
                                streakCount: _streak,
                                bonusCoins: _streak % 5 == 0 ? 20 : 5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Bottom Corner Wooden Lightbulb Hint & Orange Speaker Controls (Image 4)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildWoodenCircleButton(
                        icon: Icons.lightbulb_rounded,
                        size: 56,
                        iconColor: const Color(0xFFFDE047),
                        fillColors: const [Color(0xFFFFF8E7), Color(0xFFF3E2C6)],
                        ringColor: const Color(0xFFB56E37),
                        glowColor: const Color(0xFFFACC15),
                        onTap: _useHint,
                      ),
                      _buildWoodenCircleButton(
                        icon: Icons.volume_up_rounded,
                        size: 56,
                        iconColor: const Color(0xFFEA580C),
                        fillColors: const [Color(0xFFFFE7C2), Color(0xFFF7C47E)],
                        ringColor: const Color(0xFFB56E37),
                        onTap: _speakCurrentPuzzle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarHudPill() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerLeft,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 16),
          padding: const EdgeInsets.fromLTRB(26, 6, 16, 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF7E6), Color(0xFFF2D4AC)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFB97845), width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF783F19),
                offset: Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            '$_stars',
            style: GoogleFonts.fredoka(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF92400E),
            ),
          ),
        ),
        const Icon(
          Icons.star_rounded,
          color: Color(0xFFFFB300),
          size: 40,
          shadows: [
            Shadow(color: Color(0xFF78350F), offset: Offset(0, 2), blurRadius: 2),
          ],
        ),
      ],
    );
  }

  Widget _buildWoodenProgressBar(double progress) {
    final clamped = progress.clamp(0.12, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final badgeOffset = (totalWidth - 36) * clamped;
        return SizedBox(
          height: 36,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              // Cream-wooden track
              Container(
                height: 22,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6E3C7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFC1854D), width: 2.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF7C441E),
                      offset: Offset(0, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: clamped,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF5A36),
                          Color(0xFFFF9500),
                          Color(0xFFFFD54F),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Cute clock emblem riding progress tip
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                left: badgeOffset.clamp(0.0, (totalWidth - 34).clamp(0.0, 999.0)),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFFF6D3B), width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.timer_rounded,
                    color: Color(0xFFFF6D3B),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWoodenCircleButton({
    required IconData icon,
    required double size,
    required List<Color> fillColors,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
    Color ringColor = const Color(0xFFF3C693),
    Color? glowColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: fillColors,
          ),
          border: Border.all(color: ringColor, width: 3.5),
          boxShadow: [
            if (glowColor != null)
              BoxShadow(
                color: glowColor.withOpacity(0.45),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            const BoxShadow(
              color: Color(0xFF6B3A18),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: size * 0.52,
          shadows: const [
            Shadow(color: Color(0x554A250B), offset: Offset(0, 1.5), blurRadius: 2),
          ],
        ),
      ),
    );
  }

  /// Playful floating 3D Glossy Letter Block Tiles below the wooden tray (using user's 52 cut-out tiles)
  Widget _buildPuffyChoiceLetter(String text, int index, {bool isHinted = false}) {
    const tilts = [-0.09, 0.07, -0.05, 0.08, -0.07];
    final tilt = tilts[index % tilts.length];
    final isChunk = text.length > 1;

    return KidsLetterBlockTile(
      text: text,
      size: isChunk ? 54 : 64,
      tiltRadians: tilt,
      isHinted: isHinted,
      onTap: () => _onOptionTapped(text),
    );
  }

  Widget _buildStaticLetterTile(String letter, int index) {
    final isChunk = letter.length > 1;
    return KidsLetterBlockTile(
      text: letter,
      size: isChunk ? 52 : 62,
    );
  }

  Widget _buildMissingSlotTile(String text, {required bool isFilled}) {
    final isChunk = text.length > 1;
    final tileW = isChunk ? 76.0 : 62.0;

    if (isFilled) {
      return KidsLetterBlockTile(
        text: text,
        size: isChunk ? 52 : 62,
        glowMode: ClayPillowGlow.rainbow,
      );
    }

    return SizedBox(
      width: tileW,
      height: 62,
      child: CustomPaint(
        painter: _DashedSlotPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DashedSlotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );

    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF7B441D).withOpacity(0.55),
    );

    final path = Path()..addRRect(rect.deflate(2.0));
    const dashLen = 8.0;
    const gapLen = 6.0;
    final paint = Paint()
      ..color = const Color(0xFFFFF2A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = min(distance + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedSlotPainter oldDelegate) => false;
}

/// Full-Screen Sunny Morning Meadow Painter (Image 4):
/// Warm top-right golden sun + clouds + layered 3D green hills + swaying blossoms.
class _MeadowMonsterWorldPainter extends CustomPainter {
  final double swayValue;

  _MeadowMonsterWorldPainter({required this.swayValue});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sky gradient (Crisp Sky Blue top -> Warm Sunlit Meadow Horizon)
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFB3E5FC),
            Color(0xFFE0F7FA),
            Color(0xFFFFF9C4),
          ],
          stops: [0.0, 0.36, 0.60],
        ).createShader(Offset.zero & size),
    );

    // 2. Top-Right Glowing 3D Golden Sun
    final sunCenter = Offset(w * 0.90, h * 0.08);
    canvas.drawCircle(
      sunCenter,
      w * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFEA61).withOpacity(0.55),
            const Color(0xFFFFF59D).withOpacity(0.20),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.42)),
    );
    canvas.drawCircle(
      sunCenter,
      62,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF176), Color(0xFFFBC02D)],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: 62)),
    );

    // 3. Soft White Sky Clouds
    _drawCloud(canvas, Offset(w * 0.14, h * 0.18), 1.0);
    _drawCloud(canvas, Offset(w * 0.40, h * 0.15), 0.72);
    _drawCloud(canvas, Offset(w * 0.88, h * 0.22), 0.90);

    // 4. Rolling Back Emerald Hills
    final backHill = Path()
      ..moveTo(0, h * 0.38)
      ..quadraticBezierTo(w * 0.22, h * 0.28, w * 0.48, h * 0.36)
      ..quadraticBezierTo(w * 0.78, h * 0.29, w, h * 0.36)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF86EFAC), Color(0xFF4ADE80)],
        ).createShader(Rect.fromLTWH(0, h * 0.28, w, h * 0.22)),
    );

    // 5. Lush Foreground Sunlit Meadow
    final frontHill = Path()
      ..moveTo(0, h * 0.45)
      ..quadraticBezierTo(w * 0.50, h * 0.38, w, h * 0.45)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA3E635), Color(0xFF4ADE80), Color(0xFF16A34A)],
          stops: [0.0, 0.42, 1.0],
        ).createShader(Rect.fromLTWH(0, h * 0.38, w, h * 0.62)),
    );

    // 6. Swaying 3D Garden Blossoms (Image 4 sides & bottom corners)
    final sway = (swayValue - 0.5) * 4.5;
    _drawFlower(canvas, Offset(w * 0.08 + sway, h * 0.48), const Color(0xFFFF5252), scale: 1.25);
    _drawFlower(canvas, Offset(w * 0.16 - sway * 0.6, h * 0.52), const Color(0xFFA855F7), scale: 0.9);
    _drawFlower(canvas, Offset(w * 0.06 + sway * 0.5, h * 0.57), const Color(0xFF38BDF8), scale: 0.85);
    _drawFlower(canvas, Offset(w * 0.86 - sway * 0.8, h * 0.52), const Color(0xFF60A5FA), scale: 0.9);
    _drawFlower(canvas, Offset(w * 0.94 + sway, h * 0.50), const Color(0xFFFB7185), scale: 1.2);
    _drawFlower(canvas, Offset(w * 0.84 + sway * 0.5, h * 0.57), const Color(0xFFFACC15), scale: 0.88);
    _drawFlower(canvas, Offset(w * 0.05 + sway * 0.7, h * 0.84), const Color(0xFFC084FC), scale: 1.15);
    _drawFlower(canvas, Offset(w * 0.95 - sway * 0.7, h * 0.83), const Color(0xFFFF6B6B), scale: 1.15);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final p = Paint()..color = Colors.white.withOpacity(0.92);
    canvas.drawCircle(center, 22 * scale, p);
    canvas.drawCircle(center + Offset(-20 * scale, 6 * scale), 15 * scale, p);
    canvas.drawCircle(center + Offset(22 * scale, 6 * scale), 16 * scale, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, 10 * scale),
          width: 58 * scale,
          height: 18 * scale,
        ),
        Radius.circular(10 * scale),
      ),
      p,
    );
  }

  void _drawFlower(Canvas canvas, Offset center, Color petalColor, {double scale = 1.0}) {
    canvas.drawLine(
      Offset(center.dx, center.dy + 2),
      Offset(center.dx, center.dy + 18 * scale),
      Paint()
        ..color = const Color(0xFF15803D)
        ..strokeWidth = 2.6 * scale
        ..strokeCap = StrokeCap.round,
    );
    final pPaint = Paint()..color = petalColor;
    for (int i = 0; i < 5; i++) {
      final angle = i * (2 * pi / 5);
      final px = center.dx + cos(angle) * 6.2 * scale;
      final py = center.dy + sin(angle) * 6.2 * scale;
      canvas.drawCircle(Offset(px, py), 4.2 * scale, pPaint);
    }
    canvas.drawCircle(center, 3.6 * scale, Paint()..color = const Color(0xFFFEF08A));
  }

  @override
  bool shouldRepaint(covariant _MeadowMonsterWorldPainter oldDelegate) =>
      oldDelegate.swayValue != swayValue;
}
