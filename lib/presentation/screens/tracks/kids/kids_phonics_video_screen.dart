import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/living_kids_background.dart';

class PhonicsShowcaseGroup {
  final String soundSymbol;
  final String soundNameAr;
  final List<PhonicsShowcaseCard> items;

  const PhonicsShowcaseGroup({
    required this.soundSymbol,
    required this.soundNameAr,
    required this.items,
  });
}

class PhonicsShowcaseCard {
  final String word;
  final String arabic;
  final String imagePath;
  final String speechSentence;
  final String emoji;

  const PhonicsShowcaseCard({
    required this.word,
    this.arabic = '',
    required this.imagePath,
    required this.speechSentence,
    required this.emoji,
  });
}

class KidsPhonicsVideoScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final KidsUnitSpec? unit;
  final int? initialGroupIndex;

  const KidsPhonicsVideoScreen({
    super.key,
    required this.level,
    this.unit,
    this.initialGroupIndex,
  });

  @override
  ConsumerState<KidsPhonicsVideoScreen> createState() => _KidsPhonicsVideoScreenState();
}

class _KidsPhonicsVideoScreenState extends ConsumerState<KidsPhonicsVideoScreen>
    with TickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  late List<PhonicsShowcaseGroup> _groups;
  int _currentGroupIndex = 0;
  int _currentCardIndex = 0;

  bool _isPlaying = true;
  Timer? _autoPlayTimer;

  late AnimationController _cardTransitionController;
  late Animation<double> _cardScaleAnimation;
  late Animation<Offset> _cardSlideAnimation;

  @override
  void initState() {
    super.initState();
    _initGroupsData();

    final lvl = widget.level.levelNumber;
    final savedGrp = widget.unit != null
        ? (widget.initialGroupIndex ?? 0)
        : (widget.initialGroupIndex ??
            KidsStateManager.instance.getActivityIndex(lvl, 'videos'));
    _currentGroupIndex = savedGrp.clamp(0, _groups.length - 1);

    _cardTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _cardScaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _cardTransitionController, curve: Curves.easeOutBack),
    );

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0.2, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cardTransitionController, curve: Curves.easeOutCubic),
    );

    _cardTransitionController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveVideoResumeLocation();
      _startCurrentItemCycle();
    });
  }

  void _saveVideoResumeLocation() {
    final lvl = widget.level.levelNumber;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvl,
      activityType: 'videos',
      itemIndex: _currentGroupIndex,
      label: 'Lv.$lvl TV ${_groups[_currentGroupIndex].soundSymbol}',
    );
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _cardTransitionController.dispose();
    _speechService.stopTts();
    super.dispose();
  }

  void _initGroupsData() {
    final unit = widget.unit;
    if (unit != null && unit.speakingWords.isNotEmpty) {
      _groups = [
        PhonicsShowcaseGroup(
          soundSymbol: unit.title,
          soundNameAr: 'Unit ${unit.unitNumber} • ${unit.subtitle}',
          items: unit.speakingWords.map((sw) {
            final raw = (sw['word'] ?? 'WORD').trim();
            final cap = raw.length > 1
                ? '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}'
                : raw.toUpperCase();
            final ph = (sw['phonics'] ?? cap).trim();
            return PhonicsShowcaseCard(
              word: cap,
              imagePath: sw['image'] ?? 'assets/phonics/items/${raw.toLowerCase()}.png',
              speechSentence: '$ph makes $cap',
              emoji: sw['emoji'] ?? '🌟',
            );
          }).toList(),
        ),
      ];
      return;
    }
    final lvl = widget.level.levelNumber;
    if (lvl == 2) {
      _groups = const [
        PhonicsShowcaseGroup(
          soundSymbol: '-at',
          soundNameAr: 'Short -at Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Cat', imagePath: 'assets/phonics/items/cat.png', speechSentence: '-at makes Cat', emoji: '🐱'),
            PhonicsShowcaseCard(word: 'Bat', imagePath: 'assets/phonics/items/bat.png', speechSentence: '-at makes Bat', emoji: '🦇'),
            PhonicsShowcaseCard(word: 'Hat', imagePath: 'assets/phonics/items/hat.png', speechSentence: '-at makes Hat', emoji: '🎩'),
            PhonicsShowcaseCard(word: 'Rat', imagePath: 'assets/phonics/items/rat.png', speechSentence: '-at makes Rat', emoji: '🐀'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: '-an',
          soundNameAr: 'Short -an Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Fan', imagePath: 'assets/phonics/items/fan.png', speechSentence: '-an makes Fan', emoji: '🪭'),
            PhonicsShowcaseCard(word: 'Pan', imagePath: 'assets/phonics/items/pan.png', speechSentence: '-an makes Pan', emoji: '🍳'),
            PhonicsShowcaseCard(word: 'Can', imagePath: 'assets/phonics/items/can.png', speechSentence: '-an makes Can', emoji: '🥫'),
            PhonicsShowcaseCard(word: 'Van', imagePath: 'assets/phonics/items/van.png', speechSentence: '-an makes Van', emoji: '🚐'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: '-et',
          soundNameAr: 'Short -et Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Jet', imagePath: 'assets/phonics/items/jet.png', speechSentence: '-et makes Jet', emoji: '✈️'),
            PhonicsShowcaseCard(word: 'Net', imagePath: 'assets/phonics/items/net.png', speechSentence: '-et makes Net', emoji: '🕸️'),
            PhonicsShowcaseCard(word: 'Pet', imagePath: 'assets/phonics/items/dog.png', speechSentence: '-et makes Pet', emoji: '🐶'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: '-ig',
          soundNameAr: 'Short -ig Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Fig', imagePath: 'assets/phonics/items/fig.png', speechSentence: '-ig makes Fig', emoji: '🫐'),
            PhonicsShowcaseCard(word: 'Pig', imagePath: 'assets/phonics/items/pig.png', speechSentence: '-ig makes Pig', emoji: '🐷'),
            PhonicsShowcaseCard(word: 'Wig', imagePath: 'assets/phonics/items/wig.png', speechSentence: '-ig makes Wig', emoji: '💇'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: '-op',
          soundNameAr: 'Short -op Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Top', imagePath: 'assets/phonics/items/top.png', speechSentence: '-op makes Top', emoji: '🪀'),
            PhonicsShowcaseCard(word: 'Mop', imagePath: 'assets/phonics/items/mop.png', speechSentence: '-op makes Mop', emoji: '🧹'),
            PhonicsShowcaseCard(word: 'Hop', imagePath: 'assets/phonics/items/rabbit.png', speechSentence: '-op makes Hop', emoji: '🐰'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: '-ug',
          soundNameAr: 'Short -ug Phonics Chunk',
          items: [
            PhonicsShowcaseCard(word: 'Bug', imagePath: 'assets/phonics/items/bug.png', speechSentence: '-ug makes Bug', emoji: '🐞'),
            PhonicsShowcaseCard(word: 'Rug', imagePath: 'assets/phonics/items/rug.png', speechSentence: '-ug makes Rug', emoji: '🧶'),
            PhonicsShowcaseCard(word: 'Mug', imagePath: 'assets/phonics/items/mug.png', speechSentence: '-ug makes Mug', emoji: '☕'),
          ],
        ),
      ];
    } else if (lvl == 3) {
      _groups = const [
        PhonicsShowcaseGroup(
          soundSymbol: 'a_e',
          soundNameAr: 'Magic e with /eɪ/ Vowel',
          items: [
            PhonicsShowcaseCard(word: 'Cake', imagePath: 'assets/phonics/items/cake.png', speechSentence: 'Magic e makes Cake', emoji: '🎂'),
            PhonicsShowcaseCard(word: 'Lake', imagePath: 'assets/phonics/items/lake.png', speechSentence: 'Magic e makes Lake', emoji: '🏞️'),
            PhonicsShowcaseCard(word: 'Game', imagePath: 'assets/phonics/items/game.png', speechSentence: 'Magic e makes Game', emoji: '🎮'),
            PhonicsShowcaseCard(word: 'Gate', imagePath: 'assets/phonics/items/gate.png', speechSentence: 'Magic e makes Gate', emoji: '🚪'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'i_e',
          soundNameAr: 'Long i with Magic e',
          items: [
            PhonicsShowcaseCard(word: 'Bike', imagePath: 'assets/phonics/items/bike.png', speechSentence: 'Magic e makes Bike', emoji: '🚲'),
            PhonicsShowcaseCard(word: 'Kite', imagePath: 'assets/phonics/items/kite.png', speechSentence: 'Magic e makes Kite', emoji: '🪁'),
            PhonicsShowcaseCard(word: 'Five', imagePath: 'assets/phonics/items/five.png', speechSentence: 'Magic e makes Five', emoji: '5️⃣'),
            PhonicsShowcaseCard(word: 'Pine', imagePath: 'assets/phonics/items/pine.png', speechSentence: 'Magic e makes Pine', emoji: '🌲'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'ee / ea',
          soundNameAr: 'Long e Vowel Team',
          items: [
            PhonicsShowcaseCard(word: 'Bee', imagePath: 'assets/phonics/items/bee.png', speechSentence: 'Double e makes Bee', emoji: '🐝'),
            PhonicsShowcaseCard(word: 'Tree', imagePath: 'assets/phonics/items/tree.png', speechSentence: 'Double e makes Tree', emoji: '🌳'),
            PhonicsShowcaseCard(word: 'Leaf', imagePath: 'assets/phonics/items/leaf.png', speechSentence: 'e-a makes Leaf', emoji: '🍃'),
            PhonicsShowcaseCard(word: 'Peach', imagePath: 'assets/phonics/items/peach.png', speechSentence: 'e-a makes Peach', emoji: '🍑'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'oa / ow',
          soundNameAr: 'Long o Vowel Team',
          items: [
            PhonicsShowcaseCard(word: 'Boat', imagePath: 'assets/phonics/items/boat.png', speechSentence: 'o-a makes Boat', emoji: '⛵'),
            PhonicsShowcaseCard(word: 'Coat', imagePath: 'assets/phonics/items/coat.png', speechSentence: 'o-a makes Coat', emoji: '🧥'),
            PhonicsShowcaseCard(word: 'Snow', imagePath: 'assets/phonics/items/snow.png', speechSentence: 'o-w makes Snow', emoji: '❄️'),
          ],
        ),
      ];
    } else if (lvl == 4) {
      _groups = const [
        PhonicsShowcaseGroup(
          soundSymbol: 'bl / cl',
          soundNameAr: 'Consonant L-Blends',
          items: [
            PhonicsShowcaseCard(word: 'Blanket', imagePath: 'assets/phonics/items/blanket.png', speechSentence: 'b-l says Blanket', emoji: '🛏️'),
            PhonicsShowcaseCard(word: 'Clock', imagePath: 'assets/phonics/items/clock.png', speechSentence: 'c-l says Clock', emoji: '⏰'),
            PhonicsShowcaseCard(word: 'Cloud', imagePath: 'assets/phonics/items/cloud.png', speechSentence: 'c-l says Cloud', emoji: '☁️'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'sh- / ch-',
          soundNameAr: 'Consonant Digraphs',
          items: [
            PhonicsShowcaseCard(word: 'Ship', imagePath: 'assets/phonics/items/ship.png', speechSentence: 's-h says Ship', emoji: '🚢'),
            PhonicsShowcaseCard(word: 'Sheep', imagePath: 'assets/phonics/items/sheep.png', speechSentence: 's-h says Sheep', emoji: '🐑'),
            PhonicsShowcaseCard(word: 'Chick', imagePath: 'assets/phonics/items/chick.png', speechSentence: 'c-h says Chick', emoji: '🐥'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'th- / wh-',
          soundNameAr: 'Digraphs th & wh',
          items: [
            PhonicsShowcaseCard(word: 'Three', imagePath: 'assets/phonics/items/three.png', speechSentence: 't-h says Three', emoji: '3️⃣'),
            PhonicsShowcaseCard(word: 'Whale', imagePath: 'assets/phonics/items/whale.png', speechSentence: 'w-h says Whale', emoji: '🐋'),
            PhonicsShowcaseCard(word: 'Wheel', imagePath: 'assets/phonics/items/wheel.png', speechSentence: 'w-h says Wheel', emoji: '🛞'),
          ],
        ),
      ];
    } else if (lvl == 5) {
      _groups = const [
        PhonicsShowcaseGroup(
          soundSymbol: 'ar / or',
          soundNameAr: 'R-Controlled Vowels',
          items: [
            PhonicsShowcaseCard(word: 'Car', imagePath: 'assets/phonics/items/car.png', speechSentence: 'a-r says Car', emoji: '🚗'),
            PhonicsShowcaseCard(word: 'Star', imagePath: 'assets/phonics/items/star.png', speechSentence: 'a-r says Star', emoji: '⭐'),
            PhonicsShowcaseCard(word: 'Horse', imagePath: 'assets/phonics/items/horse.png', speechSentence: 'o-r says Horse', emoji: '🐎'),
            PhonicsShowcaseCard(word: 'Corn', imagePath: 'assets/phonics/items/corn.png', speechSentence: 'o-r says Corn', emoji: '🌽'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'oi / oy',
          soundNameAr: 'Vowel Diphthongs',
          items: [
            PhonicsShowcaseCard(word: 'Coin', imagePath: 'assets/phonics/items/coin.png', speechSentence: 'o-i says Coin', emoji: '🪙'),
            PhonicsShowcaseCard(word: 'Boy', imagePath: 'assets/phonics/items/boy.png', speechSentence: 'o-y says Boy', emoji: '👦'),
            PhonicsShowcaseCard(word: 'Toy', imagePath: 'assets/phonics/items/toy.png', speechSentence: 'o-y says Toy', emoji: '🧸'),
          ],
        ),
      ];
    } else {
      // Level 1: Alphabet A-Z Showcases
      _groups = const [
        PhonicsShowcaseGroup(
          soundSymbol: 'Aa',
          soundNameAr: 'Letter A Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Apple', imagePath: 'assets/phonics/items/apple.png', speechSentence: 'A is for Apple', emoji: '🍎'),
            PhonicsShowcaseCard(word: 'Alligator', imagePath: 'assets/phonics/items/alligator.png', speechSentence: 'A is for Alligator', emoji: '🐊'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'Bb',
          soundNameAr: 'Letter B Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Bear', imagePath: 'assets/phonics/items/bear.png', speechSentence: 'B is for Bear', emoji: '🐻'),
            PhonicsShowcaseCard(word: 'Bat', imagePath: 'assets/phonics/items/bat.png', speechSentence: 'B is for Bat', emoji: '🦇'),
            PhonicsShowcaseCard(word: 'Ball', imagePath: 'assets/phonics/items/ball.png', speechSentence: 'B is for Ball', emoji: '⚽'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'Cc',
          soundNameAr: 'Letter C Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Cat', imagePath: 'assets/phonics/items/cat.png', speechSentence: 'C is for Cat', emoji: '🐱'),
            PhonicsShowcaseCard(word: 'Car', imagePath: 'assets/phonics/items/car.png', speechSentence: 'C is for Car', emoji: '🚗'),
            PhonicsShowcaseCard(word: 'Cake', imagePath: 'assets/phonics/items/cake.png', speechSentence: 'C is for Cake', emoji: '🎂'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'Dd',
          soundNameAr: 'Letter D Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Dog', imagePath: 'assets/phonics/items/dog.png', speechSentence: 'D is for Dog', emoji: '🐶'),
            PhonicsShowcaseCard(word: 'Duck', imagePath: 'assets/phonics/items/duck.png', speechSentence: 'D is for Duck', emoji: '🦆'),
            PhonicsShowcaseCard(word: 'Drum', imagePath: 'assets/phonics/items/drum.png', speechSentence: 'D is for Drum', emoji: '🥁'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'Ee',
          soundNameAr: 'Letter E Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Elephant', imagePath: 'assets/phonics/items/elephant.png', speechSentence: 'E is for Elephant', emoji: '🐘'),
            PhonicsShowcaseCard(word: 'Egg', imagePath: 'assets/phonics/items/egg.png', speechSentence: 'E is for Egg', emoji: '🥚'),
          ],
        ),
        PhonicsShowcaseGroup(
          soundSymbol: 'Ff',
          soundNameAr: 'Letter F Phonics Words',
          items: [
            PhonicsShowcaseCard(word: 'Fish', imagePath: 'assets/phonics/items/fish.png', speechSentence: 'F is for Fish', emoji: '🐟'),
            PhonicsShowcaseCard(word: 'Frog', imagePath: 'assets/phonics/items/frog.png', speechSentence: 'F is for Frog', emoji: '🐸'),
            PhonicsShowcaseCard(word: 'Fan', imagePath: 'assets/phonics/items/fan.png', speechSentence: 'F is for Fan', emoji: '🪭'),
          ],
        ),
      ];
    }
  }

  void _startCurrentItemCycle() {
    _autoPlayTimer?.cancel();
    if (!mounted) return;

    final group = _groups[_currentGroupIndex];
    final currentCard = group.items[_currentCardIndex];

    _runPacedAudioCycle(group, currentCard);
  }

  String _extractSoundChunk(PhonicsShowcaseGroup group, PhonicsShowcaseCard card) {
    final rawSymbol = group.soundSymbol;
    if (rawSymbol.contains('/')) {
      final parts = rawSymbol.split('/').map((s) => s.trim().replaceAll('-', '')).toList();
      final wordLower = card.word.toLowerCase();
      for (final p in parts) {
        if (wordLower.contains(p.toLowerCase())) {
          return p;
        }
      }
      return parts.first;
    }
    return rawSymbol.replaceAll('-', '').trim();
  }

  Future<void> _runPacedAudioCycle(
      PhonicsShowcaseGroup group, PhonicsShowcaseCard currentCard) async {
    final lvl = widget.level.levelNumber;
    final int cycleGroup = _currentGroupIndex;
    final int cycleCard = _currentCardIndex;

    try {
      if (lvl == 1) {
        final letter = group.soundSymbol.isNotEmpty
            ? group.soundSymbol[0]
            : group.soundSymbol;
        await _speechService.speakSequence(
          [letter, currentCard.word, currentCard.word],
          slowFirst: true,
          pauseBetweenMs: 420,
        );
      } else {
        final chunk = _extractSoundChunk(group, currentCard);
        await _speechService.speakSequence(
          [chunk, currentCard.word, currentCard.word],
          slowFirst: true,
          pauseBetweenMs: 420,
        );
      }
    } catch (_) {}

    if (!mounted || _currentGroupIndex != cycleGroup || _currentCardIndex != cycleCard) {
      return;
    }

    // Display pause for child to comfortably absorb and repeat!
    if (_isPlaying) {
      _autoPlayTimer = Timer(const Duration(milliseconds: 2400), () {
        if (!mounted || !_isPlaying) return;
        if (_currentGroupIndex != cycleGroup || _currentCardIndex != cycleCard) return;
        _advanceToNextCard();
      });
    }
  }

  void _advanceToNextCard() {
    final group = _groups[_currentGroupIndex];
    if (_currentCardIndex < group.items.length - 1) {
      _animateToCard(_currentCardIndex + 1);
    } else {
      // Loop or go to next group
      if (_currentGroupIndex < _groups.length - 1) {
        _animateToGroup(_currentGroupIndex + 1);
      } else {
        _animateToGroup(0);
      }
    }
  }

  void _animateToCard(int nextIndex) {
    _autoPlayTimer?.cancel();
    _speechService.stopTts();
    _cardTransitionController.reset();
    setState(() {
      _currentCardIndex = nextIndex;
    });
    _cardTransitionController.forward();
    _saveVideoResumeLocation();
    _startCurrentItemCycle();
  }

  void _animateToGroup(int nextGroupIndex) {
    _autoPlayTimer?.cancel();
    _speechService.stopTts();
    _cardTransitionController.reset();
    setState(() {
      _currentGroupIndex = nextGroupIndex;
      _currentCardIndex = 0;
    });
    _cardTransitionController.forward();
    _saveVideoResumeLocation();
    _startCurrentItemCycle();
  }

  @override
  Widget build(BuildContext context) {
    final group = _groups[_currentGroupIndex];
    final item = group.items[_currentCardIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: LivingKidsBackground(
        showButterflies: true,
        showClouds: true,
        showSparkles: true,
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top HUD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button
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

                    // Title pill
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF3B82F6).withOpacity(0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                              border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.movie_filter_rounded, size: 18, color: Color(0xFFFF9500)),
                                const SizedBox(width: 6),
                                Text(
                                  'PHONICS THEATER 🎬',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Play/Pause Auto-Play Toggle
                    InkWell(
                      onTap: () {
                        try {
                          HapticFeedback.selectionClick();
                        } catch (_) {}
                        setState(() {
                          _isPlaying = !_isPlaying;
                          if (_isPlaying) {
                            _startCurrentItemCycle();
                          } else {
                            _autoPlayTimer?.cancel();
                            _speechService.stopTts();
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isPlaying ? const Color(0xFF10B981) : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: (_isPlaying ? const Color(0xFF10B981) : Colors.black).withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 22,
                          color: _isPlaying ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // 2. Sound Symbol Center Stage (Cushioned Pillow Card + Puffy Sound Letters)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ClayPillowCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  glowMode: ClayPillowGlow.gold,
                  showInnerNest: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ClayPuffyLetter(
                          text: group.soundSymbol,
                          fontSize: 28,
                          colors: const [Color(0xFFFF6584), Color(0xFFEA580C)],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        group.soundNameAr,
                        textAlign: TextAlign.center,
                        softWrap: true,
                        style: GoogleFonts.fredoka(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF5A3515),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 3. The Animated Showcase Video Theater Card (Cushioned 3D Pillow Stage)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: SlideTransition(
                      position: _cardSlideAnimation,
                      child: ScaleTransition(
                        scale: _cardScaleAnimation,
                        child: TactilePress(
                          onTap: () {
                            try {
                              HapticFeedback.lightImpact();
                            } catch (_) {}
                            _runPacedAudioCycle(group, item);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380, maxHeight: 420),
                            child: ClayPillowCard(
                              width: double.infinity,
                              borderRadius: 32,
                              padding: EdgeInsets.zero,
                              glowMode: ClayPillowGlow.gold,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(29),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Picture Stage
                                    Expanded(
                                      flex: 6,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Ambient Glow Circle
                                          Container(
                                            width: 200,
                                            height: 200,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  const Color(0xFFFFE082).withOpacity(0.38),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),

                                          // The Zero-Crop Picture
                                          Padding(
                                            padding: const EdgeInsets.all(22.0),
                                            child: Image.asset(
                                              item.imagePath,
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, __, ___) => Center(
                                                child: Text(
                                                  item.emoji,
                                                  style: const TextStyle(fontSize: 90),
                                                ),
                                              ),
                                            ),
                                          ),

                                          // Audio Speak Pill
                                          Positioned(
                                            top: 14,
                                            right: 14,
                                            child: Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: const LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFF0284C7).withOpacity(0.35),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 20),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Word and Translation Cream Cushion Ribbon
                                    Expanded(
                                      flex: 3,
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFFF8EB),
                                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(29)),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: ClayPuffyLetter(
                                                text: item.word,
                                                fontSize: 34,
                                                colors: const [Color(0xFFFF8A65), Color(0xFFEA580C)],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFEF3C7),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: const Color(0xFFFDE68A)),
                                              ),
                                              child: Text(
                                                'Sound: /${group.soundSymbol}/',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFFB45309),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 4. Dot Indicators for current group cards
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(group.items.length, (idx) {
                  final isCurrent = idx == _currentCardIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isCurrent ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isCurrent ? const Color(0xFFFF6584) : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 14),

              // 5. Sound Navigator Pills Strip at bottom
              Container(
                height: 52,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _groups.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final g = _groups[idx];
                    final isSelected = idx == _currentGroupIndex;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: ClayPillowCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        glowMode: isSelected ? ClayPillowGlow.gold : ClayPillowGlow.none,
                        showInnerNest: false,
                        tintTop: isSelected ? const Color(0xFFFFD54F) : null,
                        tintBottom: isSelected ? const Color(0xFFFF9500) : null,
                        onTap: () {
                          try {
                            HapticFeedback.selectionClick();
                          } catch (_) {}
                          _animateToGroup(idx);
                        },
                        child: Center(
                          child: Text(
                            g.soundSymbol,
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : const Color(0xFF5A3515),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
