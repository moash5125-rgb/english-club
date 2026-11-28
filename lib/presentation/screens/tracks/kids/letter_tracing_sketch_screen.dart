import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/services/kids_state_manager.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';

class PhonicsLetterInfo {
  final String letter;
  final String upper;
  final String lower;
  final String sound;
  final String word;
  final String emoji;
  final String shortWord;
  final String sentence;

  const PhonicsLetterInfo({
    required this.letter,
    required this.upper,
    required this.lower,
    required this.sound,
    required this.word,
    this.emoji = '⭐',
    required this.shortWord,
    required this.sentence,
  });
}

class LetterTracingSketchScreen extends ConsumerStatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int initialLetterIndex;
  final int? sliceStart;
  final int? sliceEnd;
  final String? unitTitle;

  const LetterTracingSketchScreen({
    super.key,
    this.level,
    this.unit,
    this.initialLetterIndex = 0,
    this.sliceStart,
    this.sliceEnd,
    this.unitTitle,
  });

  @override
  ConsumerState<LetterTracingSketchScreen> createState() =>
      _LetterTracingSketchScreenState();
}

class _LetterTracingSketchScreenState
    extends ConsumerState<LetterTracingSketchScreen>
    with TickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  static const List<PhonicsLetterInfo> alphabetData = [
    PhonicsLetterInfo(letter: 'Aa', upper: 'A', lower: 'a', sound: 'A is for Apple', word: 'Apple', emoji: '🍎', shortWord: 'ANT', sentence: 'An ant eats a red apple.'),
    PhonicsLetterInfo(letter: 'Bb', upper: 'B', lower: 'b', sound: 'B is for Bear', word: 'Bear', emoji: '🧸', shortWord: 'BALL', sentence: 'The big bear kicks a bright ball.'),
    PhonicsLetterInfo(letter: 'Cc', upper: 'C', lower: 'c', sound: 'C is for Cat', word: 'Cat', emoji: '🐱', shortWord: 'CAR', sentence: 'The cute cat rides in a red car.'),
    PhonicsLetterInfo(letter: 'Dd', upper: 'D', lower: 'd', sound: 'D is for Dog', word: 'Dog', emoji: '🐶', shortWord: 'DUCK', sentence: 'A happy dog plays with a yellow duck.'),
    PhonicsLetterInfo(letter: 'Ee', upper: 'E', lower: 'e', sound: 'E is for Elephant', word: 'Elephant', emoji: '🐘', shortWord: 'EGG', sentence: 'The blue elephant sees a speckled egg.'),
    PhonicsLetterInfo(letter: 'Ff', upper: 'F', lower: 'f', sound: 'F is for Fish', word: 'Fish', emoji: '🐟', shortWord: 'FROG', sentence: 'A friendly fish swims past a green frog.'),
    PhonicsLetterInfo(letter: 'Gg', upper: 'G', lower: 'g', sound: 'G is for Goat', word: 'Goat', emoji: '🐐', shortWord: 'GIFT', sentence: 'The little goat opens a bright gift.'),
    PhonicsLetterInfo(letter: 'Hh', upper: 'H', lower: 'h', sound: 'H is for Hat', word: 'Hat', emoji: '🎩', shortWord: 'HORSE', sentence: 'A brown horse stands near the house.'),
    PhonicsLetterInfo(letter: 'Ii', upper: 'I', lower: 'i', sound: 'I is for Igloo', word: 'Igloo', emoji: '🧊', shortWord: 'INK', sentence: 'An insect rests inside the cool igloo.'),
    PhonicsLetterInfo(letter: 'Jj', upper: 'J', lower: 'j', sound: 'J is for Jam', word: 'Jam', emoji: '🍓', shortWord: 'JET', sentence: 'Sweet strawberry jam flies on a fast jet.'),
    PhonicsLetterInfo(letter: 'Kk', upper: 'K', lower: 'k', sound: 'K is for Key', word: 'Key', emoji: '🗝️', shortWord: 'KITE', sentence: 'The kangaroo holds a golden key and a kite.'),
    PhonicsLetterInfo(letter: 'Ll', upper: 'L', lower: 'l', sound: 'L is for Lion', word: 'Lion', emoji: '🦁', shortWord: 'LEAF', sentence: 'The little lion likes a fresh yellow lemon.'),
    PhonicsLetterInfo(letter: 'Mm', upper: 'M', lower: 'm', sound: 'M is for Monkey', word: 'Monkey', emoji: '🐵', shortWord: 'MOON', sentence: 'A playful monkey waves at the glowing moon.'),
    PhonicsLetterInfo(letter: 'Nn', upper: 'N', lower: 'n', sound: 'N is for Nest', word: 'Nest', emoji: '🪺', shortWord: 'NUT', sentence: 'Three tiny eggs sit in a cozy nest beside a nut.'),
    PhonicsLetterInfo(letter: 'Oo', upper: 'O', lower: 'o', sound: 'O is for Octopus', word: 'Octopus', emoji: '🐙', shortWord: 'OX', sentence: 'A purple octopus smiles at a tall ostrich.'),
    PhonicsLetterInfo(letter: 'Pp', upper: 'P', lower: 'p', sound: 'P is for Panda', word: 'Panda', emoji: '🐼', shortWord: 'PEN', sentence: 'The polite panda picks a juicy peach.'),
    PhonicsLetterInfo(letter: 'Qq', upper: 'Q', lower: 'q', sound: 'Q is for Queen', word: 'Queen', emoji: '👑', shortWord: 'QUILT', sentence: 'The kind queen sews a colorful quilt.'),
    PhonicsLetterInfo(letter: 'Rr', upper: 'R', lower: 'r', sound: 'R is for Rabbit', word: 'Rabbit', emoji: '🐰', shortWord: 'ROBOT', sentence: 'A white rabbit waves to a smiling robot.'),
    PhonicsLetterInfo(letter: 'Ss', upper: 'Ss', lower: 's', sound: 'S is for Sun', word: 'Sun', emoji: '☀️', shortWord: 'SEAL', sentence: 'The warm sun shines on a silly seal.'),
    PhonicsLetterInfo(letter: 'Tt', upper: 'T', lower: 't', sound: 'T is for Tiger', word: 'Tiger', emoji: '🐯', shortWord: 'TENT', sentence: 'A tiny tiger and a turtle camp by a tent.'),
    PhonicsLetterInfo(letter: 'Uu', upper: 'U', lower: 'u', sound: 'U is for Umbrella', word: 'Umbrella', emoji: '☂️', shortWord: 'UP', sentence: 'Hold the bright umbrella high up in the rain.'),
    PhonicsLetterInfo(letter: 'Vv', upper: 'V', lower: 'v', sound: 'V is for Van', word: 'Van', emoji: '🚐', shortWord: 'VEST', sentence: 'The blue van carries a wooden violin.'),
    PhonicsLetterInfo(letter: 'Ww', upper: 'W', lower: 'w', sound: 'W is for Watch', word: 'Watch', emoji: '⌚', shortWord: 'WEB', sentence: 'Check your watch and drink cool water.'),
    PhonicsLetterInfo(letter: 'Xx', upper: 'X', lower: 'x', sound: 'X is for Xylophone', word: 'Xylophone', emoji: '🎼', shortWord: 'FOX', sentence: 'Play the xylophone and put six blocks in a box.'),
    PhonicsLetterInfo(letter: 'Yy', upper: 'Y', lower: 'y', sound: 'Y is for Yo-yo', word: 'Yo-yo', emoji: '🪀', shortWord: 'YAK', sentence: 'Spin the red yo-yo in the sunny yard.'),
    PhonicsLetterInfo(letter: 'Zz', upper: 'Z', lower: 'z', sound: 'Z is for Zebra', word: 'Zebra', emoji: '🦓', shortWord: 'ZOO', sentence: 'A striped zebra runs zigzag at the zoo.'),
  ];

  static const List<PhonicsLetterInfo> lvl2CvcData = [
    PhonicsLetterInfo(letter: 'RAM', upper: 'RAM', lower: 'ram', sound: 'RAM', word: 'Ram', emoji: '🐏', shortWord: 'RAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'JAM', upper: 'JAM', lower: 'jam', sound: 'JAM', word: 'Jam', emoji: '🍓', shortWord: 'JAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'FAN', upper: 'FAN', lower: 'fan', sound: 'FAN', word: 'Fan', emoji: '🪭', shortWord: 'FAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'PAN', upper: 'PAN', lower: 'pan', sound: 'PAN', word: 'Pan', emoji: '🍳', shortWord: 'PAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'CAN', upper: 'CAN', lower: 'can', sound: 'CAN', word: 'Can', emoji: '🥫', shortWord: 'CAN', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'CAT', upper: 'CAT', lower: 'cat', sound: 'CAT', word: 'Cat', emoji: '🐱', shortWord: 'CAT', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'BAG', upper: 'BAG', lower: 'bag', sound: 'BAG', word: 'Bag', emoji: '🎒', shortWord: 'BAG', sentence: 'Dad packs a bright bag with a tag.'),
    PhonicsLetterInfo(letter: 'CAP', upper: 'CAP', lower: 'cap', sound: 'CAP', word: 'Cap', emoji: '🧢', shortWord: 'CAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'MAP', upper: 'MAP', lower: 'map', sound: 'MAP', word: 'Map', emoji: '🗺️', shortWord: 'MAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'BAT', upper: 'BAT', lower: 'bat', sound: 'BAT', word: 'Bat', emoji: '🦇', shortWord: 'BAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'RAT', upper: 'RAT', lower: 'rat', sound: 'RAT', word: 'Rat', emoji: '🐀', shortWord: 'RAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'HAT', upper: 'HAT', lower: 'hat', sound: 'HAT', word: 'Hat', emoji: '🎩', shortWord: 'HAT', sentence: 'A gray rat wears a red hat near a bat.'),
  ];

  static const List<PhonicsLetterInfo> lvl3LongVowelsData = [
    PhonicsLetterInfo(letter: 'CAKE', upper: 'CAKE', lower: 'cake', sound: '/eɪk/', word: 'Cake', emoji: '🎂', shortWord: 'CAKE', sentence: 'Let us bake a sweet cake beside the blue lake.'),
    PhonicsLetterInfo(letter: 'LAKE', upper: 'LAKE', lower: 'lake', sound: '/eɪk/', word: 'Lake', emoji: '🌊', shortWord: 'LAKE', sentence: 'Let us bake a sweet cake beside the blue lake.'),
    PhonicsLetterInfo(letter: 'GAME', upper: 'GAME', lower: 'game', sound: '/eɪm/', word: 'Game', emoji: '🎮', shortWord: 'GAME', sentence: 'Play a fun game near the wooden garden gate.'),
    PhonicsLetterInfo(letter: 'BIKE', upper: 'BIKE', lower: 'bike', sound: '/aɪk/', word: 'Bike', emoji: '🚲', shortWord: 'BIKE', sentence: 'Ride your red bike and fly a bright kite!'),
    PhonicsLetterInfo(letter: 'KITE', upper: 'KITE', lower: 'kite', sound: '/aɪt/', word: 'Kite', emoji: '🪁', shortWord: 'KITE', sentence: 'Ride your red bike and fly a bright kite!'),
  ];

  static const List<PhonicsLetterInfo> lvl4BlendsData = [
    PhonicsLetterInfo(letter: 'CLOCK', upper: 'CLOCK', lower: 'clock', sound: '/klɒk/', word: 'Clock', emoji: '⏰', shortWord: 'CLOCK', sentence: 'The red clock ticks on the wall.'),
    PhonicsLetterInfo(letter: 'FLAG', upper: 'FLAG', lower: 'flag', sound: '/flæg/', word: 'Flag', emoji: '🚩', shortWord: 'FLAG', sentence: 'The green flag waves high in the wind.'),
    PhonicsLetterInfo(letter: 'DRUM', upper: 'DRUM', lower: 'drum', sound: '/drʌm/', word: 'Drum', emoji: '🥁', shortWord: 'DRUM', sentence: 'The frog beats the loud drum on stage.'),
    PhonicsLetterInfo(letter: 'STAR', upper: 'STAR', lower: 'star', sound: '/stɑːr/', word: 'Star', emoji: '⭐', shortWord: 'STAR', sentence: 'A bright yellow star shines high above.'),
  ];

  static const List<PhonicsLetterInfo> lvl5AdvancedData = [
    PhonicsLetterInfo(letter: 'FARM', upper: 'FARM', lower: 'farm', sound: '/fɑːrm/', word: 'Farm', emoji: '🚜', shortWord: 'FARM', sentence: 'A horse gallops on the sunny farm.'),
    PhonicsLetterInfo(letter: 'HORSE', upper: 'HORSE', lower: 'horse', sound: '/hɔːrs/', word: 'Horse', emoji: '🐴', shortWord: 'HORSE', sentence: 'The friendly horse munches sweet golden corn.'),
    PhonicsLetterInfo(letter: 'CLOUD', upper: 'CLOUD', lower: 'cloud', sound: '/klaʊd/', word: 'Cloud', emoji: '☁️', shortWord: 'CLOUD', sentence: 'A fluffy white cloud rests over the red house.'),
  ];

  List<PhonicsLetterInfo> get _activeItems {
    final lvlNum = widget.level?.levelNumber ?? 1;
    final unit = widget.unit;
    if (unit != null && lvlNum >= 2 && unit.speakingWords.isNotEmpty) {
      return unit.speakingWords.map((sw) {
        final raw = (sw['word'] ?? 'WORD').trim().toUpperCase();
        final lower = raw.toLowerCase();
        final cap = raw.length > 1
            ? '${raw[0]}${lower.substring(1)}'
            : raw;
        final ph = (sw['phonics'] ?? raw).trim();
        final em = (sw['emoji'] ?? '⭐').trim();
        return PhonicsLetterInfo(
          letter: raw,
          upper: raw,
          lower: lower,
          sound: ph,
          word: cap,
          emoji: em,
          shortWord: raw,
          sentence: '$cap uses the $ph sound.',
        );
      }).toList();
    }
    List<PhonicsLetterInfo> base;
    if (lvlNum == 2) {
      base = lvl2CvcData;
    } else if (lvlNum == 3) {
      base = lvl3LongVowelsData;
    } else if (lvlNum == 4) {
      base = lvl4BlendsData;
    } else if (lvlNum == 5) {
      base = lvl5AdvancedData;
    } else {
      base = alphabetData;
    }
    final effStart = widget.sliceStart ?? unit?.traceStart;
    final effEnd = widget.sliceEnd ?? unit?.traceEnd;
    if (effStart != null && effEnd != null && base.isNotEmpty) {
      final start = effStart.clamp(0, base.length - 1);
      final end = effEnd.clamp(start + 1, base.length);
      return base.sublist(start, end);
    }
    return base;
  }

  late int _currentIndex;

  // Drawing strokes model
  final List<DrawnStroke> _strokes = [];
  List<Offset> _currentStroke = [];
  Offset? _currentPointerPos;
  final double _strokeWidth = 14.0;

  // 4 Chunky Clay Crayon Dots matching reference screen 07
  final List<Color> _crayonColors = const [
    Color(0xFFEF4444), // Crayon Red
    Color(0xFF3B82F6), // Crayon Blue
    Color(0xFF10B981), // Crayon Green
    Color(0xFF8B5CF6), // Crayon Purple
  ];
  late Color _selectedColor;

  // Audio & Animation states
  bool _showCelebration = false;
  bool _isSubmitting = false;
  int _correctStreak = 0;
  late AnimationController _celebrationController;
  late AnimationController _confettiController;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    final lvl = widget.level?.levelNumber ?? 1;
    final savedIndex = KidsStateManager.instance.getLastTracedLetterIndex(lvl);
    final initial = (widget.sliceStart != null || widget.unit != null)
        ? widget.initialLetterIndex
        : (widget.initialLetterIndex > 0 ? widget.initialLetterIndex : savedIndex);
    _currentIndex = initial.clamp(0, _activeItems.length - 1);
    _selectedColor = _crayonColors[0]; // Red default

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidsStateManager.instance.setLastTracedLetterIndex(lvl, _currentIndex);
      _speakCurrentLetter();
    });
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _confettiController.dispose();
    _sparkleController.dispose();
    _speechService.stopTts();
    super.dispose();
  }

  Future<void> _speakCurrentLetter() async {
    if (!mounted) return;
    final item = _activeItems[_currentIndex];
    final lvl = widget.level?.levelNumber ?? 1;
    try {
      await _speechService.stopTts();
      if (!mounted) return;
      if (lvl == 1) {
        await _speechService.speakSequence([item.upper, item.word], slowFirst: true, pauseBetweenMs: 180);
      } else {
        await _speechService.speak(item.word, slow: true);
      }
    } catch (_) {}
  }

  void _clearCanvas() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
    setState(() {
      _strokes.clear();
      _currentStroke.clear();
      _currentPointerPos = null;
    });
  }

  void _onStrokeFinished() {
    if (_currentStroke.isNotEmpty) {
      setState(() {
        _strokes.add(DrawnStroke(
          points: List.from(_currentStroke),
          color: _selectedColor,
          strokeWidth: _strokeWidth,
        ));
        _currentStroke.clear();
      });
    }
  }

  void _submitAttempt() {
    if (_isSubmitting) return;
    if (_strokes.isEmpty && _currentStroke.isEmpty) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0284C7),
          content: Text(
            'Trace the letter with your finger first! ✏️',
            style: GoogleFonts.fredoka(color: Colors.white),
          ),
        ),
      );
      return;
    }
    _isSubmitting = true;
    _triggerCelebration();
  }

  Future<void> _triggerCelebration() async {
    _correctStreak++;
    final isLastItem = _currentIndex >= _activeItems.length - 1;
    // Play a grand streak celebration ONLY every 3 consecutive letters (or finish),
    // and keep single letters crisp with sound + full voice encouragement without popups!
    final isMilestoneStreak =
        (_correctStreak >= 3 && _correctStreak % 3 == 0) || isLastItem;

    final lvl = widget.level?.levelNumber ?? 1;
    KidsStateManager.instance.incrementSolvedQuestions(lvl);
    KidsStateManager.instance.addExplorerCoins(isMilestoneStreak ? 10 : 2);
    KidsStateManager.instance.addStarsToChestPool(isMilestoneStreak ? 10 : 5);

    if (isMilestoneStreak) {
      if (mounted) setState(() => _showCelebration = true);
      _celebrationController.forward(from: 0.0);
      _confettiController.forward(from: 0.0);
      OfflineSoundEffects.instance.play(KidsSfx.streak);
    } else {
      OfflineSoundEffects.instance.play(KidsSfx.chime);
    }

    if (isMilestoneStreak) {
      await Future.delayed(const Duration(milliseconds: 520));
    } else {
      await Future.delayed(const Duration(milliseconds: 220));
    }

    if (!mounted) return;
    if (_showCelebration) {
      setState(() => _showCelebration = false);
    }
    try {
      await _saveWritingProgress();
    } catch (_) {}
    if (!mounted) return;
    _isSubmitting = false;
    if (!isLastItem) {
      await _advanceToNextLetter();
    } else {
      if (widget.sliceStart == null) {
        await KidsStateManager.instance.setLastTracedLetterIndex(lvl, 0);
      }
      if (mounted) _showAllLettersCompletedDialog();
    }
  }

  void _showAllLettersCompletedDialog() {
    KidsStateManager.instance.addExplorerCoins(25);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EpicSkillVictoryDialog(
        title: 'MASTER EXPLORER! 🎓',
        subtitle:
            'You completed tracing all letters and earned brilliant gold rewards!',
        starsEarned: 15,
        coinsEarned: 25,
        buttonText: 'CONTINUE ➔',
        onDone: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop(true);
        },
      ),
    );
  }

  Future<void> _saveWritingProgress() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    final level = widget.level;
    if (user != null && level != null) {
      final progressRepo = ref.read(progressRepositoryProvider);
      final result = await progressRepo.completeSkillAndCheckLevelUnlock(
        userId: user.id,
        levelId: level.id,
        track: 'kids',
        levelNumber: level.levelNumber,
        skill: 'writing',
        score: 100,
        starsEarned: 15,
      );
      ref.read(sessionProvider.notifier).updateUser(result.updatedUser);
    }
  }

  Future<void> _advanceToNextLetter() async {
    if (_currentIndex < _activeItems.length - 1 && mounted) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentIndex++;
        _clearCanvas();
      });
      final lvl = widget.level?.levelNumber ?? 1;
      await KidsStateManager.instance.setLastTracedLetterIndex(lvl, _currentIndex);
      if (mounted) {
        await _speakCurrentLetter();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _activeItems[_currentIndex];
    final targetDisplay = currentItem.upper;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF67C8FF), // Vivid Sky Blue
              Color(0xFF90D8FF),
              Color(0xFFC7EFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top HUD Bar (Screen 07 Reference)
              _buildTopBar(),

              const SizedBox(height: 4),

              // 2. Leo Explorer Mascot Header + Pill Badge
              _buildLeoHeader(currentItem),

              const SizedBox(height: 8),

              // 3. Wooden Framed Tracing Canvas
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  child: _buildWoodenCanvasBoard(targetDisplay, currentItem),
                ),
              ),

              const SizedBox(height: 8),

              // 4. Bottom Toolbar Dock (Crayons, Eraser, DONE button)
              _buildBottomDock(),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  /// Top HUD: Purple round back button, 3-star level progress bar, blue 3D audio button
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Purple 3D Round Back Button (Procedural Clay)
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF9333EA),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B21A8).withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
            ),
          ),

          // 3-Star Level Progress Capsule (Procedural Clay)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8EC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF784F17).withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 20),
                SizedBox(width: 2),
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 20),
                SizedBox(width: 2),
                Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 20),
              ],
            ),
          ),

          // Sky Blue 3D Round Speaker Button (Procedural Clay)
          GestureDetector(
            onTap: _speakCurrentLetter,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0369A1).withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  /// Cushioned Cream Pillow Header Badge: e.g. "🍎 A is for Apple"
  Widget _buildLeoHeader(PhonicsLetterInfo item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: ClayPillowCard(
        borderRadius: 24,
        showInnerNest: false,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            item.upper.trim().length <= 2
                ? KidsGlossyLetterGlyph(
                    text: item.upper,
                    size: 42,
                  )
                : ClayPuffyLetter(
                    text: item.upper,
                    fontSize: 24,
                  ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'is for ${item.word}',
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4E2A12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Thick Wooden Canvas Board with warm cream paper and clay letter tracing path
  Widget _buildWoodenCanvasBoard(String targetText, PhonicsLetterInfo currentItem) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFC68B59), // Rich wood outer border
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B4226).withOpacity(0.6),
            offset: const Offset(0, 8),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: const Offset(0, 12),
            blurRadius: 16,
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE8B688),
          width: 4,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EC), // Warm cream canvas paper
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFDFC0A4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // 1. Chunky 3D Clay Letter Road & Guide
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ClayLetterAdventurePainter(
                      targetText: targetText,
                    ),
                  ),
                ),

                // 1B. 3D Start Node 1 (Procedural Clay)
                Positioned(
                  top: 22,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF86EFAC), Color(0xFF22C55E)],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF15803D).withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '1',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 1C. 3D Finish Flag (Procedural Clay)
                Positioned(
                  bottom: 24,
                  left: 30,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFB91C1C).withOpacity(0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.flag_rounded, color: Colors.white, size: 24),
                  ),
                ),

                // 2. Freehand Tracing Layer (User touch)
                Positioned.fill(
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        _currentPointerPos = details.localPosition;
                        _currentStroke = [details.localPosition];
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        _currentPointerPos = details.localPosition;
                        _currentStroke.add(details.localPosition);
                      });
                    },
                    onPanEnd: (_) {
                      _onStrokeFinished();
                    },
                    onPanCancel: () {
                      _onStrokeFinished();
                    },
                    child: CustomPaint(
                      painter: _FreehandDrawingPainter(
                        strokes: _strokes,
                        currentStroke: _currentStroke,
                        activeColor: _selectedColor,
                        activeStrokeWidth: _strokeWidth,
                      ),
                    ),
                  ),
                ),

                // 3. Sliding Golden 3D Star Tracer (Procedural Clay)
                if (_currentPointerPos != null)
                  Positioned(
                    left: _currentPointerPos!.dx - 20,
                    top: _currentPointerPos!.dy - 20,
                    child: IgnorePointer(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD54F),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFB300).withOpacity(0.6),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.star_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),

                // 4. Streak-only Confetti & Streak Pill Banner
                if (_showCelebration) ...[
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _confettiController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _ConfettiCelebrationPainter(
                              progress: _confettiController.value,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD54F), Color(0xFFF59E0B)],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white, width: 2.2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFFB45309),
                              offset: Offset(0, 3),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          '🔥 $_correctStreak IN A ROW! SUPER!',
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom Toolbar Dock inside Cream Pillow Frame — balanced proportionally across all phone widths
  Widget _buildBottomDock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: ClayPillowCard(
        borderRadius: 28,
        showInnerNest: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
                ? constraints.maxWidth
                : 320.0;
            final doneWidth = (maxW * 0.30).clamp(84.0, 108.0);
            final eraserSize = maxW < 290 ? 38.0 : 42.0;
            final crayonBase = maxW < 290 ? 28.0 : 33.0;
            final crayonActive = crayonBase + 6.0;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 4 Chunky Crayon Dots + Eraser safely scaled for compact phones
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ..._crayonColors.map((color) {
                          final isSelected = _selectedColor == color;
                          return GestureDetector(
                            onTap: () {
                              try {
                                HapticFeedback.selectionClick();
                              } catch (_) {}
                              setState(() => _selectedColor = color);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: isSelected ? crayonActive : crayonBase,
                              height: isSelected ? crayonActive : crayonBase,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  width: 3.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.45),
                                    offset: const Offset(0, 2.5),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _clearCanvas,
                          child: Container(
                            width: eraserSize,
                            height: eraserSize,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF472B6), Color(0xFFEC4899)],
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFBE185D).withOpacity(0.45),
                                  blurRadius: 0,
                                  offset: const Offset(0, 2.5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.cleaning_services_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Chunky 3D Green DONE Button aligned neatly inside right card edge
                Clay3DButton.primary(
                  text: 'DONE',
                  width: doneWidth,
                  height: 46,
                  fontSize: 15,
                  onTap: _submitAttempt,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Custom painter for the chunky 3D clay letter adventure road with dashed guide,
/// green node "1", and red finish flag
class _ClayLetterAdventurePainter extends CustomPainter {
  final String targetText;

  _ClayLetterAdventurePainter({required this.targetText});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || targetText.isEmpty) return;

    // 1. Dynamically scale font size to perfectly fit canvas
    final length = targetText.length;
    double baseFontSize = (size.height * 0.52).clamp(70.0, 160.0);
    if (length == 2) {
      baseFontSize = (size.height * 0.40).clamp(60.0, 130.0);
    } else if (length == 3) {
      baseFontSize = (size.height * 0.30).clamp(50.0, 100.0);
    } else if (length >= 4) {
      baseFontSize = (size.height * 0.22).clamp(38.0, 80.0);
    }

    // Safety constraint: Never exceed 80% of canvas width
    final maxAllowedWidth = size.width * 0.80;
    double currentFontSize = baseFontSize;

    TextPainter measurePainter = TextPainter(
      text: TextSpan(
        text: targetText,
        style: TextStyle(
          fontSize: currentFontSize,
          fontWeight: FontWeight.w900,
          fontFamily: 'Fredoka',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    if (measurePainter.width > maxAllowedWidth) {
      currentFontSize = (currentFontSize * (maxAllowedWidth / measurePainter.width)).clamp(32.0, 160.0);
    }

    // 1. Soft 3D Ambient Drop Shadow under the Letter
    final shadowPaint = Paint()
      ..color = const Color(0xFF784F17).withOpacity(0.18)
      ..style = PaintingStyle.fill;

    // 2. 3D Clay Bevel Layer (Provides realistic physical extrusion thickness)
    final bevelPaint = Paint()
      ..color = const Color(0xFFCBD5E1) // Physical clay bevel depth
      ..style = PaintingStyle.fill;

    // 3. Smooth Chunky Puffy Top Face
    final fillPaint = Paint()
      ..color = Colors.white // Pristine physical candy letter surface
      ..style = PaintingStyle.fill;

    // 4. Subtle Outer Rim (Gives crisp definition to 3D clay edges without confusing double lines)
    final rimPaint = Paint()
      ..color = const Color(0xFF94A3B8).withOpacity(0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final textSpanShadow = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: currentFontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: shadowPaint,
      ),
    );

    final textSpanBevel = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: currentFontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: bevelPaint,
      ),
    );

    final textSpanFill = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: currentFontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: fillPaint,
      ),
    );

    final textSpanRim = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: currentFontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: rimPaint,
      ),
    );

    final textPainterShadow = TextPainter(
      text: textSpanShadow,
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterBevel = TextPainter(
      text: textSpanBevel,
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterFill = TextPainter(
      text: textSpanFill,
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterRim = TextPainter(
      text: textSpanRim,
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(
      (size.width - textPainterFill.width) / 2,
      (size.height - textPainterFill.height) / 2,
    );

    // 1. Paint Deep Ambient Ground Shadow
    canvas.save();
    canvas.translate(0, 8);
    textPainterShadow.paint(canvas, offset);
    canvas.restore();

    // 2. Paint 3D Bevel Extrusion Layers (Stacked from bottom up for depth)
    for (double dy = 6.0; dy >= 1.0; dy -= 1.5) {
      canvas.save();
      canvas.translate(0, dy);
      textPainterBevel.paint(canvas, offset);
      canvas.restore();
    }

    // 3. Paint Pristine Solid Top Clay Face
    textPainterFill.paint(canvas, offset);

    // 4. Paint Crisp Edge Rim
    textPainterRim.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ClayLetterAdventurePainter oldDelegate) =>
      oldDelegate.targetText != targetText;
}

/// Model for a distinct stroke preserving individual tool properties
class DrawnStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  const DrawnStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

/// Custom painter for individual freehand strokes drawn by the child
class _FreehandDrawingPainter extends CustomPainter {
  final List<DrawnStroke> strokes;
  final List<Offset> currentStroke;
  final Color activeColor;
  final double activeStrokeWidth;

  _FreehandDrawingPainter({
    required this.strokes,
    required this.currentStroke,
    required this.activeColor,
    required this.activeStrokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke.strokeWidth
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, paint..style = PaintingStyle.fill);
      } else {
        final path = Path();
        path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, paint);
      }
    }

    if (currentStroke.isNotEmpty) {
      final activePaint = Paint()
        ..color = activeColor
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = activeStrokeWidth
        ..style = PaintingStyle.stroke;

      if (currentStroke.length == 1) {
        canvas.drawCircle(currentStroke.first, activeStrokeWidth / 2, activePaint..style = PaintingStyle.fill);
      } else {
        final path = Path();
        path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
        for (int i = 1; i < currentStroke.length; i++) {
          path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
        }
        canvas.drawPath(path, activePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FreehandDrawingPainter oldDelegate) => true;
}

/// Cheerful falling confetti particles painter for success celebration
class _ConfettiCelebrationPainter extends CustomPainter {
  final double progress;

  _ConfettiCelebrationPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    final colors = const [
      Color(0xFFFF9500),
      Color(0xFF10B981),
      Color(0xFF3B82F6),
      Color(0xFFEC4899),
      Color(0xFF8B5CF6),
      Color(0xFFFBBF24),
    ];

    for (int i = 0; i < 35; i++) {
      final color = colors[i % colors.length];
      final startX = random.nextDouble() * size.width;
      final speed = 0.6 + random.nextDouble() * 0.7;
      final y = ((progress * speed * size.height * 1.2) + (random.nextDouble() * 50)) % (size.height + 40);
      final x = startX + sin((progress * 4 * pi) + i) * 20;
      final rot = progress * 6 * pi + i;

      paint.color = color.withOpacity((1.0 - progress * 0.4).clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y - 20);
      canvas.rotate(rot);
      if (i % 2 == 0) {
        canvas.drawRect(const Rect.fromLTWH(-5, -3, 10, 6), paint);
      } else {
        canvas.drawCircle(Offset.zero, 4.0, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
