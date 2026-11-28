import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/living_kids_background.dart';

class MatchConnectionItem {
  final String id;
  final String label;
  final String speech;
  final String? imagePath;
  final String emoji;

  const MatchConnectionItem({
    required this.id,
    required this.label,
    required this.speech,
    this.imagePath,
    required this.emoji,
  });
}

class KidsMatchingGameScreen extends ConsumerStatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int? initialRound;
  final bool singleRoundMode;

  const KidsMatchingGameScreen({
    super.key,
    this.level,
    this.unit,
    this.initialRound,
    this.singleRoundMode = false,
  });

  @override
  ConsumerState<KidsMatchingGameScreen> createState() => _KidsMatchingGameScreenState();
}

class _KidsMatchingGameScreenState extends ConsumerState<KidsMatchingGameScreen>
    with TickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  late List<List<MatchConnectionPair>> _rounds;
  int _currentRound = 0;

  List<MatchConnectionItem> _leftCards = [];
  List<MatchConnectionItem> _rightCards = [];

  // Matched pairs: key = leftId, value = rightId
  final Map<String, String> _matchedPairs = {};

  // Hand-drawn drag state
  String? _draggingFromLeftId;
  Offset? _dragStartPos;
  Offset? _dragCurrentPos;

  // Error alert animation state
  String? _errorLeftId;
  String? _errorRightId;
  late AnimationController _shakeController;
  bool _isInteractingLock = false;

  // GlobalKeys for measuring card positions to draw connection lines
  final Map<String, GlobalKey> _leftKeys = {};
  final Map<String, GlobalKey> _rightKeys = {};

  // Success celebration
  late AnimationController _celebrationController;
  int _starsEarned = 0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _initRoundsData();
    final lvl = widget.level?.levelNumber ?? 1;
    final savedRound = (widget.unit != null)
        ? (widget.initialRound ?? 0)
        : (widget.initialRound ??
            KidsStateManager.instance.getActivityIndex(lvl, 'matching'));
    _currentRound = savedRound.clamp(0, _rounds.length - 1);

    _setupCurrentRound();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _celebrationController.dispose();
    _speechService.stopTts();
    super.dispose();
  }

  void _initRoundsData() {
    final unit = widget.unit;
    if (unit != null && unit.speakingWords.isNotEmpty) {
      final lvl = unit.levelNumber;
      final usedKeys = <String>{};
      final pairs = <MatchConnectionPair>[];
      for (int i = 0; i < unit.speakingWords.length; i++) {
        final sw = unit.speakingWords[i];
        final raw = (sw['word'] ?? '').trim();
        if (raw.isEmpty) continue;
        final cap = raw.length > 1
            ? '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}'
            : raw.toUpperCase();
        final leftLabel = lvl == 1
            ? '${raw[0].toUpperCase()}${raw[0].toLowerCase()}'
            : cap;
        if (!usedKeys.add(leftLabel.toLowerCase())) continue;
        final em = (sw['emoji'] ?? '⭐').trim();
        pairs.add(
          MatchConnectionPair(
            id: 'u_${unit.unitNumber}_$i',
            left: leftLabel,
            speech: lvl == 1 ? raw[0].toUpperCase() : cap,
            image: sw['image'] ?? 'assets/phonics/items/${raw.toLowerCase()}.png',
            emoji: em,
            rightWord: '$cap $em',
          ),
        );
      }
      if (pairs.isNotEmpty) {
        _rounds = [pairs];
        return;
      }
    }
    final lvl = widget.level?.levelNumber ?? 1;

    if (lvl == 2) {
      // Level 2: Short Vowels (CVC) Words & Pictures
      _rounds = [
        [
          MatchConnectionPair(id: 'c1', left: 'Cat', speech: 'Cat', image: 'assets/phonics/items/cat.png', emoji: '🐱', rightWord: 'Cat 🐱'),
          MatchConnectionPair(id: 'c2', left: 'Bat', speech: 'Bat', image: 'assets/phonics/items/bat.png', emoji: '🦇', rightWord: 'Bat 🦇'),
          MatchConnectionPair(id: 'c3', left: 'Hat', speech: 'Hat', image: 'assets/phonics/items/hat.png', emoji: '🎩', rightWord: 'Hat 🎩'),
          MatchConnectionPair(id: 'c4', left: 'Fan', speech: 'Fan', image: 'assets/phonics/items/fan.png', emoji: '🪭', rightWord: 'Fan 🪭'),
        ],
        [
          MatchConnectionPair(id: 'c5', left: 'Net', speech: 'Net', image: 'assets/phonics/items/net.png', emoji: '🕸️', rightWord: 'Net 🕸️'),
          MatchConnectionPair(id: 'c6', left: 'Bed', speech: 'Bed', image: 'assets/phonics/items/bed.png', emoji: '🛏️', rightWord: 'Bed 🛏️'),
          MatchConnectionPair(id: 'c7', left: 'Jet', speech: 'Jet', image: 'assets/phonics/items/jet.png', emoji: '✈️', rightWord: 'Jet ✈️'),
          MatchConnectionPair(id: 'c8', left: 'Hen', speech: 'Hen', image: 'assets/phonics/items/hen.png', emoji: '🐔', rightWord: 'Hen 🐔'),
        ],
        [
          MatchConnectionPair(id: 'c9', left: 'Pin', speech: 'Pin', image: 'assets/phonics/items/pin.png', emoji: '📌', rightWord: 'Pin 📌'),
          MatchConnectionPair(id: 'c10', left: 'Fig', speech: 'Fig', image: 'assets/phonics/items/fig.png', emoji: '🫐', rightWord: 'Fig 🫐'),
          MatchConnectionPair(id: 'c11', left: 'Pig', speech: 'Pig', image: 'assets/phonics/items/pig.png', emoji: '🐷', rightWord: 'Pig 🐷'),
          MatchConnectionPair(id: 'c12', left: 'Zip', speech: 'Zip', image: 'assets/phonics/items/zip.png', emoji: '🤐', rightWord: 'Zip 🤐'),
        ],
        [
          MatchConnectionPair(id: 'c13', left: 'Pot', speech: 'Pot', image: 'assets/phonics/items/pot.png', emoji: '🍲', rightWord: 'Pot 🍲'),
          MatchConnectionPair(id: 'c14', left: 'Top', speech: 'Top', image: 'assets/phonics/items/top.png', emoji: '🪀', rightWord: 'Top 🪀'),
          MatchConnectionPair(id: 'c15', left: 'Bug', speech: 'Bug', image: 'assets/phonics/items/bug.png', emoji: '🐞', rightWord: 'Bug 🐞'),
          MatchConnectionPair(id: 'c16', left: 'Sun', speech: 'Sun', image: 'assets/phonics/items/sun.png', emoji: '☀️', rightWord: 'Sun ☀️'),
        ],
      ];
    } else if (lvl == 3) {
      // Level 3: Long Vowels & Magic E
      _rounds = [
        [
          MatchConnectionPair(id: 'l1', left: 'Cake', speech: 'Cake', image: 'assets/phonics/items/cake.png', emoji: '🎂', rightWord: 'Cake 🎂'),
          MatchConnectionPair(id: 'l2', left: 'Bike', speech: 'Bike', image: 'assets/phonics/items/bike.png', emoji: '🚲', rightWord: 'Bike 🚲'),
          MatchConnectionPair(id: 'l3', left: 'Rose', speech: 'Rose', image: 'assets/phonics/items/rose.png', emoji: '🌹', rightWord: 'Rose 🌹'),
          MatchConnectionPair(id: 'l4', left: 'Kite', speech: 'Kite', image: 'assets/phonics/items/kite.png', emoji: '🪁', rightWord: 'Kite 🪁'),
        ],
        [
          MatchConnectionPair(id: 'l5', left: 'Bee', speech: 'Bee', image: 'assets/phonics/items/bee.png', emoji: '🐝', rightWord: 'Bee 🐝'),
          MatchConnectionPair(id: 'l6', left: 'Tree', speech: 'Tree', image: 'assets/phonics/items/tree.png', emoji: '🌳', rightWord: 'Tree 🌳'),
          MatchConnectionPair(id: 'l7', left: 'Boat', speech: 'Boat', image: 'assets/phonics/items/boat.png', emoji: '⛵', rightWord: 'Boat ⛵'),
          MatchConnectionPair(id: 'l8', left: 'Cube', speech: 'Cube', image: 'assets/phonics/items/cube.png', emoji: '🧊', rightWord: 'Cube 🧊'),
        ],
      ];
    } else if (lvl == 4) {
      // Level 4: Blends & Digraphs
      _rounds = [
        [
          MatchConnectionPair(id: 'b1', left: 'Ship', speech: 'Ship', image: 'assets/phonics/items/ship.png', emoji: '🚢', rightWord: 'Ship 🚢'),
          MatchConnectionPair(id: 'b2', left: 'Clock', speech: 'Clock', image: 'assets/phonics/items/clock.png', emoji: '⏰', rightWord: 'Clock ⏰'),
          MatchConnectionPair(id: 'b3', left: 'Flag', speech: 'Flag', image: 'assets/phonics/items/flag.png', emoji: '🚩', rightWord: 'Flag 🚩'),
          MatchConnectionPair(id: 'b4', left: 'Whale', speech: 'Whale', image: 'assets/phonics/items/whale.png', emoji: '🐋', rightWord: 'Whale 🐋'),
        ],
        [
          MatchConnectionPair(id: 'b5', left: 'Chick', speech: 'Chick', image: 'assets/phonics/items/chick.png', emoji: '🐥', rightWord: 'Chick 🐥'),
          MatchConnectionPair(id: 'b6', left: 'Three', speech: 'Three', image: 'assets/phonics/items/three.png', emoji: '3️⃣', rightWord: 'Three 3️⃣'),
          MatchConnectionPair(id: 'b7', left: 'Frog', speech: 'Frog', image: 'assets/phonics/items/frog.png', emoji: '🐸', rightWord: 'Frog 🐸'),
          MatchConnectionPair(id: 'b8', left: 'Drum', speech: 'Drum', image: 'assets/phonics/items/drum.png', emoji: '🥁', rightWord: 'Drum 🥁'),
        ],
      ];
    } else if (lvl == 5) {
      // Level 5: Advanced Phonics
      _rounds = [
        [
          MatchConnectionPair(id: 'a1', left: 'Car', speech: 'Car', image: 'assets/phonics/items/car.png', emoji: '🚗', rightWord: 'Car 🚗'),
          MatchConnectionPair(id: 'a2', left: 'Star', speech: 'Star', image: 'assets/phonics/items/star.png', emoji: '⭐', rightWord: 'Star ⭐'),
          MatchConnectionPair(id: 'a3', left: 'Horse', speech: 'Horse', image: 'assets/phonics/items/horse.png', emoji: '🐎', rightWord: 'Horse 🐎'),
          MatchConnectionPair(id: 'a4', left: 'Coin', speech: 'Coin', image: 'assets/phonics/items/coin.png', emoji: '🪙', rightWord: 'Coin 🪙'),
        ],
        [
          MatchConnectionPair(id: 'a5', left: 'Bird', speech: 'Bird', image: 'assets/phonics/items/bird.png', emoji: '🐦', rightWord: 'Bird 🐦'),
          MatchConnectionPair(id: 'a6', left: 'Boy', speech: 'Boy', image: 'assets/phonics/items/boy.png', emoji: '👦', rightWord: 'Boy 👦'),
          MatchConnectionPair(id: 'a7', left: 'House', speech: 'House', image: 'assets/phonics/items/house.png', emoji: '🏠', rightWord: 'House 🏠'),
          MatchConnectionPair(id: 'a8', left: 'Knight', speech: 'Knight', image: 'assets/phonics/items/knight.png', emoji: '🛡️', rightWord: 'Knight 🛡️'),
        ],
      ];
    } else {
      // Level 1: Letters to Anchor Words & Pictures
      _rounds = [
        [
          MatchConnectionPair(id: 'p1', left: 'Aa', speech: 'A', image: 'assets/phonics/items/apple.png', emoji: '🍎', rightWord: 'Apple 🍎'),
          MatchConnectionPair(id: 'p2', left: 'Bb', speech: 'B', image: 'assets/phonics/items/bear.png', emoji: '🐻', rightWord: 'Bear 🐻'),
          MatchConnectionPair(id: 'p3', left: 'Cc', speech: 'C', image: 'assets/phonics/items/cat.png', emoji: '🐱', rightWord: 'Cat 🐱'),
          MatchConnectionPair(id: 'p4', left: 'Dd', speech: 'D', image: 'assets/phonics/items/dog.png', emoji: '🐶', rightWord: 'Dog 🐶'),
        ],
        [
          MatchConnectionPair(id: 'p5', left: 'Ee', speech: 'E', image: 'assets/phonics/items/elephant.png', emoji: '🐘', rightWord: 'Elephant 🐘'),
          MatchConnectionPair(id: 'p6', left: 'Ff', speech: 'F', image: 'assets/phonics/items/fish.png', emoji: '🐟', rightWord: 'Fish 🐟'),
          MatchConnectionPair(id: 'p7', left: 'Gg', speech: 'G', image: 'assets/phonics/items/goat.png', emoji: '🐐', rightWord: 'Goat 🐐'),
          MatchConnectionPair(id: 'p8', left: 'Hh', speech: 'H', image: 'assets/phonics/items/horse.png', emoji: '🐴', rightWord: 'Horse 🐴'),
        ],
        [
          MatchConnectionPair(id: 'p9', left: 'Ll', speech: 'L', image: 'assets/phonics/items/lion.png', emoji: '🦁', rightWord: 'Lion 🦁'),
          MatchConnectionPair(id: 'p10', left: 'Mm', speech: 'M', image: 'assets/phonics/items/monkey.png', emoji: '🐵', rightWord: 'Monkey 🐵'),
          MatchConnectionPair(id: 'p11', left: 'Ss', speech: 'S', image: 'assets/phonics/items/sun.png', emoji: '☀️', rightWord: 'Sun ☀️'),
          MatchConnectionPair(id: 'p12', left: 'Zz', speech: 'Z', image: 'assets/phonics/items/zebra.png', emoji: '🦓', rightWord: 'Zebra 🦓'),
        ],
      ];
    }
  }

  void _setupCurrentRound() {
    final pairs = _rounds[_currentRound % _rounds.length];
    _leftCards = pairs.map((p) => MatchConnectionItem(
      id: p.id,
      label: p.left,
      speech: p.speech,
      imagePath: p.image,
      emoji: p.emoji,
    )).toList();

    _rightCards = pairs.map((p) => MatchConnectionItem(
      id: p.id,
      label: p.rightWord,
      speech: p.speech,
      imagePath: p.image,
      emoji: p.emoji,
    )).toList()..shuffle(Random());

    _matchedPairs.clear();
    _draggingFromLeftId = null;
    _dragStartPos = null;
    _dragCurrentPos = null;
    _errorLeftId = null;
    _errorRightId = null;

    _leftKeys.clear();
    _rightKeys.clear();
    for (final c in _leftCards) {
      _leftKeys[c.id] = GlobalKey();
    }
    for (final c in _rightCards) {
      _rightKeys[c.id] = GlobalKey();
    }

    final lvl = widget.level?.levelNumber ?? 1;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvl,
      activityType: 'matching',
      itemIndex: _currentRound % _rounds.length,
      label: 'Lv.$lvl Match R${(_currentRound % _rounds.length) + 1}',
    );

    setState(() {});
  }

  void _onDragStart(String leftId, Offset globalPos) {
    if (_isInteractingLock) return; // Locked during pronunciation to ensure child listens!
    if (_matchedPairs.containsKey(leftId)) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}

    // Silence during drag start to eliminate audio concurrency and keep child focused
    _speechService.stopTts();

    setState(() {
      _draggingFromLeftId = leftId;
      _dragStartPos = globalPos;
      _dragCurrentPos = globalPos;
      _errorLeftId = null;
      _errorRightId = null;
    });
  }

  void _onDragUpdate(Offset globalPos) {
    if (_draggingFromLeftId == null) return;
    setState(() {
      _dragCurrentPos = globalPos;
    });
  }

  void _onDragEnd() {
    if (_draggingFromLeftId == null || _dragCurrentPos == null) {
      setState(() {
        _draggingFromLeftId = null;
        _dragStartPos = null;
        _dragCurrentPos = null;
      });
      return;
    }

    // Check which right card the finger is dropped over
    String? droppedOnRightId;
    for (final entry in _rightKeys.entries) {
      final key = entry.value;
      final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final cardBox = renderBox.localToGlobal(Offset.zero) & renderBox.size;
        // Inflate hit area slightly for kids friendly touch
        if (cardBox.inflate(14).contains(_dragCurrentPos!)) {
          droppedOnRightId = entry.key;
          break;
        }
      }
    }

    if (droppedOnRightId != null) {
      _evaluateConnection(_draggingFromLeftId!, droppedOnRightId);
    } else {
      // Released in empty space: smoothly clear
      setState(() {
        _draggingFromLeftId = null;
        _dragStartPos = null;
        _dragCurrentPos = null;
      });
    }
  }

  void _evaluateConnection(String leftId, String rightId) async {
    final bool isCorrect = leftId == rightId;

    if (isCorrect) {
      // Success!
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}

      final lvl = widget.level?.levelNumber ?? 1;

      KidsStateManager.instance.incrementSolvedQuestions(lvl);

      setState(() {
        _isInteractingLock = true;
        _matchedPairs[leftId] = rightId;
        _draggingFromLeftId = null;
        _dragStartPos = null;
        _dragCurrentPos = null;
        _starsEarned += 5;
      });

      OfflineSoundEffects.instance.play(KidsSfx.chime);
      ref.read(sessionProvider.notifier).awardStars(5);

      // Check round completion
      if (_matchedPairs.length == _leftCards.length) {
        _celebrationController.forward(from: 0.0);
        OfflineSoundEffects.instance.play(KidsSfx.streak);
        await Future.delayed(const Duration(milliseconds: 900));
        if (mounted) {
          setState(() => _isInteractingLock = false);
          _advanceRound();
        }
      } else {
        if (mounted) {
          setState(() => _isInteractingLock = false);
        }
      }
    } else {
      // WRONG! Execute error shake, red alert warning, and dissolve line
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}

      OfflineSoundEffects.instance.play(KidsSfx.oops);

      setState(() {
        _errorLeftId = leftId;
        _errorRightId = rightId;
        _draggingFromLeftId = null;
        _dragStartPos = null;
        _dragCurrentPos = null;
      });

      _shakeController.forward(from: 0.0);

      // Wait 850ms then clear red alert error highlight
      await Future.delayed(const Duration(milliseconds: 850));
      if (mounted) {
        setState(() {
          _errorLeftId = null;
          _errorRightId = null;
        });
      }
    }
  }

  void _advanceRound() {
    if ((widget.singleRoundMode || widget.unit != null) && mounted) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _currentRound++;
      _setupCurrentRound();
    });
  }

  Offset? _getCardCenter(GlobalKey key) {
    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final pos = renderBox.localToGlobal(Offset.zero);
      return Offset(pos.dx + renderBox.size.width / 2, pos.dy + renderBox.size.height / 2);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: LivingKidsBackground(
        showButterflies: true,
        showClouds: true,
        showSparkles: true,
        child: SafeArea(
          child: Stack(
            children: [
              // 1. Interactive Matching Cards Content
              Column(
                children: [
                  // Top Navigation HUD
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            try {
                              HapticFeedback.lightImpact();
                            } catch (_) {}
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Color(0xFF1E293B)),
                          ),
                        ),

                        // Cushioned Pillow Title Banner
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ClayPillowCard(
                                borderRadius: 20,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                glowMode: ClayPillowGlow.gold,
                                showInnerNest: false,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.gesture_rounded, size: 18, color: Color(0xFFFF9500)),
                                    const SizedBox(width: 6),
                                    Text(
                                      'DRAG TO MATCH ✨',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF9A3412),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Cushioned Pillow Stars Badge
                        ClayPillowCard(
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          showInnerNest: false,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFB300)),
                              const SizedBox(width: 4),
                              Text(
                                '+$_starsEarned',
                                style: GoogleFonts.fredoka(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF5A3515),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Subtitle Hint
                  Text(
                    'Touch and drag a magic line to match cards 🎨',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF475569),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // The Two Columns (Left Items & Right Items)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          // Left Column
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _leftCards.map((item) {
                                final isMatched = _matchedPairs.containsKey(item.id);
                                final isError = _errorLeftId == item.id;
                                final isDragging = _draggingFromLeftId == item.id;

                                return _buildLeftMatchCard(
                                  item: item,
                                  key: _leftKeys[item.id]!,
                                  isMatched: isMatched,
                                  isError: isError,
                                  isDragging: isDragging,
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(width: 32),

                          // Right Column
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _rightCards.map((item) {
                                final isMatched = _matchedPairs.containsValue(item.id);
                                final isError = _errorRightId == item.id;

                                return _buildRightMatchCard(
                                  item: item,
                                  key: _rightKeys[item.id]!,
                                  isMatched: isMatched,
                                  isError: isError,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),

              // 2. Real-Time Hand-Drawn Connection Line Canvas
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MagicConnectionLinesPainter(
                      leftKeys: _leftKeys,
                      rightKeys: _rightKeys,
                      matchedPairs: _matchedPairs,
                      draggingStart: _dragStartPos,
                      draggingCurrent: _dragCurrentPos,
                      errorLeftPos: _errorLeftId != null && _leftKeys[_errorLeftId!] != null
                          ? _getCardCenter(_leftKeys[_errorLeftId!]!)
                          : null,
                      errorRightPos: _errorRightId != null && _rightKeys[_errorRightId!] != null
                          ? _getCardCenter(_rightKeys[_errorRightId!]!)
                          : null,
                    ),
                  ),
                ),
              ),

              // 3. Fullscreen Touch Listener for Hand Drawing Drag
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onPanDown: (details) {
                    final touch = details.globalPosition;
                    // Check if pressed inside any left card
                    for (final entry in _leftKeys.entries) {
                      final key = entry.value;
                      final box = key.currentContext?.findRenderObject() as RenderBox?;
                      if (box != null) {
                        final rect = box.localToGlobal(Offset.zero) & box.size;
                        if (rect.inflate(8).contains(touch)) {
                          _onDragStart(entry.key, touch);
                          break;
                        }
                      }
                    }
                  },
                  onPanUpdate: (details) {
                    _onDragUpdate(details.globalPosition);
                  },
                  onPanEnd: (_) => _onDragEnd(),
                  onPanCancel: () => _onDragEnd(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeftMatchCard({
    required MatchConnectionItem item,
    required GlobalKey key,
    required bool isMatched,
    required bool isError,
    required bool isDragging,
  }) {
    final glowMode = isMatched
        ? ClayPillowGlow.rainbow
        : (isError
            ? ClayPillowGlow.coral
            : (isDragging ? ClayPillowGlow.gold : ClayPillowGlow.none));

    final Widget card = KeyedSubtree(
      key: key,
      child: ClayPillowCard(
        height: 94,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        glowMode: glowMode,
        tintTop: isMatched
            ? const Color(0xFFF0FDF4)
            : (isError ? const Color(0xFFFFF1F2) : null),
        tintBottom: isMatched
            ? const Color(0xFFDCFCE7)
            : (isError ? const Color(0xFFFFE4E6) : null),
        child: Row(
          children: [
            // Shadow-cleaned cutout object directly nested on warm cream pillow card (zero flat white box!)
            SizedBox(
              width: 58,
              height: 58,
              child: item.imagePath != null
                  ? Padding(
                      padding: const EdgeInsets.all(2),
                      child: Image.asset(
                        item.imagePath!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                    )
                  : Center(child: Text(item.emoji, style: const TextStyle(fontSize: 32))),
            ),
            const SizedBox(width: 10),

            // Label
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.label,
                  style: GoogleFonts.fredoka(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: isMatched ? const Color(0xFF047857) : const Color(0xFF4A250B),
                  ),
                ),
              ),
            ),

            // Match or Error indicator
            if (isMatched)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 22)
            else if (isError)
              const Icon(Icons.error_outline_rounded, color: Color(0xFFE11D48), size: 22)
            else
              const Icon(Icons.drag_indicator_rounded, color: Color(0xFFC4A484), size: 18),
          ],
        ),
      ),
    );

    if (isError) {
      return AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final offset = sin(_shakeController.value * 6 * pi) * 6.0;
          return Transform.translate(offset: Offset(offset, 0), child: child);
        },
        child: card,
      );
    }

    return card;
  }

  Widget _buildRightMatchCard({
    required MatchConnectionItem item,
    required GlobalKey key,
    required bool isMatched,
    required bool isError,
  }) {
    final glowMode = isMatched
        ? ClayPillowGlow.rainbow
        : (isError ? ClayPillowGlow.coral : ClayPillowGlow.none);

    final Widget card = KeyedSubtree(
      key: key,
      child: ClayPillowCard(
        height: 94,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        glowMode: glowMode,
        tintTop: isMatched
            ? const Color(0xFFF0FDF4)
            : (isError ? const Color(0xFFFFF1F2) : null),
        tintBottom: isMatched
            ? const Color(0xFFDCFCE7)
            : (isError ? const Color(0xFFFFE4E6) : null),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: item.label.length <= 2
                ? ClayPuffyLetter(
                    text: item.label,
                    fontSize: 28,
                    colors: isMatched
                        ? const [Color(0xFF4ADE80), Color(0xFF15803D)]
                        : const [Color(0xFFFF8A65), Color(0xFFEA580C)],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.imagePath != null) ...[
                        Image.asset(
                          item.imagePath!,
                          width: 34,
                          height: 34,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 8),
                      ],
                      ClayPuffyLetter(
                        text: item.label.replaceAll(RegExp(r'[^a-zA-Z0-9\s\-]'), '').trim(),
                        fontSize: 28,
                        colors: isMatched
                            ? const [Color(0xFF4ADE80), Color(0xFF15803D)]
                            : null,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (isError) {
      return AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final offset = sin(_shakeController.value * 6 * pi) * 6.0;
          return Transform.translate(offset: Offset(offset, 0), child: child);
        },
        child: card,
      );
    }

    return card;
  }
}

class MatchConnectionPair {
  final String id;
  final String left;
  final String speech;
  final String? image;
  final String emoji;
  final String rightWord;

  const MatchConnectionPair({
    required this.id,
    required this.left,
    required this.speech,
    this.image,
    required this.emoji,
    required this.rightWord,
  });
}

class _MagicConnectionLinesPainter extends CustomPainter {
  final Map<String, GlobalKey> leftKeys;
  final Map<String, GlobalKey> rightKeys;
  final Map<String, String> matchedPairs;
  final Offset? draggingStart;
  final Offset? draggingCurrent;
  final Offset? errorLeftPos;
  final Offset? errorRightPos;

  _MagicConnectionLinesPainter({
    required this.leftKeys,
    required this.rightKeys,
    required this.matchedPairs,
    this.draggingStart,
    this.draggingCurrent,
    this.errorLeftPos,
    this.errorRightPos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Permanent Locked Matched Lines (Emerald Ribbon)
    final matchedPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = const Color(0xFF059669)
      ..style = PaintingStyle.fill;

    for (final entry in matchedPairs.entries) {
      final leftKey = leftKeys[entry.key];
      final rightKey = rightKeys[entry.value];
      if (leftKey != null && rightKey != null) {
        final p1 = _getCenter(leftKey);
        final p2 = _getCenter(rightKey);
        if (p1 != null && p2 != null) {
          _drawCurvedLine(canvas, p1, p2, matchedPaint);
          canvas.drawCircle(p1, 6.0, dotPaint);
          canvas.drawCircle(p2, 6.0, dotPaint);
        }
      }
    }

    // 2. Draw Active Hand-Drawn Drag Line (Glowing Amber Ribbon)
    if (draggingStart != null && draggingCurrent != null) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFF9500).withOpacity(0.35)
        ..strokeWidth = 10.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final dragPaint = Paint()
        ..color = const Color(0xFFFF9500)
        ..strokeWidth = 4.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      _drawCurvedLine(canvas, draggingStart!, draggingCurrent!, glowPaint);
      _drawCurvedLine(canvas, draggingStart!, draggingCurrent!, dragPaint);

      // Sparkling tip
      canvas.drawCircle(draggingCurrent!, 8.0, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawCircle(draggingCurrent!, 4.0, Paint()..color = Colors.white);
    }
  }

  void _drawCurvedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final path = Path()..moveTo(p1.dx, p1.dy);
    final midX = (p1.dx + p2.dx) / 2;
    path.cubicTo(midX, p1.dy, midX, p2.dy, p2.dx, p2.dy);
    canvas.drawPath(path, paint);
  }

  Offset? _getCenter(GlobalKey key) {
    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final pos = renderBox.localToGlobal(Offset.zero);
      return Offset(pos.dx + renderBox.size.width / 2, pos.dy + renderBox.size.height / 2);
    }
    return null;
  }

  @override
  bool shouldRepaint(covariant _MagicConnectionLinesPainter oldDelegate) => true;
}
