import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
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

  const KidsStorybookScreen({super.key, this.level});

  @override
  ConsumerState<KidsStorybookScreen> createState() => _KidsStorybookScreenState();
}

class _KidsStorybookScreenState extends ConsumerState<KidsStorybookScreen> {
  final OfflineSpeechService _speechService = OfflineSpeechService.instance;

  late final List<StoryPageData> _pages;
  int _currentPageIndex = 0;
  int _highlightedWordIndex = -1;
  bool _isPlayingNarration = false;
  Timer? _karaokeTimer;

  @override
  void initState() {
    super.initState();
    _initStoryPages();
  }

  @override
  void dispose() {
    _karaokeTimer?.cancel();
    _speechService.stopTts();
    super.dispose();
  }

  void _initStoryPages() {
    final lvl = widget.level?.levelNumber ?? 1;

    if (lvl == 2) {
      // Level 2 CVC Story: The Cat and the Jam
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
      _karaokeTimer?.cancel();
      _speechService.stopTts();
      setState(() {
        _isPlayingNarration = false;
        _highlightedWordIndex = -1;
      });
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

    // Start Karaoke Timer
    int currentWord = 0;
    const wordDuration = Duration(milliseconds: 460);

    _karaokeTimer?.cancel();
    _karaokeTimer = Timer.periodic(wordDuration, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (currentWord < words.length - 1) {
        currentWord++;
        setState(() => _highlightedWordIndex = currentWord);
      } else {
        timer.cancel();
        setState(() {
          _isPlayingNarration = false;
          _highlightedWordIndex = -1;
        });
      }
    });

    await _speechService.speak(page.sentence, slow: false);
  }

  void _speakIndividualWord(String rawWord) async {
    final clean = rawWord.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
    if (clean.isEmpty) return;

    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    await _speechService.speak(clean, slow: true);
  }

  void _nextPage() {
    _karaokeTimer?.cancel();
    _speechService.stopTts();

    if (_currentPageIndex < _pages.length - 1) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentPageIndex++;
        _highlightedWordIndex = -1;
        _isPlayingNarration = false;
      });
    } else {
      _finishStorybook();
    }
  }

  void _prevPage() {
    _karaokeTimer?.cancel();
    _speechService.stopTts();

    if (_currentPageIndex > 0) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _currentPageIndex--;
        _highlightedWordIndex = -1;
        _isPlayingNarration = false;
      });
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
                    onTap: () => Navigator.of(context).pop(),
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
                    // Illustration Frame (Chunky 3D Wooden Border)
                    Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF5),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE8B688), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8D5A30).withOpacity(0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                page.illustrationEmoji,
                                style: const TextStyle(fontSize: 72),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFFFCC80)),
                                ),
                                child: Text(
                                  page.title,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Warm Cream Story Card with Karaoke Highlighting & Tap-Any-Word
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EC),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: const Color(0xFFFFE0B2), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8D5A30).withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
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
                  // Previous Page Button
                  if (_currentPageIndex > 0)
                    GestureDetector(
                      onTap: _prevPage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFF475569)),
                            const SizedBox(width: 4),
                            Text(
                              'PREVIOUS',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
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
