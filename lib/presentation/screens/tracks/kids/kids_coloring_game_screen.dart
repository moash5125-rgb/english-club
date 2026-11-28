import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';

enum ColoringTargetMode { letter, picture }
enum ColoringTool { smartFill, freehandBrush }

class ColoringPageItem {
  final String title;
  final String letter;
  final String word;
  final String? outlinePath;
  final String itemAssetPath;
  final String hint;

  const ColoringPageItem({
    required this.title,
    required this.letter,
    required this.word,
    this.outlinePath,
    required this.itemAssetPath,
    required this.hint,
  });
}

class KidsColoringGameScreen extends ConsumerStatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int? initialIndex;

  const KidsColoringGameScreen({
    super.key,
    this.level,
    this.unit,
    this.initialIndex,
  });

  @override
  ConsumerState<KidsColoringGameScreen> createState() => _KidsColoringGameScreenState();
}

class _KidsColoringGameScreenState extends ConsumerState<KidsColoringGameScreen> {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  late final List<ColoringPageItem> pages;

  List<ColoringPageItem> _buildUnitOrLevelPages(int lvl) {
    final levelAll = _buildLevelPages(lvl);
    final unit = widget.unit;
    if (unit == null || unit.speakingWords.isEmpty) return levelAll;

    final matched = <ColoringPageItem>[];
    for (final sw in unit.speakingWords) {
      final rawWord = (sw['word'] ?? '').trim();
      if (rawWord.isEmpty) continue;
      final capWord =
          rawWord[0].toUpperCase() + rawWord.substring(1).toLowerCase();
      final existing = levelAll.where(
        (p) =>
            p.word.toLowerCase() == rawWord.toLowerCase() ||
            p.title.toLowerCase() == rawWord.toLowerCase(),
      );
      if (existing.isNotEmpty) {
        matched.add(existing.first);
      } else {
        final letterLabel = lvl == 1
            ? '${rawWord[0].toUpperCase()}${rawWord[0].toLowerCase()}'
            : rawWord.toUpperCase();
        matched.add(
          ColoringPageItem(
            title: capWord,
            letter: letterLabel,
            word: capWord,
            itemAssetPath: sw['image'] ?? 'assets/phonics/items/${rawWord.toLowerCase()}.png',
            hint: '${sw['phonics'] ?? capWord} • ${rawWord.toUpperCase()} ${sw['emoji'] ?? '🎨'}',
          ),
        );
      }
    }
    return matched.isNotEmpty ? matched : levelAll;
  }

  List<ColoringPageItem> _buildLevelPages(int lvl) {
    if (lvl == 2) {
      return const [
        ColoringPageItem(title: 'Cat', letter: 'CAT', word: 'Cat', outlinePath: 'assets/phonics/outlines/cat_outline.png', itemAssetPath: 'assets/phonics/items/cat.png', hint: 'Short a • CAT 🐱'),
        ColoringPageItem(title: 'Jam', letter: 'JAM', word: 'Jam', itemAssetPath: 'assets/phonics/items/jam.png', hint: 'Short a • JAM 🍓'),
        ColoringPageItem(title: 'Hen', letter: 'HEN', word: 'Hen', itemAssetPath: 'assets/phonics/items/hen.png', hint: 'Short e • HEN 🐔'),
        ColoringPageItem(title: 'Pig', letter: 'PIG', word: 'Pig', itemAssetPath: 'assets/phonics/items/pig.png', hint: 'Short i • PIG 🐷'),
        ColoringPageItem(title: 'Sun', letter: 'SUN', word: 'Sun', outlinePath: 'assets/phonics/outlines/sun_outline.png', itemAssetPath: 'assets/phonics/items/sun.png', hint: 'Short u • SUN ☀️'),
        ColoringPageItem(title: 'Bug', letter: 'BUG', word: 'Bug', itemAssetPath: 'assets/phonics/items/bug.png', hint: 'Short u • BUG 🐞'),
      ];
    } else if (lvl == 3) {
      return const [
        ColoringPageItem(title: 'Cake', letter: 'CAKE', word: 'Cake', itemAssetPath: 'assets/phonics/items/cake.png', hint: 'Magic e • CAKE 🎂'),
        ColoringPageItem(title: 'Bike', letter: 'BIKE', word: 'Bike', itemAssetPath: 'assets/phonics/items/bike.png', hint: 'Magic e • BIKE 🚲'),
        ColoringPageItem(title: 'Kite', letter: 'KITE', word: 'Kite', itemAssetPath: 'assets/phonics/items/kite.png', hint: 'Magic e • KITE 🪁'),
        ColoringPageItem(title: 'Bee', letter: 'BEE', word: 'Bee', itemAssetPath: 'assets/phonics/items/bee.png', hint: 'Long e • BEE 🐝'),
        ColoringPageItem(title: 'Tree', letter: 'TREE', word: 'Tree', itemAssetPath: 'assets/phonics/items/tree.png', hint: 'Long e • TREE 🌳'),
        ColoringPageItem(title: 'Boat', letter: 'BOAT', word: 'Boat', itemAssetPath: 'assets/phonics/items/boat.png', hint: 'Long o • BOAT ⛵'),
      ];
    } else if (lvl == 4) {
      return const [
        ColoringPageItem(title: 'Clock', letter: 'CL', word: 'Clock', itemAssetPath: 'assets/phonics/items/clock.png', hint: 'L-Blend • CLOCK ⏰'),
        ColoringPageItem(title: 'Flag', letter: 'FL', word: 'Flag', itemAssetPath: 'assets/phonics/items/flag.png', hint: 'L-Blend • FLAG 🚩'),
        ColoringPageItem(title: 'Drum', letter: 'DR', word: 'Drum', itemAssetPath: 'assets/phonics/items/drum.png', hint: 'R-Blend • DRUM 🥁'),
        ColoringPageItem(title: 'Frog', letter: 'FR', word: 'Frog', itemAssetPath: 'assets/phonics/items/frog.png', hint: 'R-Blend • FROG 🐸'),
        ColoringPageItem(title: 'Ship', letter: 'SH', word: 'Ship', itemAssetPath: 'assets/phonics/items/ship.png', hint: 'Digraph • SHIP 🚢'),
        ColoringPageItem(title: 'Whale', letter: 'WH', word: 'Whale', itemAssetPath: 'assets/phonics/items/whale.png', hint: 'Digraph • WHALE 🐋'),
      ];
    } else if (lvl == 5) {
      return const [
        ColoringPageItem(title: 'Car', letter: 'AR', word: 'Car', itemAssetPath: 'assets/phonics/items/car.png', hint: 'Bossy R • CAR 🚗'),
        ColoringPageItem(title: 'Star', letter: 'AR', word: 'Star', itemAssetPath: 'assets/phonics/items/star.png', hint: 'Bossy R • STAR ⭐'),
        ColoringPageItem(title: 'Horse', letter: 'OR', word: 'Horse', itemAssetPath: 'assets/phonics/items/horse.png', hint: 'Bossy R • HORSE 🐴'),
        ColoringPageItem(title: 'Owl', letter: 'OW', word: 'Owl', itemAssetPath: 'assets/phonics/items/owl.png', hint: 'Diphthong • OWL 🦉'),
        ColoringPageItem(title: 'Cloud', letter: 'OU', word: 'Cloud', itemAssetPath: 'assets/phonics/items/cloud.png', hint: 'Diphthong • CLOUD ☁️'),
        ColoringPageItem(title: 'Crown', letter: 'CR', word: 'Coin', itemAssetPath: 'assets/phonics/items/coin.png', hint: 'Team oi • COIN 🪙'),
      ];
    } else {
      return const [
        ColoringPageItem(title: 'Apple', letter: 'Aa', word: 'Apple', outlinePath: 'assets/phonics/outlines/apple_outline.png', itemAssetPath: 'assets/phonics/items/apple.png', hint: 'A is for Apple 🍎'),
        ColoringPageItem(title: 'Bear', letter: 'Bb', word: 'Bear', outlinePath: 'assets/phonics/outlines/bear_outline.png', itemAssetPath: 'assets/phonics/items/bear.png', hint: 'B is for Bear 🧸'),
        ColoringPageItem(title: 'Cat', letter: 'Cc', word: 'Cat', outlinePath: 'assets/phonics/outlines/cat_outline.png', itemAssetPath: 'assets/phonics/items/cat.png', hint: 'C is for Cat 🐱'),
        ColoringPageItem(title: 'Duck', letter: 'Dd', word: 'Duck', outlinePath: 'assets/phonics/outlines/duck_outline.png', itemAssetPath: 'assets/phonics/items/duck.png', hint: 'D is for Duck 🦆'),
        ColoringPageItem(title: 'Elephant', letter: 'Ee', word: 'Elephant', outlinePath: 'assets/phonics/outlines/elephant_outline.png', itemAssetPath: 'assets/phonics/items/elephant.png', hint: 'E is for Elephant 🐘'),
        ColoringPageItem(title: 'Fish', letter: 'Ff', word: 'Fish', outlinePath: 'assets/phonics/outlines/fish_outline.png', itemAssetPath: 'assets/phonics/items/fish.png', hint: 'F is for Fish 🐟'),
        ColoringPageItem(title: 'Lion', letter: 'Ll', word: 'Lion', outlinePath: 'assets/phonics/outlines/lion_outline.png', itemAssetPath: 'assets/phonics/items/lion.png', hint: 'L is for Lion 🦁'),
        ColoringPageItem(title: 'Sun', letter: 'Ss', word: 'Sun', outlinePath: 'assets/phonics/outlines/sun_outline.png', itemAssetPath: 'assets/phonics/items/sun.png', hint: 'S is for Sun ☀️'),
      ];
    }
  }

  int _selectedPageIndex = 0;
  ColoringTargetMode _currentMode = ColoringTargetMode.letter;
  ColoringTool _activeTool = ColoringTool.smartFill; // Smart Fill by default so color stays inside outline

  // Smart Fill state for Letter and Picture
  Color? _letterFillColor;
  Color? _pictureFillColor;

  // Freehand strokes state
  final List<_ColoringStroke> _strokes = [];
  _ColoringStroke? _activeStroke;

  final List<Color> _palette = [
    const Color(0xFFFF3366), // Strawberry Red
    const Color(0xFFFF9900), // Sunshine Orange
    const Color(0xFFFFD700), // Bright Yellow
    const Color(0xFF10B981), // Fresh Green
    const Color(0xFF0284C7), // Sky Blue
    const Color(0xFF8B5CF6), // Magic Purple
    const Color(0xFFFF66B2), // Bubble Pink
    const Color(0xFF8B5A2B), // Chocolate Brown
  ];

  late Color _currentColor;
  final double _strokeWidth = 14.0;

  @override
  void initState() {
    super.initState();
    final lvl = widget.level?.levelNumber ?? 1;
    pages = _buildUnitOrLevelPages(lvl);
    final savedIdx = widget.unit != null
        ? (widget.initialIndex ?? 0)
        : (widget.initialIndex ??
            KidsStateManager.instance.getActivityIndex(lvl, 'coloring'));
    _selectedPageIndex = savedIdx.clamp(0, pages.length - 1);
    _currentColor = _palette[0];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveColoringLocation();
    });
  }

  void _saveColoringLocation() {
    final lvl = widget.level?.levelNumber ?? 1;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvl,
      activityType: 'coloring',
      itemIndex: _selectedPageIndex,
      label: 'Lv.$lvl Color ${pages[_selectedPageIndex].title}',
    );
  }

  @override
  void dispose() {
    _speechService.stopTts();
    super.dispose();
  }

  void _clearCanvas() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    setState(() {
      _strokes.clear();
      _activeStroke = null;
      if (_currentMode == ColoringTargetMode.letter) {
        _letterFillColor = null;
      } else {
        _pictureFillColor = null;
      }
    });
  }

  void _undoStroke() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    setState(() {
      if (_strokes.isNotEmpty) {
        _strokes.removeLast();
      } else if (_currentMode == ColoringTargetMode.letter && _letterFillColor != null) {
        _letterFillColor = null;
      } else if (_currentMode == ColoringTargetMode.picture && _pictureFillColor != null) {
        _pictureFillColor = null;
      }
    });
  }

  void _saveArt() async {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
    ref.read(sessionProvider.notifier).awardStars(10);
    OfflineSoundEffects.instance.play(KidsSfx.streak);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFFFBA20), width: 2),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.palette_rounded, size: 26, color: Color(0xFFFFBA20)),
            const SizedBox(width: 8),
            Text(
              'Masterpiece Saved! 🎨',
              style: GoogleFonts.fredoka(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          'Great job! Your artwork is saved and you earned 10 Gold Stars! ⭐',
          textAlign: TextAlign.center,
          style: GoogleFonts.fredoka(
            color: const Color(0xFF475569),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF64748B),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'Keep Coloring 🖌️',
                  style: GoogleFonts.fredoka(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9500),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _selectedPageIndex = (_selectedPageIndex + 1) % pages.length;
                    _clearCanvas();
                  });
                  _saveColoringLocation();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Next Letter ➡️',
                      style: GoogleFonts.fredoka(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = pages[_selectedPageIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FD),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE9F3FE),
              Color(0xFFF7FAFD),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 22,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'COLOR & PAINT 🎨',
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFE65100),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: (_strokes.isNotEmpty || _letterFillColor != null || _pictureFillColor != null)
                              ? _undoStroke
                              : null,
                          icon: const Icon(Icons.undo_rounded),
                          color: (_strokes.isNotEmpty || _letterFillColor != null || _pictureFillColor != null)
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFCBD5E1),
                        ),
                        IconButton(
                          onPressed: _clearCanvas,
                          icon: const Icon(Icons.delete_outline_rounded),
                          color: const Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Character Page Selector
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: pages.length,
                  itemBuilder: (context, idx) {
                    final item = pages[idx];
                    final isSel = idx == _selectedPageIndex;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: GestureDetector(
                        onTap: () {
                          try {
                            HapticFeedback.selectionClick();
                          } catch (_) {}
                          setState(() {
                            _selectedPageIndex = idx;
                            _strokes.clear();
                            _letterFillColor = null;
                            _pictureFillColor = null;
                          });
                          _saveColoringLocation();
                        },
                        child: ClayPillowCard(
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          glowMode: isSel ? ClayPillowGlow.gold : ClayPillowGlow.none,
                          showInnerNest: false,
                          tintTop: isSel ? const Color(0xFFFFD54F) : null,
                          tintBottom: isSel ? const Color(0xFFFF9500) : null,
                          child: Row(
                            children: [
                              Text(
                                item.letter,
                                style: GoogleFonts.fredoka(
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? Colors.white : const Color(0xFF4A250B),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item.title,
                                style: GoogleFonts.fredoka(
                                  fontWeight: FontWeight.w600,
                                  color: isSel ? Colors.white : const Color(0xFF783F19),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Mode Switcher (Cushioned Pillow Tabs)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ClayPillowCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        glowMode: _currentMode == ColoringTargetMode.letter
                            ? ClayPillowGlow.gold
                            : ClayPillowGlow.none,
                        showInnerNest: false,
                        tintTop: _currentMode == ColoringTargetMode.letter
                            ? const Color(0xFFFFB800)
                            : null,
                        tintBottom: _currentMode == ColoringTargetMode.letter
                            ? const Color(0xFFFF9500)
                            : null,
                        onTap: () {
                          if (_currentMode != ColoringTargetMode.letter) {
                            setState(() {
                              _currentMode = ColoringTargetMode.letter;
                            });
                          }
                        },
                        child: Center(
                          child: Text(
                            '1. Color Letter 🔤',
                            style: GoogleFonts.fredoka(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _currentMode == ColoringTargetMode.letter
                                  ? Colors.white
                                  : const Color(0xFF6B4226),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClayPillowCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        glowMode: _currentMode == ColoringTargetMode.picture
                            ? ClayPillowGlow.sky
                            : ClayPillowGlow.none,
                        showInnerNest: false,
                        tintTop: _currentMode == ColoringTargetMode.picture
                            ? const Color(0xFF38BDF8)
                            : null,
                        tintBottom: _currentMode == ColoringTargetMode.picture
                            ? const Color(0xFF0284C7)
                            : null,
                        onTap: () {
                          if (_currentMode != ColoringTargetMode.picture) {
                            setState(() {
                              _currentMode = ColoringTargetMode.picture;
                            });
                          }
                        },
                        child: Center(
                          child: Text(
                            '2. Color Picture 🖼️',
                            style: GoogleFonts.fredoka(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _currentMode == ColoringTargetMode.picture
                                  ? Colors.white
                                  : const Color(0xFF6B4226),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Tool Selector: Smart Fill vs Magic Brush
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTool = ColoringTool.smartFill),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: _activeTool == ColoringTool.smartFill
                                ? const Color(0xFF10B981).withOpacity(0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _activeTool == ColoringTool.smartFill
                                  ? const Color(0xFF10B981)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_fix_high_rounded,
                                  size: 15,
                                  color: _activeTool == ColoringTool.smartFill
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF94A3B8)),
                              const SizedBox(width: 4),
                              Text(
                                'Smart Fill',
                                style: GoogleFonts.fredoka(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _activeTool == ColoringTool.smartFill
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTool = ColoringTool.freehandBrush),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: _activeTool == ColoringTool.freehandBrush
                                ? const Color(0xFF8B5CF6).withOpacity(0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _activeTool == ColoringTool.freehandBrush
                                  ? const Color(0xFF8B5CF6)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.brush_rounded,
                                  size: 15,
                                  color: _activeTool == ColoringTool.freehandBrush
                                      ? const Color(0xFF7C3AED)
                                      : const Color(0xFF94A3B8)),
                              const SizedBox(width: 4),
                              Text(
                                'Magic Brush',
                                style: GoogleFonts.fredoka(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _activeTool == ColoringTool.freehandBrush
                                      ? const Color(0xFF7C3AED)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // 3. Cushioned Pillow Coloring Canvas Card (With Zero-Bleed Boundary)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ClayPillowCard(
                    borderRadius: 28,
                    padding: EdgeInsets.zero,
                    glowMode: _currentMode == ColoringTargetMode.letter
                        ? ClayPillowGlow.gold
                        : ClayPillowGlow.sky,
                    showInnerNest: false,
                    tintTop: Colors.white,
                    tintBottom: const Color(0xFFFFFBF2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // A. Smart Fill Solid Color Layer (Always constrained inside outline)
                          if (_currentMode == ColoringTargetMode.letter && _letterFillColor != null)
                            Positioned.fill(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: Text(
                                      currentPage.letter,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 140,
                                        fontWeight: FontWeight.w900,
                                        color: _letterFillColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          else if (_currentMode == ColoringTargetMode.picture && _pictureFillColor != null)
                            Positioned.fill(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(28.0),
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      _pictureFillColor!,
                                      BlendMode.srcIn,
                                    ),
                                    child: Image.asset(
                                      currentPage.itemAssetPath,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => currentPage.outlinePath != null
                                          ? Image.asset(currentPage.outlinePath!, fit: BoxFit.contain)
                                          : const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // B. Freehand User Brush Strokes Canvas
                          Positioned.fill(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _ColoringPainter(
                                strokes: _strokes,
                                activeStroke: _activeStroke,
                              ),
                            ),
                          ),

                          // C. Crisp Cartoon Bubble Line-Art (ALWAYS on top so color stays inside outline)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: _currentMode == ColoringTargetMode.letter
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
                                        child: FittedBox(
                                          fit: BoxFit.contain,
                                          child: Text(
                                            currentPage.letter,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 140,
                                              fontWeight: FontWeight.w900,
                                              foreground: Paint()
                                                ..style = PaintingStyle.stroke
                                                ..strokeWidth = 6.0
                                                ..strokeJoin = StrokeJoin.round
                                                ..strokeCap = StrokeCap.round
                                                ..color = const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(28.0),
                                        child: currentPage.outlinePath != null
                                            ? Image.asset(
                                                currentPage.outlinePath!,
                                                fit: BoxFit.contain,
                                                errorBuilder: (_, __, ___) => _buildStencilFallback(currentPage),
                                              )
                                            : _buildStencilFallback(currentPage),
                                      ),
                              ),
                            ),
                          ),

                          // D. Touch Event Listener (Dispatches Smart-Fill or Brush Stroke)
                          Positioned.fill(
                            child: GestureDetector(
                              onTapDown: (details) {
                                if (_activeTool == ColoringTool.smartFill) {
                                  try {
                                    HapticFeedback.lightImpact();
                                  } catch (_) {}
                                  setState(() {
                                    if (_currentMode == ColoringTargetMode.letter) {
                                      _letterFillColor = _currentColor;
                                    } else {
                                      _pictureFillColor = _currentColor;
                                    }
                                  });
                                }
                              },
                              onPanStart: (details) {
                                if (_activeTool == ColoringTool.smartFill) {
                                  try {
                                    HapticFeedback.lightImpact();
                                  } catch (_) {}
                                  setState(() {
                                    if (_currentMode == ColoringTargetMode.letter) {
                                      _letterFillColor = _currentColor;
                                    } else {
                                      _pictureFillColor = _currentColor;
                                    }
                                  });
                                } else if (_activeTool == ColoringTool.freehandBrush) {
                                  final localPos = details.localPosition;
                                  setState(() {
                                    _activeStroke = _ColoringStroke(
                                      points: [localPos],
                                      color: _currentColor,
                                      width: _strokeWidth,
                                    );
                                  });
                                }
                              },
                              onPanUpdate: (details) {
                                if (_activeTool == ColoringTool.smartFill) {
                                  // Dragging with Smart Brush actively fills the selected target
                                  if (_currentMode == ColoringTargetMode.letter) {
                                    if (_letterFillColor != _currentColor) {
                                      setState(() => _letterFillColor = _currentColor);
                                    }
                                  } else {
                                    if (_pictureFillColor != _currentColor) {
                                      setState(() => _pictureFillColor = _currentColor);
                                    }
                                  }
                                } else if (_activeTool == ColoringTool.freehandBrush && _activeStroke != null) {
                                  final localPos = details.localPosition;
                                  setState(() {
                                    _activeStroke!.points.add(localPos);
                                  });
                                }
                              },
                              onPanEnd: (_) {
                                if (_activeStroke != null) {
                                  setState(() {
                                    _strokes.add(_activeStroke!);
                                    _activeStroke = null;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // 4. Cushioned Cream Color Palette & Save Bar
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFBF2), Color(0xFFF6E7CE)],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  border: const Border(
                    top: BorderSide(color: Color(0xFFEBD2B0), width: 2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF783F19).withOpacity(0.10),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  bottom: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        // Swatches (Horizontally Scrollable to prevent any screen overflow)
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: _palette.map((c) {
                                final isSel = _currentColor == c;
                                return GestureDetector(
                                  onTap: () {
                                    try {
                                      HapticFeedback.selectionClick();
                                    } catch (_) {}
                                    setState(() => _currentColor = c);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    width: isSel ? 32 : 24,
                                    height: isSel ? 32 : 24,
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSel ? const Color(0xFF1E293B) : Colors.black12,
                                        width: isSel ? 2.5 : 1.0,
                                      ),
                                      boxShadow: isSel
                                          ? [
                                              BoxShadow(
                                                color: c.withOpacity(0.4),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Save Button
                        TactilePress(
                          onTap: _saveArt,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFBA20), Color(0xFFFF9500)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF9500).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 18, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  'SAVE 🌟',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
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
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Crisp coloring stencil fallback when an item uses full-art asset instead of a separate _outline.png
  Widget _buildStencilFallback(ColoringPageItem page) {
    final isColored = _pictureFillColor != null;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        isColored ? const Color(0xFF1E293B).withOpacity(0.18) : const Color(0xFF94A3B8).withOpacity(0.38),
        BlendMode.srcATop,
      ),
      child: Image.asset(
        page.itemAssetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.image_outlined,
          size: 80,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }
}

class _ColoringStroke {
  final List<Offset> points;
  final Color color;
  final double width;

  _ColoringStroke({
    required this.points,
    required this.color,
    required this.width,
  });
}

class _ColoringPainter extends CustomPainter {
  final List<_ColoringStroke> strokes;
  final _ColoringStroke? activeStroke;

  _ColoringPainter({
    required this.strokes,
    required this.activeStroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _drawStroke(canvas, s);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }
  }

  void _drawStroke(Canvas canvas, _ColoringStroke stroke) {
    if (stroke.points.isEmpty) return;
    final paint = Paint()
      ..color = stroke.color.withOpacity(0.80)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke.width
      ..style = PaintingStyle.stroke;

    if (stroke.points.length == 1) {
      canvas.drawCircle(stroke.points.first, stroke.width / 2, paint..style = PaintingStyle.fill);
      return;
    }

    final path = Path();
    path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
    for (int i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ColoringPainter oldDelegate) => true;
}
