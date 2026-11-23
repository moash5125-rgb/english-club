import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/exercise_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/rocket_progress_bar.dart';
import '../../../widgets/kids_level_milestone_celebration_dialog.dart';
import '../../../widgets/living_kids_background.dart';

class KidsExerciseScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final String skill;

  const KidsExerciseScreen({
    super.key,
    required this.level,
    required this.skill,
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
  final TextEditingController _textInputCtrl = TextEditingController();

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
    final list = await curriculumRepo.getExercises(widget.level.id, skill: widget.skill);

    if (mounted) {
      setState(() {
        _exercises = list;
        _isLoading = false;
        _currentIndex = 0;
        _setupCurrentExercise();
      });
    }
  }

  void _setupCurrentExercise() {
    _selectedOption = null;
    _isCorrect = null;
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
    if (!mounted || _isSpeakingTts) return;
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

  void _selectOptionAndAutoCheck(String opt, ExerciseModel currentEx) {
    setState(() => _selectedOption = opt);
    final isRight = opt.trim().toLowerCase() == currentEx.correctAnswer.trim().toLowerCase();

    if (isRight) {
      setState(() {
        _isCorrect = true;
        _starsEarnedSession += 5;
      });
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}

      // Auto-progress automatically with clean visual celebration (no voice repetition)
      Future.delayed(const Duration(milliseconds: 750), () {
        if (mounted && _isCorrect == true) {
          _proceedNext();
        }
      });
    } else {
      setState(() {
        _isCorrect = false;
        if (_hearts > 1) _hearts--;
      });
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}

      // Reset error state so child can attempt another card immediately
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted && _isCorrect == false) {
          setState(() {
            _isCorrect = null;
          });
        }
      });
    }
  }

  void _checkAnswer() {
    if (_exercises.isEmpty) return;
    final currentEx = _exercises[_currentIndex];
    bool correct = false;

    final skill = widget.skill.toLowerCase();
    if (skill == 'listening' || skill == 'reading') {
      if (_selectedOption == null) return;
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

    setState(() {
      _isCorrect = correct;
      if (correct) {
        _starsEarnedSession += 5;
        try {
          HapticFeedback.mediumImpact();
        } catch (_) {}
      } else {
        if (_hearts > 1) {
          _hearts--;
        }
        try {
          HapticFeedback.heavyImpact();
        } catch (_) {}
      }
    });
  }

  Future<void> _proceedNext() async {
    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _setupCurrentExercise();
      });
    } else {
      // Completed all questions in the level
      final progressRepo = ref.read(progressRepositoryProvider);
      final session = ref.read(sessionProvider);
      final userId = session.user?.id ?? 'guest';

      final result = await progressRepo.completeSkillAndCheckLevelUnlock(
        userId: userId,
        levelId: widget.level.id,
        track: 'kids',
        levelNumber: widget.level.levelNumber,
        skill: widget.skill,
        score: 100,
        starsEarned: _starsEarnedSession,
      );
      ref.read(sessionProvider.notifier).updateUser(result.updatedUser);

      if (mounted) {
        if (result.isLevelUnlocked) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => KidsLevelMilestoneCelebrationDialog(
              level: widget.level,
              nextLevelNumber: result.newLevelNumber ?? (widget.level.levelNumber + 1),
              starsEarned: _starsEarnedSession + 50,
              onContinueToNextLevel: () {
                Navigator.of(context).pop(); // Dismiss Dialog
                Navigator.of(context).pop(true); // Back to Skills screen
              },
              onBackToMap: () {
                Navigator.of(context).pop(); // Dismiss Dialog
                Navigator.of(context).pop(true); // Back to skills
                Navigator.of(context).pop(); // Back to map
              },
            ),
          );
        } else {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => _KidsCelebrationDialog(
              result: result,
              level: widget.level,
              skill: widget.skill,
              onDone: () {
                Navigator.of(context).pop(); // Dismiss Dialog
                Navigator.of(context).pop(true); // Back to Skills screen
              },
            ),
          );
        }
      }
    }
  }

  /// Maps target word from the PDF curriculum to its exact real image asset
  String? _getExerciseImage(ExerciseModel ex) {
    final audio = (ex.audioText ?? '').toLowerCase().trim();
    final ans = ex.correctAnswer.toLowerCase().trim();
    final prompt = ex.promptText.toLowerCase();

    const words = [
      // Level 1: Alphabet Adventure
      'apple', 'alligator', 'bear', 'ball', 'cat', 'car',
      'dog', 'duck', 'elephant', 'egg', 'fish', 'frog',
      'goat', 'gift', 'hat', 'horse', 'house', 'igloo',
      'jam', 'jet', 'kangaroo', 'key', 'kite', 'lion',
      'monkey', 'moon', 'nest', 'nut', 'octopus', 'ostrich',
      'panda', 'peach', 'queen', 'quilt', 'rabbit', 'robot',
      'sun', 'seal', 'tiger', 'tent', 'turtle', 'umbrella',
      'van', 'violin', 'watch', 'xylophone', 'yo-yo', 'zebra',
      // Level 2: Short Vowels (CVC)
      'ram', 'fan', 'pan', 'can', 'bag', 'cap', 'map', 'bat', 'rat',
      'web', 'net', 'hen', 'bed', 'bib', 'zip', 'kid', 'lid', 'pig',
      'nib', 'pin', 'fin', 'fig', 'wig', 'bin', 'six', 'pot', 'top',
      'mop', 'hop', 'pop', 'bug', 'rug', 'mug', 'jug', 'cup', 'pup',
      'hut', 'tub', 'cub', 'sub', 'bun',
      // Level 3: Long Vowels (Magic e & Vowel Teams)
      'cake', 'lake', 'game', 'gate', 'wave', 'tape', 'bike', 'kite',
      'pine', 'five', 'lime', 'hive', 'bone', 'rose', 'rope', 'cube',
      'tube', 'mule', 'rain', 'train', 'snail', 'mail', 'hay', 'tray',
      'bee', 'tree', 'leaf', 'light', 'night', 'pie', 'tie', 'fly',
      'sky', 'boat', 'coat', 'soap', 'bow', 'snow', 'blue', 'glue',
      'fruit', 'juice', 'spoon',
      // Level 4: Consonant Blends & Digraphs Adventure
      'blanket', 'clock', 'flag', 'glass', 'plane', 'slide',
      'bread', 'crab', 'drum', 'grapes', 'truck',
      'star', 'swan', 'sweater', 'spider',
      'chair', 'chick', 'sheep', 'ship', 'shell',
      'three', 'whale', 'wheel', 'whistle', 'phone', 'dolphin',
      'knight', 'wreath', 'lamb',
      'bank', 'ring', 'swing', 'pond', 'bell',
      'belt', 'lamp', 'desk', 'circus', 'giraffe',
      // Level 5: Letter Combinations & Advanced Phonics
      'park', 'farm', 'corn',
      'bird', 'girl', 'nurse', 'purse',
      'coin', 'point', 'boil', 'boy', 'toy', 'royal',
      'mouse', 'cloud', 'cow', 'owl', 'town',
      'book', 'saw', 'claw', 'straw',
      'city', 'pencil', 'gem', 'bridge', 'badge',
      'wrap', 'comb', 'ghost'
    ];

    for (final w in words) {
      if (audio == w ||
          ans == w ||
          prompt.contains('($w)') ||
          prompt.contains('___${w.substring(1)}') ||
          prompt.contains('___$w') ||
          prompt.contains(' $w ') ||
          prompt.contains(' $w.') ||
          prompt.contains(' $w!') ||
          prompt.contains(' $w?') ||
          prompt.contains('"$w"')) {
        return 'assets/phonics/items/$w.png';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F8FD),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF9500)),
          ),
        ),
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
      backgroundColor: const Color(0xFFF4F8FD),
      body: LivingKidsBackground(
        showButterflies: true,
        showClouds: true,
        showSparkles: true,
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top Bar HUD (Claymorphic Rocket HUD)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    // Red 3D Round Close Button (Screen 04 Quiz Arena)
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Image.asset(
                        'assets/images/kids_clay/btn_close_red_3d.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFF5252), Color(0xFFD32F2F)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB71C1C).withOpacity(0.5),
                                offset: const Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Rocket Progress Bar
                    Expanded(
                      child: RocketProgressBar(
                        progress: totalCount > 0
                            ? ((_currentIndex + 1) / totalCount).clamp(0.0, 1.0)
                            : 0.0,
                        height: 18,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Hearts & Stars Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EC),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(color: const Color(0xFFFFE0B2), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB800)),
                          const SizedBox(width: 2),
                          Text(
                            '+$_starsEarnedSession',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Row(
                            children: List.generate(3, (hIdx) {
                              final isAlive = hIdx < _hearts;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 1.0),
                                child: Icon(
                                  isAlive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  size: 15,
                                  color: isAlive ? const Color(0xFFFF4D6D) : const Color(0xFFCBD5E1),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Main Scrollable Quest Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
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
                          // Claymorphism Question Card (with real image only if matching)
                          _buildClayQuestCard(currentEx),
                          const SizedBox(height: 14),

                          // Interactive Exercise Stage
                          _buildExerciseInteractiveStage(currentEx),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Verdict Banner & Bottom Action Button
              _buildBottomActionPanel(currentEx),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClayQuestCard(ExerciseModel currentEx) {
    final imagePath = _getExerciseImage(currentEx);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8D5A30).withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFFFE0B2),
          width: 2.0,
        ),
      ),
      child: Column(
        children: [
          // Display the real item image ONLY if it matches the current word
          if (imagePath != null) ...[
            Container(
              height: 110,
              width: 130,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFFFD54F).withOpacity(0.6),
                  width: 1.5,
                ),
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 10),
          ] else if (currentEx.audioText != null && currentEx.audioText!.length == 1) ...[
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD54F), Color(0xFFFF9500)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9500).withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${currentEx.audioText!.toUpperCase()}${currentEx.audioText!.toLowerCase()}',
                  style: GoogleFonts.fredoka(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Question Prompt Text
          Text(
            currentEx.promptText,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          // Phonics Sub-hint Badge (Safe Wrap)
          if (currentEx.audioText != null && currentEx.audioText!.isNotEmpty)
            Builder(
              builder: (context) {
                final text = currentEx.audioText!.trim();
                final isSingleWord = !text.contains(' ') && text.length <= 12;
                final hintStr = isSingleWord
                    ? 'Sound: /${text.toLowerCase().split('').join(' · ')}/'
                    : 'Clear US Pronunciation';
                return Container(
                  constraints: const BoxConstraints(maxWidth: 290),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.graphic_eq_rounded, size: 14, color: Color(0xFF059669)),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          hintStr,
                          maxLines: 1,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF059669),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 14),

          // Tactile 3D Speaker & Slow Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 3D Speaker Button
              GestureDetector(
                onTap: () => _playAudio(_getTargetSpokenText(currentEx)),
                child: Image.asset(
                  'assets/images/kids_clay/btn_speaker_orange_3d.png',
                  width: 64,
                  height: 64,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFA726), Color(0xFFF57C00)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE65100).withOpacity(0.5),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Icon(
                        _isSpeakingTts ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Green Turtle Slow Replay Button
              GestureDetector(
                onTap: () => _playAudio(_getTargetSpokenText(currentEx), slow: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFA5D6A7), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2E7D32).withOpacity(0.2),
                        offset: const Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text('🐢', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        'Slow 0.3x',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Equalizer Animated Bars
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final h = 6.0 + 12.0 * sin((_waveController.value + i * 0.25) * pi).abs();
                  return Container(
                    width: 3.5,
                    height: _isSpeakingTts ? h : 6.0,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i % 2 == 0 ? const Color(0xFF10B981) : const Color(0xFFFF9500),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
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

  String? _get3DCardAsset(String opt) {
    final lower = opt.toLowerCase().trim();
    if (lower == 'apple') return 'assets/images/kids_clay/card_apple_3d.png';
    if (lower == 'banana') return 'assets/images/kids_clay/card_banana_3d.png';
    if (lower == 'cat') return 'assets/images/kids_clay/card_cat_3d.png';
    if (lower == 'car') return 'assets/images/kids_clay/card_car_3d.png';
    return null;
  }

  // 1. Listening Mechanic: 2x2 Cushioned 3D Clay Cards
  Widget _buildListeningMechanic(ExerciseModel ex) {
    List<String> options = [];
    try {
      if (ex.optionsJson != null) {
        options = List<String>.from(jsonDecode(ex.optionsJson!));
      }
    } catch (_) {}
    if (options.isEmpty) {
      options = [ex.correctAnswer, 'Cat', 'Bird', 'Sun'];
    }

    final letters = ['A', 'B', 'C', 'D'];
    const cardBorderColors = [
      Color(0xFFFF9500),
      Color(0xFF10B981),
      Color(0xFF0284C7),
      Color(0xFF8B5CF6),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: min(options.length, 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.12,
      ),
      itemBuilder: (context, idx) {
        final opt = options[idx];
        final isSelected = _selectedOption == opt;
        final color = cardBorderColors[idx % cardBorderColors.length];
        final isHint = _hearts <= 1 && opt.trim().toLowerCase() == ex.correctAnswer.trim().toLowerCase();
        final card3dAsset = _get3DCardAsset(opt);
        final phonicsAsset = card3dAsset == null ? _getPhonicsItemAsset(opt) : null;

        return TactilePress(
          onTap: () {
            if (_isCorrect == true) return;
            _selectOptionAndAutoCheck(opt, ex);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withOpacity(0.12)
                  : (isHint ? const Color(0xFFFEF3C7) : const Color(0xFFFFF8EC)),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected
                    ? color
                    : (isHint ? const Color(0xFFFFB800) : const Color(0xFFFFE0B2)),
                width: isSelected || isHint ? 3.0 : 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isHint
                      ? const Color(0xFFFFB800).withOpacity(0.4)
                      : (isSelected
                          ? color.withOpacity(0.3)
                          : const Color(0xFF8D5A30).withOpacity(0.08)),
                  blurRadius: isHint ? 12 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Top Letter Badge
                Positioned(
                  top: 2,
                  left: 2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? color : const Color(0xFFE2E8F0),
                    ),
                    child: Center(
                      child: Text(
                        letters[idx],
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),

                // Selected Checkmark
                if (isSelected)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Icon(Icons.check_circle_rounded, size: 22, color: color),
                  ),

                // Center Content: 3D Render or Phonics Image or Big Letter
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 22.0),
                    child: Center(
                      child: card3dAsset != null
                          ? Image.asset(
                              card3dAsset,
                              fit: BoxFit.contain,
                            )
                          : (phonicsAsset != null
                              ? Image.asset(
                                  phonicsAsset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    opt,
                                    style: GoogleFonts.fredoka(
                                      fontSize: opt.length == 1 ? 32 : 18,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? color : const Color(0xFF1E293B),
                                    ),
                                  ),
                                )
                              : Text(
                                  opt,
                                  style: GoogleFonts.fredoka(
                                    fontSize: opt.length == 1 ? 34 : 18,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? color : const Color(0xFF1E293B),
                                  ),
                                )),
                    ),
                  ),
                ),

                // Bottom Word Label
                Positioned(
                  bottom: 2,
                  left: 0,
                  right: 0,
                  child: Text(
                    opt,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _getPhonicsItemAsset(String opt) {
    final lower = opt.toLowerCase().trim();
    // Check known words list
    const knownWords = [
      'apple', 'bear', 'ball', 'cat', 'car', 'dog', 'duck', 'elephant', 'egg',
      'fish', 'frog', 'goat', 'gift', 'hat', 'horse', 'house', 'igloo', 'jam',
      'jet', 'kangaroo', 'key', 'kite', 'lion', 'monkey', 'moon', 'nest', 'nut',
      'octopus', 'ostrich', 'panda', 'peach', 'queen', 'quilt', 'rabbit', 'robot',
      'sun', 'seal', 'tiger', 'tent', 'turtle', 'umbrella', 'van', 'violin',
      'watch', 'xylophone', 'yo-yo', 'zebra', 'fan', 'pan', 'can', 'bag', 'cap',
      'map', 'bat', 'rat', 'bed', 'pig', 'cup', 'sub'
    ];
    if (knownWords.contains(lower)) {
      return 'assets/phonics/items/$lower.png';
    }
    return null;
  }

  // 2. Speaking Mechanic: Mic Recording & Score Match
  Widget _buildSpeakingMechanic(ExerciseModel ex) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Read this word loudly & clearly:',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ex.correctAnswer,
            style: GoogleFonts.fredoka(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFE65100),
            ),
          ),
          const SizedBox(height: 16),

          // Big Glowing Mic Button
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
                      ? [const Color(0xFFFF4D6D), const Color(0xFFE11D48)]
                      : [const Color(0xFF10B981), const Color(0xFF059669)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_isListening ? const Color(0xFFFF4D6D) : const Color(0xFF10B981))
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
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _isListening ? const Color(0xFFFF4D6D) : const Color(0xFF059669),
            ),
          ),

          if (_spokenText.isNotEmpty && _spokenText != 'Listening...') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Text(
                    'Heard: "$_spokenText"',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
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

  // 3. Reading Mechanic: Interactive Word Tap-to-Pronounce
  Widget _buildReadingMechanic(ExerciseModel ex) {
    final passage = ex.audioText ?? ex.promptText;
    final words = passage.split(RegExp(r'\s+'));

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.touch_app_rounded, size: 15, color: Color(0xFF0284C7)),
                  const SizedBox(width: 6),
                  Text(
                    'Tap any word to hear pronunciation:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: words.map((w) {
                  return GestureDetector(
                    onTap: () => _playAudio(w),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        w,
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildListeningMechanic(ex),
      ],
    );
  }

  // 4. Writing Mechanic: Keyboard Spelling & Letter Chip Builder
  Widget _buildWritingMechanic(ExerciseModel ex) {
    final ans = ex.correctAnswer.trim();
    String missingClue = ans;
    if (ans.length == 3) {
      missingClue = '${ans[0].toUpperCase()}  _  ${ans[2].toLowerCase()}';
    } else if (ans.length >= 4) {
      missingClue = '${ans.substring(0, 2).toUpperCase()}  _ _  ${ans.substring(ans.length - 1).toLowerCase()}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Missing Letter Clue Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.spellcheck_rounded, size: 20, color: Color(0xFF7C3AED)),
                const SizedBox(width: 8),
                Text(
                  missingClue,
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF6D28D9),
                    letterSpacing: 3.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Type the missing letter or pick cards below:',
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),

          // Native Mobile Keyboard Input Field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _textInputCtrl.text.isNotEmpty
                    ? const Color(0xFF8B5CF6)
                    : const Color(0xFFCBD5E1),
                width: 1.5,
              ),
            ),
            child: TextField(
              controller: _textInputCtrl,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.words,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
                letterSpacing: 2.0,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Type word here ⌨️',
                hintStyle: GoogleFonts.fredoka(
                  fontSize: 13.5,
                  color: const Color(0xFF94A3B8),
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

          // Available Pool Row (for quick tapping)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _availableTiles.map((tile) {
              return GestureDetector(
                onTap: () {
                  if (_isCorrect != null) return;
                  setState(() {
                    _textInputCtrl.text += tile;
                    if (_textInputCtrl.text.trim().toLowerCase() == ans.toLowerCase()) {
                      _checkAnswer();
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0xFFE2E8F0), offset: Offset(0, 3)),
                    ],
                  ),
                  child: Text(
                    tile,
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6D28D9),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Bottom Verdict & Action Panel
  Widget _buildBottomActionPanel(ExerciseModel ex) {
    final hasVerdict = _isCorrect != null;
    final isSuccess = _isCorrect == true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasVerdict)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSuccess ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSuccess ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: isSuccess ? const Color(0xFF059669) : const Color(0xFFDC2626),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isSuccess
                          ? 'Super Job! Correct answer! (+5 Stars)'
                          : 'Not quite! Correct: "${ex.correctAnswer}"',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSuccess ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Primary 3D Clay CTA Button
          Clay3DButton(
            text: hasVerdict
                ? (isSuccess ? 'CONTINUE ➔' : 'TRY AGAIN 🔄')
                : 'CHECK ANSWER ➔',
            width: double.infinity,
            height: 52,
            surfaceColor: hasVerdict
                ? (isSuccess ? const Color(0xFF10B981) : const Color(0xFFFF4D6D))
                : const Color(0xFF10B981),
            lipColor: hasVerdict
                ? (isSuccess ? const Color(0xFF047857) : const Color(0xFFBE123C))
                : const Color(0xFF047857),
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
        ],
      ),
    );
  }
}

// Celebration Modal for Kids Completion
class _KidsCelebrationDialog extends StatelessWidget {
  final LevelUnlockResult result;
  final LevelModel level;
  final String skill;
  final VoidCallback onDone;

  const _KidsCelebrationDialog({
    required this.result,
    required this.level,
    required this.skill,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: const Color(0xFFFFD54F), width: 2.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gold Trophy
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFFD54F), Color(0xFFFF9500)],
                ),
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 42,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'FANTASTIC QUEST! 🌟',
              style: GoogleFonts.fredoka(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE65100),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'You mastered the "$skill" challenge in ${level.title}!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 20),

            // Action Button
            TactilePress(
              onTap: onDone,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'CLAIM REWARDS 🎉',
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
