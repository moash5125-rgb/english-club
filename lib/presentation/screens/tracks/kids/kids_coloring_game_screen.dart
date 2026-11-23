import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../providers/app_providers.dart';

enum ColoringTargetMode { letter, picture }
enum ColoringTool { smartFill, freehandBrush }

class ColoringPageItem {
  final String title;
  final String letter;
  final String word;
  final String outlinePath;
  final String hint;

  const ColoringPageItem({
    required this.title,
    required this.letter,
    required this.word,
    required this.outlinePath,
    required this.hint,
  });
}

class KidsColoringGameScreen extends ConsumerStatefulWidget {
  const KidsColoringGameScreen({super.key});

  @override
  ConsumerState<KidsColoringGameScreen> createState() => _KidsColoringGameScreenState();
}

class _KidsColoringGameScreenState extends ConsumerState<KidsColoringGameScreen> {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  static const List<ColoringPageItem> pages = [
    ColoringPageItem(
      title: 'Apple',
      letter: 'Aa',
      word: 'Apple',
      outlinePath: 'assets/phonics/outlines/apple_outline.png',
      hint: 'A is for Apple 🍎',
    ),
    ColoringPageItem(
      title: 'Bear',
      letter: 'Bb',
      word: 'Bear',
      outlinePath: 'assets/phonics/outlines/bear_outline.png',
      hint: 'B is for Bear 🧸',
    ),
    ColoringPageItem(
      title: 'Cat',
      letter: 'Cc',
      word: 'Cat',
      outlinePath: 'assets/phonics/outlines/cat_outline.png',
      hint: 'C is for Cat 🐱',
    ),
    ColoringPageItem(
      title: 'Duck',
      letter: 'Dd',
      word: 'Duck',
      outlinePath: 'assets/phonics/outlines/duck_outline.png',
      hint: 'D is for Duck 🦆',
    ),
    ColoringPageItem(
      title: 'Elephant',
      letter: 'Ee',
      word: 'Elephant',
      outlinePath: 'assets/phonics/outlines/elephant_outline.png',
      hint: 'E is for Elephant 🐘',
    ),
    ColoringPageItem(
      title: 'Fish',
      letter: 'Ff',
      word: 'Fish',
      outlinePath: 'assets/phonics/outlines/fish_outline.png',
      hint: 'F is for Fish 🐟',
    ),
    ColoringPageItem(
      title: 'Lion',
      letter: 'Ll',
      word: 'Lion',
      outlinePath: 'assets/phonics/outlines/lion_outline.png',
      hint: 'L is for Lion 🦁',
    ),
    ColoringPageItem(
      title: 'Sun',
      letter: 'Ss',
      word: 'Sun',
      outlinePath: 'assets/phonics/outlines/sun_outline.png',
      hint: 'S is for Sun ☀️',
    ),
  ];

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
    _currentColor = _palette[0];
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
    await _speechService.speak('Wonderful artwork! You colored the letter and the picture perfectly!');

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
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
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
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    Text(
                      'COLOR & PAINT 🎨',
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE65100),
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
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSel ? const Color(0xFFFFBA20) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSel ? const Color(0xFFFF9500) : const Color(0xFFE2E8F0),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Text(
                                item.letter,
                                style: GoogleFonts.fredoka(
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? Colors.white : const Color(0xFF1E293B),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item.title,
                                style: GoogleFonts.fredoka(
                                  fontWeight: FontWeight.w600,
                                  color: isSel ? Colors.white : const Color(0xFF64748B),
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

              // Mode Switcher: [ 🔤 Color Letter ] vs [ 🍎 Color Picture ]
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_currentMode != ColoringTargetMode.letter) {
                            setState(() {
                              _currentMode = ColoringTargetMode.letter;
                            });
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: _currentMode == ColoringTargetMode.letter
                                ? const Color(0xFFFF9500)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _currentMode == ColoringTargetMode.letter
                                  ? const Color(0xFFFF9500)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '1. Color Letter 🔤',
                              style: GoogleFonts.fredoka(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _currentMode == ColoringTargetMode.letter
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_currentMode != ColoringTargetMode.picture) {
                            setState(() {
                              _currentMode = ColoringTargetMode.picture;
                            });
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: _currentMode == ColoringTargetMode.picture
                                ? const Color(0xFF0284C7)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _currentMode == ColoringTargetMode.picture
                                  ? const Color(0xFF0284C7)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '2. Color Picture 🖼️',
                              style: GoogleFonts.fredoka(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _currentMode == ColoringTargetMode.picture
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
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

              // 3. Coloring Canvas Card (With Zero-Bleed Boundary)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _currentMode == ColoringTargetMode.letter
                            ? const Color(0xFFFFD54F)
                            : const Color(0xFF93C5FD),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // A. Smart Fill Solid Color Layer (Always constrained inside outline)
                          if (_currentMode == ColoringTargetMode.letter && _letterFillColor != null)
                            Positioned.fill(
                              child: Center(
                                child: Text(
                                  currentPage.letter,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 165,
                                    fontWeight: FontWeight.w900,
                                    color: _letterFillColor,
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
                                      'assets/phonics/items/${currentPage.title.toLowerCase()}.png',
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Image.asset(
                                        currentPage.outlinePath,
                                        fit: BoxFit.contain,
                                      ),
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

                          // C. Crisp Black Line-Art Outline Layer (ALWAYS on top so color never bleeds over outline!)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: _currentMode == ColoringTargetMode.letter
                                    ? Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Thick bubble outline
                                          Text(
                                            currentPage.letter,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 165,
                                              fontWeight: FontWeight.w900,
                                              foreground: Paint()
                                                ..style = PaintingStyle.stroke
                                                ..strokeWidth = 6.5
                                                ..strokeJoin = StrokeJoin.round
                                                ..strokeCap = StrokeCap.round
                                                ..color = const Color(0xFF1E293B),
                                            ),
                                          ),
                                          // Inner dashed tracing guide
                                          Text(
                                            currentPage.letter,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 165,
                                              fontWeight: FontWeight.w900,
                                              foreground: Paint()
                                                ..style = PaintingStyle.stroke
                                                ..strokeWidth = 1.8
                                                ..color = const Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(28.0),
                                        child: Image.asset(
                                          currentPage.outlinePath,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) => const Icon(
                                            Icons.image_outlined,
                                            size: 80,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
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

              // 4. Color Palette & Save Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, -3),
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
