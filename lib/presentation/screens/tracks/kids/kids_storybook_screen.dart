import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';

class StoryPageData {
  final int pageNumber;
  final String title;
  final String sentence;
  final String illustrationEmoji;
  final String? imageAsset;
  final String keyWord;

  const StoryPageData({
    required this.pageNumber,
    required this.title,
    required this.sentence,
    required this.illustrationEmoji,
    this.imageAsset,
    required this.keyWord,
  });
}

class KidsStorybookScreen extends ConsumerStatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int? initialPage;

  const KidsStorybookScreen({
    super.key,
    this.level,
    this.unit,
    this.initialPage,
  });

  @override
  ConsumerState<KidsStorybookScreen> createState() => _KidsStorybookScreenState();
}

class _KidsStorybookScreenState extends ConsumerState<KidsStorybookScreen> {
  final OfflineSpeechService _speechService = OfflineSpeechService.instance;

  late final List<StoryPageData> _pages;
  int _currentPageIndex = 0;
  int _highlightedWordIndex = -1;
  bool _isPlayingNarration = false;

  @override
  void initState() {
    super.initState();
    _initStoryPages();
    final lvl = widget.level?.levelNumber ?? 1;
    final savedPage = widget.unit != null
        ? (widget.initialPage ?? 0)
        : (widget.initialPage ??
            KidsStateManager.instance.getLastStoryPageIndex(lvl));
    _currentPageIndex = savedPage.clamp(0, _pages.length - 1);
  }

  @override
  void dispose() {
    _speechService.stopTts();
    super.dispose();
  }

  void _initStoryPages() {
    final unit = widget.unit;
    if (unit != null && unit.speakingWords.isNotEmpty) {
      final words = unit.speakingWords;
      _pages = List.generate(words.length, (i) {
        final sw = words[i];
        final raw = (sw['word'] ?? 'WORD').trim();
        final cap = raw.length > 1
            ? '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}'
            : raw.toUpperCase();
        final ph = (sw['phonics'] ?? cap).trim();
        final em = (sw['emoji'] ?? '🌟').trim();
        final img = sw['image'] ?? 'assets/phonics/items/${raw.toLowerCase()}.png';
        return StoryPageData(
          pageNumber: i + 1,
          title: 'Unit ${unit.unitNumber}: $cap $em',
          sentence: 'Look at the bright $cap! Remember: $ph helps us read $cap with a smile.',
          illustrationEmoji: em,
          imageAsset: img,
          keyWord: cap,
        );
      });
      return;
    }
    final lvl = widget.level?.levelNumber ?? 1;

    if (lvl == 2) {
      // Level 2 Short Vowels CVC Story: The Orange Cat
      _pages = const [
        StoryPageData(
          pageNumber: 1,
          title: 'The Orange Cat',
          sentence: 'A cute orange cat wears a small red hat.',
          illustrationEmoji: '🐱',
          imageAsset: 'assets/phonics/items/cat.png',
          keyWord: 'Cat',
        ),
        StoryPageData(
          pageNumber: 2,
          title: 'Sweet Red Jam',
          sentence: 'The cat sees a jar of sweet strawberry jam.',
          illustrationEmoji: '🍓',
          imageAsset: 'assets/phonics/items/jam.png',
          keyWord: 'Jam',
        ),
        StoryPageData(
          pageNumber: 3,
          title: 'The Friendly Hen',
          sentence: 'A cheerful brown hen hops beside the soft bed.',
          illustrationEmoji: '🐔',
          imageAsset: 'assets/phonics/items/hen.png',
          keyWord: 'Hen',
        ),
        StoryPageData(
          pageNumber: 4,
          title: 'Party in the Sun',
          sentence: 'They eat warm buns and run in the bright sun!',
          illustrationEmoji: '☀️',
          imageAsset: 'assets/phonics/items/sun.png',
          keyWord: 'Sun',
        ),
      ];
    } else if (lvl == 3) {
      // Level 3 Long Vowels & Magic e Story
      _pages = const [
        StoryPageData(
          pageNumber: 1,
          title: 'Baking by the Lake',
          sentence: 'Let us bake a sweet cake beside the blue lake.',
          illustrationEmoji: '🎂',
          imageAsset: 'assets/phonics/items/cake.png',
          keyWord: 'Cake',
        ),
        StoryPageData(
          pageNumber: 2,
          title: 'The Red Bike',
          sentence: 'Ride a fast red bike and fly a bright kite!',
          illustrationEmoji: '🚲',
          imageAsset: 'assets/phonics/items/bike.png',
          keyWord: 'Bike',
        ),
        StoryPageData(
          pageNumber: 3,
          title: 'Busy Little Bee',
          sentence: 'A smiling yellow bee sits high on a green tree.',
          illustrationEmoji: '🐝',
          imageAsset: 'assets/phonics/items/bee.png',
          keyWord: 'Bee',
        ),
        StoryPageData(
          pageNumber: 4,
          title: 'Sailing in the Boat',
          sentence: 'A white goat sails a boat under the bright moon.',
          illustrationEmoji: '⛵',
          imageAsset: 'assets/phonics/items/boat.png',
          keyWord: 'Boat',
        ),
      ];
    } else if (lvl == 4) {
      // Level 4 Blends & Digraphs Story
      _pages = const [
        StoryPageData(
          pageNumber: 1,
          title: 'Clock on the Wall',
          sentence: 'A blue blanket and a red clock sit beside the plane.',
          illustrationEmoji: '⏰',
          imageAsset: 'assets/phonics/items/clock.png',
          keyWord: 'Clock',
        ),
        StoryPageData(
          pageNumber: 2,
          title: 'Frog on the Drum',
          sentence: 'The cheerful green frog beats a loud happy drum.',
          illustrationEmoji: '🐸',
          imageAsset: 'assets/phonics/items/frog.png',
          keyWord: 'Frog',
        ),
        StoryPageData(
          pageNumber: 3,
          title: 'Sailing Big Ship',
          sentence: 'Three playful dolphins swim beside the giant blue whale!',
          illustrationEmoji: '🐋',
          imageAsset: 'assets/phonics/items/whale.png',
          keyWord: 'Whale',
        ),
        StoryPageData(
          pageNumber: 4,
          title: 'Wishing on a Star',
          sentence: 'A bright yellow star shines high above the green flag.',
          illustrationEmoji: '⭐',
          imageAsset: 'assets/phonics/items/star.png',
          keyWord: 'Star',
        ),
      ];
    } else if (lvl == 5) {
      // Level 5 Advanced Phonics Story
      _pages = const [
        StoryPageData(
          pageNumber: 1,
          title: 'Horse on the Farm',
          sentence: 'A brown horse trots on the sunny green farm.',
          illustrationEmoji: '🐴',
          imageAsset: 'assets/phonics/items/horse.png',
          keyWord: 'Horse',
        ),
        StoryPageData(
          pageNumber: 2,
          title: 'The Fluffy Cloud',
          sentence: 'A soft white cloud floats high above the cozy house.',
          illustrationEmoji: '☁️',
          imageAsset: 'assets/phonics/items/cloud.png',
          keyWord: 'Cloud',
        ),
        StoryPageData(
          pageNumber: 3,
          title: 'Shiny Gold Coin',
          sentence: 'The happy boy finds a shiny gold coin near the castle.',
          illustrationEmoji: '🪙',
          imageAsset: 'assets/phonics/items/coin.png',
          keyWord: 'Coin',
        ),
        StoryPageData(
          pageNumber: 4,
          title: 'The Brave Knight',
          sentence: 'A brave knight crosses the bridge and reads a storybook!',
          illustrationEmoji: '🛡️',
          imageAsset: 'assets/phonics/items/knight.png',
          keyWord: 'Knight',
        ),
      ];
    } else {
      // Level 1 Phonics Story: Leo and the Apple
      _pages = const [
        StoryPageData(
          pageNumber: 1,
          title: 'The Great Apple Tree',
          sentence: 'Little lion Leo finds a tall green apple tree.',
          illustrationEmoji: '🍎',
          imageAsset: 'assets/phonics/items/apple.png',
          keyWord: 'Apple',
        ),
        StoryPageData(
          pageNumber: 2,
          title: 'The Busy Ant',
          sentence: 'A tiny ant climbs up high toward the red fruit.',
          illustrationEmoji: '🐜',
          imageAsset: 'assets/phonics/items/apple.png',
          keyWord: 'Ant',
        ),
        StoryPageData(
          pageNumber: 3,
          title: 'A Bouncy Surprise',
          sentence: 'The big juicy apple falls with a joyful bounce!',
          illustrationEmoji: '🌳',
          imageAsset: 'assets/phonics/items/apple.png',
          keyWord: 'Bounce',
        ),
        StoryPageData(
          pageNumber: 4,
          title: 'Sharing with Friends',
          sentence: 'Leo shares the delicious apple with all his jungle friends.',
          illustrationEmoji: '🦁',
          imageAsset: 'assets/phonics/items/lion.png',
          keyWord: 'Friends',
        ),
      ];
    }
  }

  void _readCurrentPage() async {
    if (_isPlayingNarration) {
      _stopNarration();
      return;
    }

    final page = _pages[_currentPageIndex];
    final words = page.sentence.split(' ');

    setState(() {
      _isPlayingNarration = true;
      _highlightedWordIndex = 0;
    });

    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    // Precise, synchronized word-by-word speech narration with natural articulation duration
    for (int i = 0; i < words.length; i++) {
      if (!mounted || !_isPlayingNarration) break;

      setState(() => _highlightedWordIndex = i);

      final cleanWord = words[i].replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
      if (cleanWord.isNotEmpty) {
        await _speechService.speak(cleanWord, slow: false);
        // Articulation duration calibrated so word plays in full without getting clipped
        final wordDurationMs = (cleanWord.length * 60 + 340).clamp(420, 780);
        await Future.delayed(Duration(milliseconds: wordDurationMs));
      }
    }

    if (mounted && _isPlayingNarration) {
      setState(() {
        _isPlayingNarration = false;
        _highlightedWordIndex = -1;
      });
    }
  }

  void _stopNarration() {
    _speechService.stopTts();
    if (mounted) {
      setState(() {
        _isPlayingNarration = false;
        _highlightedWordIndex = -1;
      });
    }
  }

  void _speakIndividualWord(String rawWord) async {
    final clean = rawWord.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
    if (clean.isEmpty) return;

    await _speechService.stopTts();
    if (mounted && _isPlayingNarration) {
      setState(() {
        _isPlayingNarration = false;
        _highlightedWordIndex = -1;
      });
    }

    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    await _speechService.speak(clean, slow: true);
  }

  void _nextPage() {
    _stopNarration();

    if (_currentPageIndex < _pages.length - 1) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentPageIndex++;
        _highlightedWordIndex = -1;
        _isPlayingNarration = false;
      });
      final lvl = widget.level?.levelNumber ?? 1;
      KidsStateManager.instance.setLastStoryPageIndex(lvl, _currentPageIndex);
    } else {
      _finishStorybook();
    }
  }

  void _prevPage() {
    _stopNarration();

    if (_currentPageIndex > 0) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentPageIndex--;
        _highlightedWordIndex = -1;
        _isPlayingNarration = false;
      });
      final lvl = widget.level?.levelNumber ?? 1;
      KidsStateManager.instance.setLastStoryPageIndex(lvl, _currentPageIndex);
    }
  }

  void _finishStorybook() async {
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
        skill: 'reading',
        score: 100,
        starsEarned: 20,
      );
      ref.read(sessionProvider.notifier).updateUser(result.updatedUser);
    }

    if (!mounted) return;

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
            const Icon(Icons.auto_stories_rounded, size: 32, color: Color(0xFF10B981)),
            const SizedBox(width: 8),
            Text(
              'Story Master! 📚',
              style: GoogleFonts.fredoka(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            ),
          ],
        ),
        content: Text(
          'You read the entire adventure story and collected 20 golden stars!',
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

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPageIndex];
    final words = page.sentence.split(' ');
    final isLastPage = _currentPageIndex == _pages.length - 1;

    return KidsSkyScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar HUD (Back, Page Indicator, Audio Narration)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Purple 3D Round Back Button
                  GestureDetector(
                    onTap: () {
                      _stopNarration();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFC084FC), Color(0xFFA855F7)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7E22CE).withOpacity(0.5),
                            offset: const Offset(0, 3),
                            blurRadius: 0,
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Page Indicator Capsule
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8EC),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFE0B2), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'Page ${_currentPageIndex + 1} of ${_pages.length}',
                      style: GoogleFonts.fredoka(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: KidsClayTheme.textCocoaDark,
                      ),
                    ),
                  ),

                  // Blue 3D Read Aloud Button
                  GestureDetector(
                    onTap: _readCurrentPage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1D4ED8).withOpacity(0.5),
                            offset: const Offset(0, 3),
                            blurRadius: 0,
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        _isPlayingNarration ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 2. Story Content Area (Illustration + Warm Cream Story Card)
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  children: [
                    // Illustration Frame (Cushioned Cream 3D Pillow Frame)
                    ClayPillowCard(
                      width: double.infinity,
                      height: 222,
                      borderRadius: 28,
                      padding: const EdgeInsets.all(14.0),
                      glowMode: ClayPillowGlow.gold,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (page.imageAsset != null && page.imageAsset!.isNotEmpty)
                              SizedBox(
                                height: 112,
                                child: Image.asset(
                                  page.imageAsset!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    page.illustrationEmoji,
                                    style: const TextStyle(fontSize: 72),
                                  ),
                                ),
                              )
                            else
                              Text(
                                page.illustrationEmoji,
                                style: const TextStyle(fontSize: 72),
                              ),
                            const SizedBox(height: 8),
                            ClayPillowCard(
                              borderRadius: 16,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                              showInnerNest: false,
                              tintTop: const Color(0xFFFFF8EC),
                              tintBottom: const Color(0xFFFFECC8),
                              child: Text(
                                page.title,
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Cushioned Cream Story Card with Karaoke Highlighting & Tap-Any-Word
                    ClayPillowCard(
                      width: double.infinity,
                      borderRadius: 26,
                      padding: const EdgeInsets.all(20),
                      showInnerNest: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Helper pill
                          Row(
                            children: [
                              const Icon(Icons.touch_app_rounded, size: 16, color: Color(0xFF0284C7)),
                              const SizedBox(width: 6),
                              Text(
                                'Tap any word to listen!',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0284C7),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Word-by-word interactive wrap
                          Wrap(
                            spacing: 6,
                            runSpacing: 8,
                            children: List.generate(words.length, (wIdx) {
                              final word = words[wIdx];
                              final isHighlighted = wIdx == _highlightedWordIndex;

                              return GestureDetector(
                                onTap: () => _speakIndividualWord(word),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isHighlighted
                                        ? const Color(0xFFFFD54F)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    border: isHighlighted
                                        ? Border.all(color: const Color(0xFFFF9500), width: 1.5)
                                        : null,
                                  ),
                                  child: Text(
                                    word,
                                    style: GoogleFonts.fredoka(
                                      fontSize: 20,
                                      fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
                                      color: isHighlighted
                                          ? const Color(0xFFB45309)
                                          : KidsClayTheme.textCocoaDark,
                                    ),
                                  ),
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
            ),

            // 3. Bottom Navigation Controls (Previous, Next / Finish)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Previous Page Button (Cushioned Pillow)
                  if (_currentPageIndex > 0)
                    ClayPillowCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                      showInnerNest: false,
                      onTap: _prevPage,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFF5A3515)),
                          const SizedBox(width: 4),
                          Text(
                            'PREVIOUS',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF5A3515),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(width: 80),

                  // Next Page or Finish Button
                  Clay3DButton.primary(
                    text: isLastPage ? 'FINISH ⭐' : 'NEXT ➔',
                    width: isLastPage ? 140 : 120,
                    height: 48,
                    fontSize: 15,
                    onTap: _nextPage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
