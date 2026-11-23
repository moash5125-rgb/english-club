import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';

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
  final int initialLetterIndex;

  const LetterTracingSketchScreen({
    super.key,
    this.level,
    this.initialLetterIndex = 0,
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
    PhonicsLetterInfo(letter: 'Aa', upper: 'A', lower: 'a', sound: '/æ/ "a-a"', word: 'Apple', emoji: '🍎', shortWord: 'ANT', sentence: 'An ant eats a red apple.'),
    PhonicsLetterInfo(letter: 'Bb', upper: 'B', lower: 'b', sound: '/b/ "buh"', word: 'Bear', emoji: '🧸', shortWord: 'BALL', sentence: 'The big bear kicks a bright ball.'),
    PhonicsLetterInfo(letter: 'Cc', upper: 'C', lower: 'c', sound: '/k/ "kuh"', word: 'Cat', emoji: '🐱', shortWord: 'CAR', sentence: 'The cute cat rides in a red car.'),
    PhonicsLetterInfo(letter: 'Dd', upper: 'D', lower: 'd', sound: '/d/ "duh"', word: 'Dog', emoji: '🐶', shortWord: 'DUCK', sentence: 'A happy dog plays with a yellow duck.'),
    PhonicsLetterInfo(letter: 'Ee', upper: 'E', lower: 'e', sound: '/ɛ/ "eh"', word: 'Elephant', emoji: '🐘', shortWord: 'EGG', sentence: 'The blue elephant sees a speckled egg.'),
    PhonicsLetterInfo(letter: 'Ff', upper: 'F', lower: 'f', sound: '/f/ "fff"', word: 'Fish', emoji: '🐟', shortWord: 'FROG', sentence: 'A friendly fish swims past a green frog.'),
    PhonicsLetterInfo(letter: 'Gg', upper: 'G', lower: 'g', sound: '/g/ "guh"', word: 'Goat', emoji: '🐐', shortWord: 'GIFT', sentence: 'The little goat opens a bright gift.'),
    PhonicsLetterInfo(letter: 'Hh', upper: 'H', lower: 'h', sound: '/h/ "hhh"', word: 'Hat', emoji: '🎩', shortWord: 'HORSE', sentence: 'A brown horse stands near the house.'),
    PhonicsLetterInfo(letter: 'Ii', upper: 'I', lower: 'i', sound: '/ɪ/ "ih"', word: 'Igloo', emoji: '🧊', shortWord: 'INK', sentence: 'An insect rests inside the cool igloo.'),
    PhonicsLetterInfo(letter: 'Jj', upper: 'J', lower: 'j', sound: '/dʒ/ "juh"', word: 'Jam', emoji: '🍓', shortWord: 'JET', sentence: 'Sweet strawberry jam flies on a fast jet.'),
    PhonicsLetterInfo(letter: 'Kk', upper: 'K', lower: 'k', sound: '/k/ "kuh"', word: 'Key', emoji: '🗝️', shortWord: 'KITE', sentence: 'The kangaroo holds a golden key and a kite.'),
    PhonicsLetterInfo(letter: 'Ll', upper: 'L', lower: 'l', sound: '/l/ "lll"', word: 'Lion', emoji: '🦁', shortWord: 'LEAF', sentence: 'The little lion likes a fresh yellow lemon.'),
    PhonicsLetterInfo(letter: 'Mm', upper: 'M', lower: 'm', sound: '/m/ "mmm"', word: 'Monkey', emoji: '🐵', shortWord: 'MOON', sentence: 'A playful monkey waves at the glowing moon.'),
    PhonicsLetterInfo(letter: 'Nn', upper: 'N', lower: 'n', sound: '/n/ "nnn"', word: 'Nest', emoji: '🪺', shortWord: 'NUT', sentence: 'Three tiny eggs sit in a cozy nest beside a nut.'),
    PhonicsLetterInfo(letter: 'Oo', upper: 'O', lower: 'o', sound: '/ɒ/ "ah"', word: 'Octopus', emoji: '🐙', shortWord: 'OX', sentence: 'A purple octopus smiles at a tall ostrich.'),
    PhonicsLetterInfo(letter: 'Pp', upper: 'P', lower: 'p', sound: '/p/ "puh"', word: 'Panda', emoji: '🐼', shortWord: 'PEN', sentence: 'The polite panda picks a juicy peach.'),
    PhonicsLetterInfo(letter: 'Qq', upper: 'Q', lower: 'q', sound: '/kw/ "kwuh"', word: 'Queen', emoji: '👑', shortWord: 'QUILT', sentence: 'The kind queen sews a colorful quilt.'),
    PhonicsLetterInfo(letter: 'Rr', upper: 'R', lower: 'r', sound: '/r/ "rrr"', word: 'Rabbit', emoji: '🐰', shortWord: 'ROBOT', sentence: 'A white rabbit waves to a smiling robot.'),
    PhonicsLetterInfo(letter: 'Ss', upper: 'S', lower: 's', sound: '/s/ "sss"', word: 'Sun', emoji: '☀️', shortWord: 'SEAL', sentence: 'The warm sun shines on a silly seal.'),
    PhonicsLetterInfo(letter: 'Tt', upper: 'T', lower: 't', sound: '/t/ "tuh"', word: 'Tiger', emoji: '🐯', shortWord: 'TENT', sentence: 'A tiny tiger and a turtle camp by a tent.'),
    PhonicsLetterInfo(letter: 'Uu', upper: 'U', lower: 'u', sound: '/ʌ/ "uh"', word: 'Umbrella', emoji: '☂️', shortWord: 'UP', sentence: 'Hold the bright umbrella high up in the rain.'),
    PhonicsLetterInfo(letter: 'Vv', upper: 'V', lower: 'v', sound: '/v/ "vvv"', word: 'Van', emoji: '🚐', shortWord: 'VEST', sentence: 'The blue van carries a wooden violin.'),
    PhonicsLetterInfo(letter: 'Ww', upper: 'W', lower: 'w', sound: '/w/ "wuh"', word: 'Watch', emoji: '⌚', shortWord: 'WEB', sentence: 'Check your watch and drink cool water.'),
    PhonicsLetterInfo(letter: 'Xx', upper: 'X', lower: 'x', sound: '/ks/', word: 'Xylophone', emoji: '🎼', shortWord: 'FOX', sentence: 'Play the xylophone and put six blocks in a box.'),
    PhonicsLetterInfo(letter: 'Yy', upper: 'Y', lower: 'y', sound: '/j/ "yuh"', word: 'Yo-yo', emoji: '🪀', shortWord: 'YAK', sentence: 'Spin the red yo-yo in the sunny yard.'),
    PhonicsLetterInfo(letter: 'Zz', upper: 'Z', lower: 'z', sound: '/z/ "zzz"', word: 'Zebra', emoji: '🦓', shortWord: 'ZOO', sentence: 'A striped zebra runs zigzag at the zoo.'),
  ];

  static const List<PhonicsLetterInfo> lvl2CvcData = [
    PhonicsLetterInfo(letter: 'RAM', upper: 'RAM', lower: 'ram', sound: '/æm/', word: 'Ram', emoji: '🐏', shortWord: 'RAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'JAM', upper: 'JAM', lower: 'jam', sound: '/æm/', word: 'Jam', emoji: '🍓', shortWord: 'JAM', sentence: 'The woolly ram likes sweet red jam.'),
    PhonicsLetterInfo(letter: 'FAN', upper: 'FAN', lower: 'fan', sound: '/æn/', word: 'Fan', emoji: '🪭', shortWord: 'FAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'PAN', upper: 'PAN', lower: 'pan', sound: '/æn/', word: 'Pan', emoji: '🍳', shortWord: 'PAN', sentence: 'A cool fan sits beside a pan and a can.'),
    PhonicsLetterInfo(letter: 'CAN', upper: 'CAN', lower: 'can', sound: '/æn/', word: 'Can', emoji: '🥫', shortWord: 'CAN', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'CAT', upper: 'CAT', lower: 'cat', sound: '/æt/', word: 'Cat', emoji: '🐱', shortWord: 'CAT', sentence: 'The orange cat ran past the blue can.'),
    PhonicsLetterInfo(letter: 'BAG', upper: 'BAG', lower: 'bag', sound: '/æg/', word: 'Bag', emoji: '🎒', shortWord: 'BAG', sentence: 'Dad packs a bright bag with a tag.'),
    PhonicsLetterInfo(letter: 'CAP', upper: 'CAP', lower: 'cap', sound: '/æp/', word: 'Cap', emoji: '🧢', shortWord: 'CAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'MAP', upper: 'MAP', lower: 'map', sound: '/æp/', word: 'Map', emoji: '🗺️', shortWord: 'MAP', sentence: 'Put on your blue cap and open the map.'),
    PhonicsLetterInfo(letter: 'BAT', upper: 'BAT', lower: 'bat', sound: '/æt/', word: 'Bat', emoji: '🦇', shortWord: 'BAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'RAT', upper: 'RAT', lower: 'rat', sound: '/æt/', word: 'Rat', emoji: '🐀', shortWord: 'RAT', sentence: 'A gray rat wears a red hat near a bat.'),
    PhonicsLetterInfo(letter: 'HAT', upper: 'HAT', lower: 'hat', sound: '/æt/', word: 'Hat', emoji: '🎩', shortWord: 'HAT', sentence: 'A gray rat wears a red hat near a bat.'),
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
    if (lvlNum == 2) return lvl2CvcData;
    if (lvlNum == 3) return lvl3LongVowelsData;
    if (lvlNum == 4) return lvl4BlendsData;
    if (lvlNum == 5) return lvl5AdvancedData;
    return alphabetData;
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
  bool _isSpeaking = false;
  bool _showCelebration = false;
  late AnimationController _celebrationController;
  late AnimationController _confettiController;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialLetterIndex.clamp(0, _activeItems.length - 1);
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
    if (!mounted || _isSpeaking) return;
    final item = _activeItems[_currentIndex];
    final lvl = widget.level?.levelNumber ?? 1;
    setState(() => _isSpeaking = true);

    try {
      if (lvl == 1) {
        await _speechService.speak('${item.upper}. ${item.word}', slow: true);
      } else {
        await _speechService.speak(item.word, slow: true);
      }
    } catch (_) {}

    if (mounted) setState(() => _isSpeaking = false);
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
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
    _triggerCelebration();
  }

  void _triggerCelebration() {
    setState(() => _showCelebration = true);
    _celebrationController.forward(from: 0.0);
    _confettiController.forward(from: 0.0);

    final item = _activeItems[_currentIndex];
    _speechService.speak('Awesome! ${item.upper} is for ${item.word}!', slow: false);

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _showCelebration = false);
        _saveWritingProgress();
        if (_currentIndex < _activeItems.length - 1) {
          _nextLetter();
        } else {
          _showAllLettersCompletedDialog();
        }
      }
    });
  }

  void _showAllLettersCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8EC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: Color(0xFF10B981), width: 3),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars_rounded, size: 32, color: Color(0xFFFFB800)),
            const SizedBox(width: 8),
            Text(
              'Master Explorer! 🎓',
              style: GoogleFonts.fredoka(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            ),
          ],
        ),
        content: Text(
          'You completed tracing all letters and earned brilliant gold stars!',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            color: const Color(0xFF475569),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Center(
            child: Clay3DButton.primary(
              text: 'CONTINUE ➔',
              width: 180,
              height: 50,
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop(true);
              },
            ),
          ),
        ],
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

  void _nextLetter() {
    if (_currentIndex < _activeItems.length - 1) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentIndex++;
        _clearCanvas();
      });
      _speakCurrentLetter();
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
    final progress = (_currentIndex + 1) / _activeItems.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Purple 3D Round Back Button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFC084FC),
                    Color(0xFFA855F7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7E22CE).withOpacity(0.6),
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    offset: const Offset(0, 6),
                    blurRadius: 8,
                  ),
                ],
                border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),

          // 3-Star Level Progress Capsule
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
              border: Border.all(color: const Color(0xFFFFD54F), width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Star 1
                Icon(
                  progress >= 0.33 ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: const Color(0xFFFFB800),
                  size: 24,
                ),
                const SizedBox(width: 2),
                // Star 2
                Icon(
                  progress >= 0.66 ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: const Color(0xFFFFB800),
                  size: 26,
                ),
                const SizedBox(width: 2),
                // Star 3
                Icon(
                  progress >= 0.99 ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: const Color(0xFFFFB800),
                  size: 24,
                ),
                const SizedBox(width: 8),
                // Progress capsule
                Container(
                  width: 90,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress.clamp(0.05, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB800), Color(0xFFFF7A00)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sky Blue 3D Round Speaker Button
          TactilePress(
            onTap: _speakCurrentLetter,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF60A5FA),
                    Color(0xFF2563EB),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1D4ED8).withOpacity(0.6),
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    offset: const Offset(0, 6),
                    blurRadius: 8,
                  ),
                ],
                border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
              ),
              child: Icon(
                _isSpeaking ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                size: 24,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Leo Explorer waving mascot + "A is for Apple" cream pill badge
  Widget _buildLeoHeader(PhonicsLetterInfo item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Friendly Leo Mascot Head
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFE0B2),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                '🦁',
                style: TextStyle(fontSize: 42),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Cream Pill Badge: e.g. "🍎 A is for Apple"
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8EC),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFE0B2), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8D5A30).withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${item.upper} is for ${item.word}',
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF7A3E16),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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

                // 3. Sliding Golden 3D Star with Rainbow Sparkle Trail
                if (_currentPointerPos != null)
                  Positioned(
                    left: _currentPointerPos!.dx - 22,
                    top: _currentPointerPos!.dy - 22,
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _sparkleController,
                        builder: (context, _) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              // Rainbow glow trail
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.yellow.withOpacity(0.6),
                                      Colors.orange.withOpacity(0.3),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              // 3D Star
                              const Text(
                                '⭐',
                                style: TextStyle(fontSize: 34),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                // 4. Confetti on success
                if (_showCelebration)
                  Positioned.fill(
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom Toolbar Dock: 4 color crayon dots, purple 3D eraser, and green 3D DONE button
  Widget _buildBottomDock() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFFFE0B2), width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 4 Chunky Crayon Dots
          Row(
            children: _crayonColors.map((color) {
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
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isSelected ? 42 : 36,
                  height: isSelected ? 42 : 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 3.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.5),
                        offset: const Offset(0, 3),
                        blurRadius: isSelected ? 6 : 2,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(width: 8),

          // Purple 3D Eraser Button
          GestureDetector(
            onTap: _clearCanvas,
            child: Container(
              width: 50,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFE9D5FF),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFC084FC).withOpacity(0.6),
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Center(
                child: Text(
                  '🧽',
                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Chunky 3D Green DONE Button
          Clay3DButton.primary(
            text: 'DONE',
            width: 105,
            height: 48,
            fontSize: 16,
            onTap: _submitAttempt,
          ),
        ],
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
    // 1. Text Painter for the huge letter glyph in the center
    final fontSize = (size.height * 0.72).clamp(120.0, 240.0);

    // Thick Tan Clay Road
    final roadPaint = Paint()
      ..color = const Color(0xFFD4AA7D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 38.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Soft Shadow under the Clay Road
    final shadowPaint = Paint()
      ..color = const Color(0xFF8D5A30).withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 42.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final textSpanShadow = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: shadowPaint,
      ),
    );

    final textSpanRoad = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: roadPaint,
      ),
    );

    // Dashed Guideline in the middle
    final dashPaint = Paint()
      ..color = const Color(0xFFFFF8DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final textSpanDash = TextSpan(
      text: targetText,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        fontFamily: 'Fredoka',
        foreground: dashPaint,
      ),
    );

    final textPainterShadow = TextPainter(
      text: textSpanShadow,
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterRoad = TextPainter(
      text: textSpanRoad,
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterDash = TextPainter(
      text: textSpanDash,
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(
      (size.width - textPainterRoad.width) / 2,
      (size.height - textPainterRoad.height) / 2,
    );

    // Paint Shadow slightly offset
    canvas.save();
    canvas.translate(0, 4);
    textPainterShadow.paint(canvas, offset);
    canvas.restore();

    // Paint Road
    textPainterRoad.paint(canvas, offset);

    // Paint Dashed guide
    textPainterDash.paint(canvas, offset);

    // 2. Starting Green Circular Node "1" at the top peak
    final startNodeOffset = Offset(size.width * 0.5, offset.dy + 8);
    final nodeBgPaint = Paint()
      ..color = const Color(0xFF22C55E)
      ..style = PaintingStyle.fill;
    final nodeBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Node shadow
    canvas.drawCircle(startNodeOffset + const Offset(0, 2), 15, Paint()..color = Colors.black26);
    canvas.drawCircle(startNodeOffset, 15, nodeBgPaint);
    canvas.drawCircle(startNodeOffset, 15, nodeBorderPaint);

    final numPainter = TextPainter(
      text: const TextSpan(
        text: '1',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          fontFamily: 'Fredoka',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    numPainter.paint(
      canvas,
      startNodeOffset - Offset(numPainter.width / 2, numPainter.height / 2),
    );

    // 3. Finish Red Flag 🚩 at the bottom
    final flagOffset = Offset(offset.dx + 18, offset.dy + textPainterRoad.height - 24);
    final flagPainter = TextPainter(
      text: const TextSpan(
        text: '🚩',
        style: TextStyle(fontSize: 24),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    flagPainter.paint(canvas, flagOffset);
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
