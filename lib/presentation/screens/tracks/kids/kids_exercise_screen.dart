import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../data/models/exercise_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/clay_skeleton_loader.dart';
import '../../../widgets/kids_clay/glass_coach_and_bubbles.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/kids_clay/rocket_progress_bar.dart';
import '../../../widgets/kids_level_milestone_celebration_dialog.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';
import '../../../widgets/rewards/chest_reward_dialog.dart';
import '../../../widgets/rewards/realistic_treasure_chest.dart';

class KidsExerciseScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final String skill;
  final int? initialIndex;
  final int? sliceStart;
  final int? sliceEnd;
  final String? unitTitle;

  const KidsExerciseScreen({
    super.key,
    required this.level,
    required this.skill,
    this.initialIndex,
    this.sliceStart,
    this.sliceEnd,
    this.unitTitle,
  });

  @override
  ConsumerState<KidsExerciseScreen> createState() => _KidsExerciseScreenState();
}

class _KidsExerciseScreenState extends ConsumerState<KidsExerciseScreen>
    with SingleTickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  List<ExerciseModel> _exercises = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  int _hearts = 3;
  int _starsEarnedSession = 0;
  int _consecutiveCorrect = 0;
  int _wrongAttemptsOnQuestion = 0;
  bool _showGlassCoach = true;
  bool _showStreakCelebration = false;
  int _lastStreakBonusCoins = 0;

  // Answer states
  String? _selectedOption;
  List<String> _assembledTiles = [];
  List<String> _availableTiles = [];
  String _spokenText = '';
  double _spokenScore = 0.0;
  bool _isListening = false;

  // Verdict state
  bool? _isCorrect; // null: answering, true: correct, false: wrong
  bool _isSpeakingTts = false;
  bool _isProceeding = false;
  final Map<String, List<String>> _shuffledOptionsCache = {};
  final TextEditingController _textInputCtrl = TextEditingController();

  List<String> _getShuffledOptions(ExerciseModel ex) {
    if (!_shuffledOptionsCache.containsKey(ex.id)) {
      List<String> raw = [];
      try {
        if (ex.optionsJson != null) {
          raw = List<String>.from(jsonDecode(ex.optionsJson!));
        }
      } catch (_) {}
      if (raw.isEmpty) {
        raw = [ex.correctAnswer, 'Cat', 'Bird', 'Sun'];
      }
      // Guarantee the options are randomly ordered every single time!
      raw.shuffle(Random());
      _shuffledOptionsCache[ex.id] = raw;
    }
    return _shuffledOptionsCache[ex.id]!;
  }

  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _loadExercises();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _textInputCtrl.dispose();
    _speechService.stopTts();
    _speechService.stopListening();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    final curriculumRepo = ref.read(curriculumRepositoryProvider);
    final fullList = await curriculumRepo.getExercises(widget.level.id, skill: widget.skill);

    List<ExerciseModel> list = fullList;
    if (widget.sliceStart != null && widget.sliceEnd != null && fullList.isNotEmpty) {
      final start = widget.sliceStart!.clamp(0, fullList.length - 1);
      final end = widget.sliceEnd!.clamp(start + 1, fullList.length);
      list = fullList.sublist(start, end);
    }

    final lvlNum = widget.level.levelNumber;
    final skillKey = widget.skill.toLowerCase();
    final savedIdx = widget.sliceStart != null
        ? (widget.initialIndex ?? 0)
        : (widget.initialIndex ??
            KidsStateManager.instance.getActivityIndex(lvlNum, 'skill_quiz_$skillKey'));

    if (mounted) {
      setState(() {
        _exercises = list;
        _isLoading = false;
        _currentIndex = list.isNotEmpty ? savedIdx.clamp(0, list.length - 1) : 0;
        _setupCurrentExercise();
      });
      _saveResumePosition();
    }
  }

  void _saveResumePosition() {
    if (_exercises.isEmpty) return;
    final lvlNum = widget.level.levelNumber;
    final skillKey = widget.skill.toLowerCase();
    final niceSkill = skillKey == 'reading'
        ? 'Quiz'
        : '${skillKey[0].toUpperCase()}${skillKey.substring(1)}';
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvlNum,
      activityType: 'skill_quiz',
      skill: skillKey,
      itemIndex: _currentIndex,
      label: 'Lv.$lvlNum $niceSkill Q${_currentIndex + 1}',
    );
  }

  void _setupCurrentExercise() {
    _selectedOption = null;
    _isCorrect = null;
    _wrongAttemptsOnQuestion = 0;
    _spokenText = '';
    _spokenScore = 0.0;
    _isListening = false;
    _textInputCtrl.clear();

    if (_exercises.isEmpty || _currentIndex >= _exercises.length) return;
    final ex = _exercises[_currentIndex];

    // Setup writing tiles
    if (widget.skill.toLowerCase() == 'writing') {
      final answer = ex.correctAnswer.trim();
      List<String> pieces;
      if (answer.contains(' ')) {
        pieces = answer.split(' ');
      } else {
        pieces = answer.split('');
      }
      _availableTiles = List.from(pieces)..shuffle(Random(42));
      _assembledTiles = [];
    }

    // Audio will ONLY play when child explicitly presses the speaker button
  }

  String _getTargetSpokenText(ExerciseModel ex) {
    final skill = widget.skill.toLowerCase();
    if (skill == 'speaking') {
      return ex.correctAnswer.trim();
    }
    if (skill == 'reading') {
      if (ex.audioText != null && ex.audioText!.trim().split(' ').length > 2) {
        return ex.audioText!.trim();
      }
      return ex.correctAnswer.trim();
    }
    // Listening and writing:
    // If audioText is 1 or 2 words (like a target word or letter sound), use it.
    // If audioText is a long sentence while the question is asking for a word, speak the word!
    final audio = (ex.audioText ?? '').trim();
    final ans = ex.correctAnswer.trim();
    if (audio.isNotEmpty && audio.split(' ').length <= 2) {
      return audio;
    }
    return ans;
  }

  Future<void> _playAudio(String text, {bool slow = false}) async {
    if (!mounted) return;
    await _speechService.stopTts();
    if (!mounted) return;
    setState(() => _isSpeakingTts = true);
    await _speechService.speak(text, slow: slow);
    if (mounted) setState(() => _isSpeakingTts = false);
  }

  Future<void> _startVoiceRecognition(String target) async {
    if (_isListening) {
      await _speechService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    setState(() {
      _isListening = true;
      _spokenText = 'Listening...';
    });

    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    await _speechService.startListening(
      onResult: (words) {
        if (!mounted) return;
        final score = _speechService.computePronunciationScore(target, words);
        setState(() {
          _spokenText = words;
          _spokenScore = score;
        });
      },
    );

    // Auto stop listening after 4.5s
    Future.delayed(const Duration(milliseconds: 4500), () {
      if (mounted && _isListening) {
        _speechService.stopListening();
        setState(() => _isListening = false);
      }
    });
  }

  void _selectOptionAndAutoCheck(String opt, ExerciseModel currentEx) async {
    if (_isProceeding) return;
    setState(() => _selectedOption = opt);
    final isRight = opt.trim().toLowerCase() == currentEx.correctAnswer.trim().toLowerCase();

    // Immediately stop any active TTS sound to avoid audio race condition
    await _speechService.stopTts();

    if (isRight) {
      final newStreak = _consecutiveCorrect + 1;
      final hitFiveStreak = newStreak > 0 && newStreak % 5 == 0;
      final hitCombo = hitFiveStreak || (newStreak > 0 && newStreak % 3 == 0);
      final bonusCoins = hitFiveStreak ? 20 : (hitCombo ? 5 : 2);
      final earnedStars = hitFiveStreak ? 15 : 5;
      setState(() {
        _isCorrect = true;
        _consecutiveCorrect = newStreak;
        _starsEarnedSession += earnedStars;
        _lastStreakBonusCoins = bonusCoins;
        if (hitCombo) _showStreakCelebration = true;
      });
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}

      KidsStateManager.instance.incrementSolvedQuestions(widget.level.levelNumber);
      KidsStateManager.instance.addExplorerCoins(bonusCoins);
      KidsStateManager.instance.addStarsToChestPool(earnedStars);
      if (hitFiveStreak) {
        OfflineSoundEffects.instance.play(KidsSfx.streak);
      } else if (hitCombo) {
        OfflineSoundEffects.instance.play(KidsSfx.star);
      } else {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
      }

      if (hitFiveStreak && _currentIndex < _exercises.length - 1) {
        await Future.delayed(const Duration(milliseconds: 850));
        if (!mounted) return;
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => EpicChestOpeningDialog(
            autoOpen: true,
            payload: ChestRewardPayload(
              tier: ChestTier.bronze,
              title: 'STREAK BONUS CHEST! 🔥',
              subtitle: '$newStreak Correct Answers in a Row!',
              coins: 25,
              stars: 10,
            ),
          ),
        );
        await KidsStateManager.instance.addExplorerCoins(25);
        await KidsStateManager.instance.addStarsToChestPool(10);
        ref.read(sessionProvider.notifier).awardStars(10);
        if (mounted) {
          setState(() => _showStreakCelebration = false);
          _proceedNext();
        }
        return;
      }

      // Allow chime feedback without TTS celebration voiceover
      final delayMs = hitCombo ? 1250 : 850;
      Future.delayed(Duration(milliseconds: delayMs), () {
        if (mounted && _isCorrect == true && !_isProceeding) {
          setState(() => _showStreakCelebration = false);
          _proceedNext();
        }
      });
    } else {
      setState(() {
        _isCorrect = false;
        _consecutiveCorrect = 0;
        _wrongAttemptsOnQuestion++;
        _showStreakCelebration = false;
        if (_hearts > 1) _hearts--;
      });
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}

      OfflineSoundEffects.instance.play(KidsSfx.oops);
      KidsStateManager.instance.recordMistake(
        levelNumber: widget.level.levelNumber,
        skill: widget.skill,
        question: currentEx.promptText,
        chosenAnswer: opt,
        correctAnswer: currentEx.correctAnswer,
        tip:
            'Focus carefully on the question clue and sound out "${currentEx.correctAnswer}".',
      );

      if (_wrongAttemptsOnQuestion >= 2 && mounted) {
        RepeatedMistakeDialog.show(
          context,
          questionText: currentEx.promptText,
          chosenAnswer: opt,
          remainingTries: _hearts.clamp(1, 3),
          explanationText:
              'Tap the blue speaker icon to listen carefully, then compare each letter/picture with "${currentEx.promptText}".',
        );
      }

      // Reset error state peacefully after 2 full seconds so child has time to learn
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted && _isCorrect == false) {
          setState(() {
            _isCorrect = null;
          });
        }
      });
    }
  }

  void _checkAnswer() async {
    if (_exercises.isEmpty || _isProceeding) return;
    final currentEx = _exercises[_currentIndex];
    bool correct = false;

    await _speechService.stopTts();

    final skill = widget.skill.toLowerCase();
    if (skill == 'listening' || skill == 'reading') {
      if (_selectedOption == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF0284C7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            duration: const Duration(milliseconds: 1400),
            content: Text(
              'Tap a colorful answer card first! 👆',
              style: GoogleFonts.fredoka(color: Colors.white, fontSize: 13.5),
            ),
          ),
        );
        return;
      }
      correct = _selectedOption!.trim().toLowerCase() ==
          currentEx.correctAnswer.trim().toLowerCase();
    } else if (skill == 'speaking') {
      correct = _spokenScore >= 0.50; // Encouraging threshold for young children
    } else if (skill == 'writing') {
      final typed = _textInputCtrl.text.trim().toLowerCase();
      final assembled = currentEx.correctAnswer.contains(' ')
          ? _assembledTiles.join(' ')
          : _assembledTiles.join('');
      correct = (typed.isNotEmpty && typed == currentEx.correctAnswer.trim().toLowerCase()) ||
          assembled.trim().toLowerCase() == currentEx.correctAnswer.trim().toLowerCase();
    }

    if (correct) {
      final newStreak = _consecutiveCorrect + 1;
      final hitFiveStreak = newStreak > 0 && newStreak % 5 == 0;
      final hitCombo = hitFiveStreak || (newStreak > 0 && newStreak % 3 == 0);
      final bonusCoins = hitFiveStreak ? 20 : (hitCombo ? 5 : 2);
      final earnedStars = hitFiveStreak ? 15 : 5;
      KidsStateManager.instance.incrementSolvedQuestions(widget.level.levelNumber);
      KidsStateManager.instance.addExplorerCoins(bonusCoins);
      KidsStateManager.instance.addStarsToChestPool(earnedStars);
      setState(() {
        _isCorrect = true;
        _consecutiveCorrect = newStreak;
        _starsEarnedSession += earnedStars;
        _lastStreakBonusCoins = bonusCoins;
        if (hitCombo) _showStreakCelebration = true;
      });
      if (hitFiveStreak) {
        OfflineSoundEffects.instance.play(KidsSfx.streak);
      } else if (hitCombo) {
        OfflineSoundEffects.instance.play(KidsSfx.star);
      } else {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
      }
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}
      if (hitFiveStreak) {
        if (_currentIndex < _exercises.length - 1) {
          Future.delayed(const Duration(milliseconds: 520), () async {
            if (!mounted) return;
            await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (_) => EpicChestOpeningDialog(
                autoOpen: true,
                payload: ChestRewardPayload(
                  tier: ChestTier.bronze,
                  title: 'STREAK BONUS CHEST! 🔥',
                  subtitle: '$newStreak Correct Answers in a Row!',
                  coins: 25,
                  stars: 10,
                ),
              ),
            );
            await KidsStateManager.instance.addExplorerCoins(25);
            await KidsStateManager.instance.addStarsToChestPool(10);
            ref.read(sessionProvider.notifier).awardStars(10);
          });
        }
      }
    } else {
      final attemptStr = widget.skill.toLowerCase() == 'writing'
          ? _textInputCtrl.text.trim()
          : (_selectedOption ?? _spokenText);
      setState(() {
        _isCorrect = false;
        _consecutiveCorrect = 0;
        _wrongAttemptsOnQuestion++;
        _showStreakCelebration = false;
        if (_hearts > 1) {
          _hearts--;
        }
      });
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}
      OfflineSoundEffects.instance.play(KidsSfx.oops);
      KidsStateManager.instance.recordMistake(
        levelNumber: widget.level.levelNumber,
        skill: widget.skill,
        question: currentEx.promptText,
        chosenAnswer: attemptStr,
        correctAnswer: currentEx.correctAnswer,
        tip:
            'Look at each sound segment in "${currentEx.correctAnswer}" and try once more.',
      );
      if (_wrongAttemptsOnQuestion >= 2 && mounted) {
        RepeatedMistakeDialog.show(
          context,
          questionText: currentEx.promptText,
          chosenAnswer: attemptStr,
          remainingTries: _hearts.clamp(1, 3),
          explanationText:
              'Look carefully at the question clue above and use the speaker icon if needed before tapping CHECK ANSWER.',
        );
      }
    }
  }

  Future<void> _proceedNext() async {
    if (_isProceeding) return;
    _isProceeding = true;

    // Cut off any active speech so sounds NEVER overlap into the next question
    await _speechService.stopTts();

    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _showStreakCelebration = false;
        _setupCurrentExercise();
      });
      _saveResumePosition();
      _isProceeding = false;
    } else {
      // Completed all questions in the slice or full level
      try {
        final session = ref.read(sessionProvider);
        final progressRepo = ref.read(progressRepositoryProvider);
        final userId = session.user?.id ?? 'guest';

        if (widget.sliceStart != null) {
          final totalStars = _starsEarnedSession + 10;
          ref.read(sessionProvider.notifier).awardStars(totalStars);
          await KidsStateManager.instance.addExplorerCoins(25);
          await KidsStateManager.instance.addStarsToChestPool(totalStars);
          OfflineSoundEffects.instance.play(KidsSfx.streak);
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => EpicSkillVictoryDialog(
                title: 'FANTASTIC QUEST! 🌟',
                subtitle:
                    'You mastered "${widget.unitTitle ?? widget.skill}" in ${widget.level.title}!',
                starsEarned: totalStars,
                coinsEarned: 25,
                onDone: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                },
              ),
            );
          }
          return;
        }

        final totalStars = _starsEarnedSession + 10;
        final result = await progressRepo.completeSkillAndCheckLevelUnlock(
          userId: userId,
          levelId: widget.level.id,
          track: 'kids',
          levelNumber: widget.level.levelNumber,
          skill: widget.skill,
          score: 100,
          starsEarned: totalStars,
        );
        ref.read(sessionProvider.notifier).updateUser(result.updatedUser);
        await KidsStateManager.instance.addExplorerCoins(result.isLevelUnlocked ? 75 : 25);
        await KidsStateManager.instance.addStarsToChestPool(totalStars);

        // Reset saved question index upon finishing so replay starts cleanly from Q1
        await KidsStateManager.instance.setActivityIndex(
          widget.level.levelNumber,
          'skill_quiz_${widget.skill.toLowerCase()}',
          0,
        );

        OfflineSoundEffects.instance.play(KidsSfx.streak);

        if (mounted) {
          if (result.isLevelUnlocked) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => KidsLevelMilestoneCelebrationDialog(
                level: widget.level,
                nextLevelNumber: result.newLevelNumber ?? (widget.level.levelNumber + 1),
                starsEarned: _starsEarnedSession + 50,
                coinsEarned: 75,
                onContinueToNextLevel: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                },
                onBackToMap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                  Navigator.of(context).pop();
                },
              ),
            );
          } else {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => EpicSkillVictoryDialog(
                title: 'FANTASTIC QUEST! 🌟',
                subtitle:
                    'You mastered the "${widget.skill}" challenge in ${widget.level.title}!',
                starsEarned: totalStars,
                coinsEarned: 25,
                onDone: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                },
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('[KidsExerciseScreen] completion fallback: $e');
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } finally {
        _isProceeding = false;
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F8FD),
        body: AcademyLoadingSkeleton(label: 'Loading Fun Questions...'),
      );
    }

    if (_exercises.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F8FD),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Text(
            'No exercises available currently',
            style: GoogleFonts.fredoka(fontSize: 16, color: const Color(0xFF64748B)),
          ),
        ),
      );
    }

    final currentEx = _exercises[_currentIndex];
    final totalCount = _exercises.length;

    return Scaffold(
      backgroundColor: const Color(0xFF81D4FA),
      body: Stack(
        children: [
          // Image 3 Exact Sky Backdrop (Bright Sky Blue curving gently down behind Cream Board)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4FC3F7),
                    Color(0xFF81D4FA),
                    Color(0xFFFFF8E8),
                  ],
                  stops: [0.0, 0.34, 0.56],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // 1. Top HUD Bar (Image 3 exact: Cream-Ringed Red X + Rocket Rainbow Bar + 3 Glossy Hearts)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          try {
                            HapticFeedback.lightImpact();
                          } catch (_) {}
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 46,
                          height: 46,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4DE),
                            shape: BoxShape.circle,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF7CB7DB),
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFF6B6B), Color(0xFFD92B2B)],
                              ),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      Expanded(
                        child: RocketProgressBar(
                          progress: totalCount > 0
                              ? ((_currentIndex + 1) / totalCount).clamp(0.0, 1.0)
                              : 0.0,
                          height: 18,
                          onChestTap: () {
                            final remaining = (totalCount - (_currentIndex + 1)).clamp(0, 99);
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: const Color(0xFFB45309),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                content: Text(
                                  remaining == 0
                                      ? 'Finish this question to claim your Treasure Chest! 🎁'
                                      : '$remaining more question${remaining == 1 ? '' : 's'} to unlock the Quest Chest! 🎁',
                                  style: GoogleFonts.fredoka(color: Colors.white),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),

                      // 3 Shiny Red 3D Hearts floating on sky (Image 3!)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (hIdx) {
                          final isAlive = hIdx < _hearts;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1.5),
                            child: Icon(
                              isAlive
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 22,
                              color: isAlive
                                  ? const Color(0xFFFF3B5C)
                                  : Colors.white.withOpacity(0.55),
                              shadows: const [
                                Shadow(
                                  color: Color(0x55880E4F),
                                  offset: Offset(0, 2),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                // 2. Scrollable Hero Peeking Fox + Bubble + Large Cream Cushion Board
                Expanded(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, anim) {
                            return FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.04, 0),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey('kids_quest_$_currentIndex'),
                            child: Column(
                              children: [
                                // Image 3: Fox peeking warmly beside Cream Speech Bubble & Blue Speaker
                                _buildClayQuestCard(currentEx),
                                const SizedBox(height: 6),

                                // Outer Cushioned Cream Board holding 2x2 Pillow Cards!
                                ClayCreamBoard(
                                  borderRadius: 34,
                                  padding: const EdgeInsets.all(14),
                                  child: _buildExerciseInteractiveStage(currentEx),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Temporary Glass Coach Tip on Question #1 only
                      if (_showGlassCoach && _currentIndex == 0)
                        Positioned(
                          top: 8,
                          left: 14,
                          right: 14,
                          child: FloatingGlassCoachOverlay(
                            title: 'Quick Tip ✨',
                            message: KidsStateManager.instance.personalizedMessage(
                              'Read the question card or tap the blue speaker, then pick your answer!',
                            ),
                            visible: _showGlassCoach,
                            onDismiss: () {
                              if (mounted) {
                                setState(() => _showGlassCoach = false);
                              }
                            },
                          ),
                        ),

                      // Floating Streak Combo Celebration Banner!
                      if (_showStreakCelebration)
                        Positioned(
                          top: 8,
                          left: 16,
                          right: 16,
                          child: IgnorePointer(
                            child: Center(
                              child: StreakComboCelebrationBanner(
                                streakCount: _consecutiveCorrect,
                                bonusCoins: _lastStreakBonusCoins,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // 3. Verdict & Chunky Glossy Green NEXT Action
                _buildBottomActionPanel(currentEx),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClayQuestCard(ExerciseModel currentEx) {
    final targetSpoken = _getTargetSpokenText(currentEx);
    final showHighlightedWord = widget.skill.toLowerCase() == 'listening' &&
        targetSpoken.length <= 12 &&
        !currentEx.promptText.contains('"');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Customized Interactive Explorer Mascot (`Trixie` / `Leo` / `Bloop` + Outfits!)
        SizedBox(
          width: 96,
          height: 112,
          child: ActiveExplorerAvatar(
            width: 96,
            height: 112,
            isHappy: _isCorrect == true,
            isThinking: _isCorrect == false,
            showNameBadge: false,
          ),
        ),
        const SizedBox(width: 4),

        // Image 3 Exact Cream 3D Speech Bubble + Integrated Glossy Blue Audio Circle
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ClaySpeechBubble(
              prefixText: currentEx.promptText,
              highlightedWord: showHighlightedWord ? targetSpoken : null,
              subtitleText: (currentEx.audioText != null &&
                      currentEx.audioText!.isNotEmpty)
                  ? 'Tap sound to hear 🔊'
                  : null,
              isSpeaking: _isSpeakingTts,
              onAudioTap: () => _playAudio(targetSpoken),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseInteractiveStage(ExerciseModel ex) {
    final skill = widget.skill.toLowerCase();

    if (skill == 'speaking') {
      return _buildSpeakingMechanic(ex);
    } else if (skill == 'reading') {
      return _buildReadingMechanic(ex);
    } else if (skill == 'writing') {
      return _buildWritingMechanic(ex);
    } else {
      return _buildListeningMechanic(ex);
    }
  }

  // 1. Listening & Reading Choice Cards: responsive wrap so long sentences & words never clip!
  Widget _buildListeningMechanic(ExerciseModel ex) {
    final options = _getShuffledOptions(ex);
    final hasLongSentenceOption =
        options.any((o) => o.trim().length > 16 || o.trim().contains(' '));
    final hasAnyImage =
        options.any((o) => _getPhonicsItemAsset(o) != null);

    if (hasLongSentenceOption && !hasAnyImage) {
      return Column(
        children: [
          for (int idx = 0; idx < min(options.length, 4); idx++) ...[
            if (idx > 0) const SizedBox(height: 10),
            Builder(builder: (context) {
              final opt = options[idx];
              final isSelected = _selectedOption == opt;
              final isAnswerCorrect = isSelected && _isCorrect == true;
              final isAnswerWrong = isSelected && _isCorrect == false;
              final isHint = _hearts <= 1 &&
                  opt.trim().toLowerCase() ==
                      ex.correctAnswer.trim().toLowerCase();
              final glowMode = isAnswerCorrect
                  ? ClayPillowGlow.rainbow
                  : (isAnswerWrong
                      ? ClayPillowGlow.coral
                      : (isHint
                          ? ClayPillowGlow.gold
                          : (isSelected
                              ? ClayPillowGlow.rainbow
                              : ClayPillowGlow.none)));
              return ClayPillowCard(
                width: double.infinity,
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                glowMode: glowMode,
                onTap: () {
                  if (_isCorrect == true || _isProceeding) return;
                  _selectOptionAndAutoCheck(opt, ex);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        opt,
                        softWrap: true,
                        style: GoogleFonts.fredoka(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isAnswerCorrect
                              ? const Color(0xFF15803D)
                              : const Color(0xFF4E2A12),
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (isAnswerCorrect) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 22,
                        color: Color(0xFF16A34A),
                      ),
                    ] else if (isAnswerWrong) ...[
                      const SizedBox(width: 8),
                      const Text('🥺', style: TextStyle(fontSize: 20)),
                    ],
                  ],
                ),
              );
            }),
          ],
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: min(options.length, 4),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: hasAnyImage ? 0.94 : 1.04,
      ),
      itemBuilder: (context, idx) {
        final opt = options[idx];
        final isSelected = _selectedOption == opt;
        final isAnswerCorrect = isSelected && _isCorrect == true;
        final isAnswerWrong = isSelected && _isCorrect == false;
        final isHint = _hearts <= 1 &&
            opt.trim().toLowerCase() == ex.correctAnswer.trim().toLowerCase();
        final phonicsAsset = _getPhonicsItemAsset(opt);

        final glowMode = isAnswerCorrect
            ? ClayPillowGlow.rainbow
            : (isAnswerWrong
                ? ClayPillowGlow.coral
                : (isHint
                    ? ClayPillowGlow.gold
                    : (isSelected ? ClayPillowGlow.rainbow : ClayPillowGlow.none)));

        final isSingleOrDoubleGlyph =
            phonicsAsset == null && opt.trim().length <= 2;

        return ClayPillowCard(
          borderRadius: 24,
          padding: EdgeInsets.fromLTRB(
            10,
            10,
            10,
            isSingleOrDoubleGlyph ? 10 : 8,
          ),
          glowMode: glowMode,
          onTap: () {
            if (_isCorrect == true || _isProceeding) return;
            _selectOptionAndAutoCheck(opt, ex);
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: phonicsAsset != null
                              ? Image.asset(
                                  phonicsAsset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => opt.length <= 2
                                      ? KidsGlossyLetterGlyph(text: opt, size: 58)
                                      : ClayPuffyLetter(
                                          text: opt,
                                          fontSize: opt.length <= 2 ? 32 : 20,
                                        ),
                                )
                              : (isSingleOrDoubleGlyph
                                  ? KidsGlossyLetterGlyph(
                                      text: opt,
                                      size: opt.trim().length == 1 ? 62 : 52,
                                    )
                                  : ClayPuffyLetter(
                                      text: opt,
                                      fontSize: opt.length <= 3 ? 25 : 18,
                                    )),
                        ),
                      ),
                    ),
                  ),
                  if (!isSingleOrDoubleGlyph)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, left: 2, right: 2),
                      child: Text(
                        opt.toUpperCase(),
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: GoogleFonts.fredoka(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isAnswerCorrect
                              ? const Color(0xFF15803D)
                              : const Color(0xFF4E2A12),
                          height: 1.15,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                ],
              ),

              if (isAnswerWrong)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFDA4AF), width: 1.8),
                    ),
                    child: const Text('🥺', style: TextStyle(fontSize: 18)),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1.05, 1.05),
                        duration: 320.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeOut(delay: 1400.ms, duration: 350.ms),
                ),

              if (isAnswerCorrect)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 22,
                    color: Color(0xFF16A34A),
                  ),
                ),
            ],
          ),
        )
            .animate(delay: (idx * 65).ms)
            .scale(
              begin: const Offset(0.88, 0.88),
              duration: 320.ms,
              curve: Curves.easeOutBack,
            )
            .fadeIn(duration: 240.ms);
      },
    );
  }

  String? _getPhonicsItemAsset(String opt) {
    final lower = opt.toLowerCase().trim();
    // Complete verified asset map across Levels 1-5 (no missing/broken PNGs)
    const knownWords = {
      'alligator', 'apple', 'badge', 'bag', 'ball', 'bank', 'bat', 'bear', 'bed',
      'bee', 'bell', 'belt', 'bib', 'bike', 'bin', 'bird', 'blanket', 'blue',
      'boat', 'boil', 'bone', 'book', 'bow', 'boy', 'bread', 'bridge', 'bug',
      'bun', 'cake', 'can', 'cap', 'car', 'cat', 'chair', 'chick', 'circus',
      'city', 'claw', 'clock', 'cloud', 'coat', 'coin', 'comb', 'corn', 'cow',
      'crab', 'cub', 'cube', 'cup', 'desk', 'dog', 'dolphin', 'drum', 'duck',
      'egg', 'elephant', 'fan', 'farm', 'fig', 'fin', 'fish', 'five', 'flag',
      'fly', 'frog', 'fruit', 'game', 'gate', 'gem', 'ghost', 'gift', 'giraffe',
      'girl', 'glass', 'glue', 'goat', 'grapes', 'hat', 'hay', 'hen', 'hive',
      'hop', 'horse', 'house', 'hut', 'igloo', 'jam', 'jet', 'jug', 'juice',
      'kangaroo', 'key', 'kid', 'kite', 'knight', 'lake', 'lamb', 'lamp', 'leaf',
      'lid', 'light', 'lime', 'lion', 'mail', 'map', 'monkey', 'moon', 'mop',
      'mouse', 'mug', 'mule', 'nest', 'net', 'nib', 'night', 'nurse', 'nut',
      'octopus', 'ostrich', 'owl', 'pan', 'panda', 'park', 'peach', 'pencil',
      'phone', 'pie', 'pig', 'pin', 'pine', 'plane', 'point', 'pond', 'pop',
      'pot', 'pup', 'purse', 'queen', 'quilt', 'rabbit', 'rain', 'ram', 'rat',
      'ring', 'robot', 'rope', 'rose', 'royal', 'rug', 'saw', 'seal', 'sheep',
      'shell', 'ship', 'six', 'sky', 'slide', 'snail', 'snow', 'soap', 'spider',
      'spoon', 'star', 'straw', 'sub', 'sun', 'swan', 'sweater', 'swing',
      'tape', 'tent', 'three', 'tie', 'tiger', 'top', 'town', 'toy', 'train',
      'tray', 'tree', 'truck', 'tub', 'tube', 'turtle', 'umbrella', 'van',
      'violin', 'watch', 'wave', 'web', 'whale', 'wheel', 'whistle', 'wig',
      'wrap', 'wreath', 'xylophone', 'yo-yo', 'zebra', 'zip',
    };
    if (knownWords.contains(lower)) {
      return 'assets/phonics/items/$lower.png';
    }
    return null;
  }

  // 2. Speaking Mechanic inside Cream Pillow Card
  Widget _buildSpeakingMechanic(ExerciseModel ex) {
    return ClayPillowCard(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      glowMode: _isListening ? ClayPillowGlow.coral : ClayPillowGlow.none,
      child: Column(
        children: [
          Text(
            'Read this word loudly & clearly:',
            style: GoogleFonts.fredoka(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8B6540),
            ),
          ),
          const SizedBox(height: 8),
          ClayPuffyLetter(
            text: ex.correctAnswer,
            fontSize: 34,
          ),
          const SizedBox(height: 16),

          GestureDetector(
            onTap: () => _startVoiceRecognition(ex.correctAnswer),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _isListening
                      ? const [Color(0xFFFF4D6D), Color(0xFFE11D48)]
                      : const [Color(0xFF4ADE80), Color(0xFF16A34A)],
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: (_isListening ? const Color(0xFFFF4D6D) : const Color(0xFF16A34A))
                        .withOpacity(0.4),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                size: 38,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _isListening ? 'Speak now into microphone...' : 'Tap Mic & Say Word',
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _isListening ? const Color(0xFFFF4D6D) : const Color(0xFF15803D),
            ),
          ),

          if (_spokenText.isNotEmpty && _spokenText != 'Listening...') ...[
            const SizedBox(height: 14),
            ClayPillowCard(
              borderRadius: 16,
              showInnerNest: false,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  Text(
                    'Heard: "$_spokenText"',
                    style: GoogleFonts.fredoka(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4E2A12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Accuracy: ${(_spokenScore * 100).toInt()}% Match',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _spokenScore >= 0.65 ? const Color(0xFF10B981) : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 3. Reading Mechanic: Interactive Word Tap-to-Pronounce in Pillow Cards + Choices
  Widget _buildReadingMechanic(ExerciseModel ex) {
    final passage = ex.audioText ?? ex.promptText;
    final words = passage.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final isMultiWordPassage = words.length >= 3;

    return Column(
      children: [
        if (isMultiWordPassage) ...[
          ClayPillowCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(14),
            showInnerNest: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.touch_app_rounded, size: 16, color: Color(0xFF0284C7)),
                    const SizedBox(width: 6),
                    Text(
                      'Tap any word to hear pronunciation:',
                      style: GoogleFonts.fredoka(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7A4B22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: words.map((w) {
                    return ClayPillowCard(
                      borderRadius: 14,
                      showInnerNest: false,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      onTap: () => _playAudio(w),
                      child: Text(
                        w,
                        style: GoogleFonts.fredoka(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4E2A12),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        _buildListeningMechanic(ex),
      ],
    );
  }

  // 4. Writing Mechanic: Pillow Cream Board & Puffy Letter Pool
  Widget _buildWritingMechanic(ExerciseModel ex) {
    final ans = ex.correctAnswer.trim();
    String missingClue = ans;
    if (ans.length == 3) {
      missingClue = '${ans[0].toUpperCase()}  _  ${ans[2].toLowerCase()}';
    } else if (ans.length >= 4) {
      missingClue = '${ans.substring(0, 2).toUpperCase()}  _ _  ${ans.substring(ans.length - 1).toLowerCase()}';
    }

    return ClayPillowCard(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ClayPillowCard(
            borderRadius: 18,
            glowMode: ClayPillowGlow.gold,
            showInnerNest: false,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.spellcheck_rounded, size: 20, color: Color(0xFF9333EA)),
                const SizedBox(width: 8),
                Text(
                  missingClue,
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF4E2A12),
                    letterSpacing: 3.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Type the word or tap puffy letters below:',
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8B6540),
            ),
          ),
          const SizedBox(height: 10),

          ClayPillowCard(
            borderRadius: 18,
            showInnerNest: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: TextField(
              controller: _textInputCtrl,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.words,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF4E2A12),
                letterSpacing: 2.0,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Type word here ⌨️',
                hintStyle: GoogleFonts.fredoka(
                  fontSize: 13.5,
                  color: const Color(0xFFA38866),
                  fontWeight: FontWeight.w500,
                ),
                suffixIcon: _textInputCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          setState(() => _textInputCtrl.clear());
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() {});
                if (val.trim().toLowerCase() == ans.toLowerCase()) {
                  _checkAnswer();
                }
              },
            ),
          ),
          const SizedBox(height: 14),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _availableTiles.map((tile) {
              void handleTap() {
                if (_isCorrect != null) return;
                setState(() {
                  _textInputCtrl.text += tile;
                  if (_textInputCtrl.text.trim().toLowerCase() == ans.toLowerCase()) {
                    _checkAnswer();
                  }
                });
              }

              if (tile.length <= 2 && RegExp(r'^[A-Za-z]+$').hasMatch(tile)) {
                return KidsLetterBlockTile(
                  text: tile,
                  size: 52,
                  onTap: handleTap,
                );
              }

              return ClayPillowCard(
                borderRadius: 16,
                showInnerNest: false,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                onTap: handleTap,
                child: ClayPuffyLetter(
                  text: tile,
                  fontSize: 22,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Bottom Verdict & Glossy Green 3D NEXT CTA (Image 3 exact!)
  Widget _buildBottomActionPanel(ExerciseModel ex) {
    final hasVerdict = _isCorrect != null;
    final isSuccess = _isCorrect == true;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      color: const Color(0xFFFFF8E8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasVerdict)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: isSuccess
                  ? AnswerSuccessFeedbackCard(
                      earnedStars: _consecutiveCorrect >= 5 ? 15 : 5,
                      bonusCoins: _lastStreakBonusCoins,
                      headline: KidsStateManager.instance.personalizedMessage(
                        'Awesome! Right answer!',
                      ),
                    )
                  : ClayPillowCard(
                      borderRadius: 18,
                      showInnerNest: false,
                      glowMode: ClayPillowGlow.coral,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const BuddyPortraitBadge(
                            size: 40,
                            borderColor: Color(0xFFFDA4AF),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              KidsStateManager.instance.personalizedMessage(
                                'Not quite yet — try again or look closely at the clue!',
                              ),
                              softWrap: true,
                              style: GoogleFonts.fredoka(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
            child: KeyedSubtree(
              key: ValueKey('cta_${hasVerdict}_$isSuccess'),
              child: Clay3DButton(
                text: hasVerdict
                    ? (isSuccess
                        ? (_currentIndex >= _exercises.length - 1 ? 'COMPLETE 🎉' : 'NEXT')
                        : 'TRY AGAIN 🔄')
                    : 'CHECK ANSWER',
                width: double.infinity,
                height: 54,
                fontSize: 19,
                borderRadius: 28,
                surfaceColor: hasVerdict
                    ? (isSuccess ? const Color(0xFF58CC02) : const Color(0xFFFF4D6D))
                    : const Color(0xFF58CC02),
                lipColor: hasVerdict
                    ? (isSuccess ? const Color(0xFF3F9A00) : const Color(0xFFBE123C))
                    : const Color(0xFF3F9A00),
                onTap: () {
                  if (hasVerdict) {
                    if (isSuccess) {
                      _proceedNext();
                    } else {
                      setState(() => _setupCurrentExercise());
                    }
                  } else {
                    _checkAnswer();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
