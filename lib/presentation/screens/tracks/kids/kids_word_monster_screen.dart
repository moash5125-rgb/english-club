import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';

/// Word Monster Phonics Game (Screen 06)
/// Cute friendly blue monster needing letter feeding to complete CVC phonics words!
class KidsWordMonsterScreen extends StatefulWidget {
  const KidsWordMonsterScreen({super.key});

  @override
  State<KidsWordMonsterScreen> createState() => _KidsWordMonsterScreenState();
}

class _KidsWordMonsterScreenState extends State<KidsWordMonsterScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _stars = 85;
  String? _selectedLetter;
  bool _isSuccess = false;
  late final AnimationController _monsterAnim;

  final List<Map<String, dynamic>> _puzzles = [
    {
      'targetWord': 'CAT',
      'slot1': 'C',
      'slot2': 'A',
      'missing': 'T',
      'emoji': '🐱',
      'options': ['T', 'B', 'M', 'S', 'P'],
    },
    {
      'targetWord': 'DOG',
      'slot1': 'D',
      'slot2': 'O',
      'missing': 'G',
      'emoji': '🐶',
      'options': ['G', 'N', 'K', 'T', 'R'],
    },
    {
      'targetWord': 'BED',
      'slot1': 'B',
      'slot2': 'E',
      'missing': 'D',
      'emoji': '🛏️',
      'options': ['D', 'P', 'T', 'M', 'S'],
    },
    {
      'targetWord': 'SUN',
      'slot1': 'S',
      'slot2': 'U',
      'missing': 'N',
      'emoji': '☀️',
      'options': ['N', 'L', 'T', 'G', 'B'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _monsterAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentPuzzle();
    });
  }

  @override
  void dispose() {
    _monsterAnim.dispose();
    super.dispose();
  }

  void _speakCurrentPuzzle() {
    final puzzle = _puzzles[_currentIndex];
    OfflineSpeechService.instance.speak(
      'Feed the monster the letter ${puzzle['missing']} to make ${puzzle['targetWord']}!',
    );
  }

  void _onLetterTapped(String letter) {
    final puzzle = _puzzles[_currentIndex];
    if (letter == puzzle['missing']) {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}
      setState(() {
        _selectedLetter = letter;
        _isSuccess = true;
        _stars += 5;
      });
      OfflineSpeechService.instance.speak('Yum! ${puzzle['targetWord']}! Great job!');
    } else {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      OfflineSpeechService.instance.speak('Almost! Try another letter!');
    }
  }

  void _nextPuzzle() {
    if (_currentIndex < _puzzles.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedLetter = null;
        _isSuccess = false;
      });
      _speakCurrentPuzzle();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[_currentIndex];

    return KidsSkyScaffold(
      body: Column(
        children: [
          // 1. Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: KidsClayTheme.textCocoaDark),
                    ),
                  ),
                ),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: KidsClayTheme.cardWarmCream,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: KidsClayTheme.treasureGold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB300).withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/kids_clay/stars_hud_pill_3d.png',
                        width: 22,
                        height: 22,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Text('⭐', style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$_stars',
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.textCocoaDark,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _speakCurrentPuzzle,
                  child: Image.asset(
                    'assets/images/kids_clay/btn_audio_blue_3d.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: KidsClayTheme.audioBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.volume_up_rounded, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Centerpiece: Furry 3D Blue Monster (Screen 06)
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  AnimatedBuilder(
                    animation: _monsterAnim,
                    builder: (context, child) {
                      final bounce = _monsterAnim.value * 8.0;
                      return Transform.translate(
                        offset: Offset(0, -bounce),
                        child: child,
                      );
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Furry 3D Blue Monster Render
                        Image.asset(
                          'assets/images/kids_clay/blue_monster_3d.png',
                          width: 150,
                          height: 150,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            width: 130,
                            height: 130,
                            decoration: const BoxDecoration(
                              color: Color(0xFF38BDF8),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(child: Text('👾', style: TextStyle(fontSize: 48))),
                          ),
                        ),

                        // Monster Holding Picture Badge
                        Positioned(
                          bottom: -12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              puzzle['emoji'] as String,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 3. Wooden Letter Tray: C - A - [ ? ] (Screen 06)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Wooden Tray 3D Background
                      Image.asset(
                        'assets/images/kids_clay/wooden_tray_3d.png',
                        width: 280,
                        height: 90,
                        fit: BoxFit.fill,
                        errorBuilder: (_, __, ___) => Container(
                          width: 260,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD7CCC8),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF8D6E63), width: 3),
                          ),
                        ),
                      ),

                      // Floating Letter Tiles on Tray
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildLetterTile(puzzle['slot1'] as String),
                          const SizedBox(width: 12),
                          _buildLetterTile(puzzle['slot2'] as String),
                          const SizedBox(width: 12),
                          _buildSlotTile(
                            _selectedLetter ?? '?',
                            isFilled: _selectedLetter != null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // 4. Bouncy Colorful Letter Candies Tray (Screen 06)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: KidsClayTheme.cardWarmCream,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isSuccess)
                  GestureDetector(
                    onTap: _nextPuzzle,
                    child: Image.asset(
                      'assets/images/kids_clay/btn_next_green_3d.png',
                      height: 56,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Clay3DButton.primary(
                        text: _currentIndex < _puzzles.length - 1 ? 'NEXT MONSTER →' : 'YOU WON! 🌟',
                        width: double.infinity,
                        height: 56,
                        fontSize: 18,
                        onTap: _nextPuzzle,
                      ),
                    ),
                  )
                else ...[
                  Text(
                    'Tap the candy letter to feed the monster!',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: KidsClayTheme.textCocoaMedium,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: (puzzle['options'] as List<String>).map((opt) {
                      return GestureDetector(
                        onTap: () => _onLetterTapped(opt),
                        child: _buildCandyLetterTile(opt),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandyLetterTile(String letter) {
    final lower = letter.toLowerCase();
    const candyAssets = ['b', 'm', 'p', 's', 't'];
    if (candyAssets.contains(lower)) {
      return Image.asset(
        'assets/images/kids_clay/candy_letter_${lower}_3d.png',
        width: 54,
        height: 54,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallbackCandyCap(letter),
      );
    }
    return _buildFallbackCandyCap(letter);
  }

  Widget _buildFallbackCandyCap(String letter) {
    const candyColors = [
      Color(0xFFEC4899),
      Color(0xFF8B5CF6),
      Color(0xFF06B6D4),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
    ];
    final color = candyColors[letter.codeUnitAt(0) % candyColors.length];

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.8),
            color,
          ],
        ),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.fredoka(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.25),
                offset: const Offset(0, 1.5),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLetterTile(String letter) {
    return Container(
      width: 54,
      height: 60,
      decoration: BoxDecoration(
        color: KidsClayTheme.treasureGold,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: KidsClayTheme.treasureGoldLip.withValues(alpha: 0.5),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.fredoka(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSlotTile(String text, {required bool isFilled}) {
    return Container(
      width: 54,
      height: 60,
      decoration: BoxDecoration(
        color: isFilled ? KidsClayTheme.actionGreen : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFilled ? Colors.white : KidsClayTheme.speakingOrange,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isFilled
                ? KidsClayTheme.actionGreenLip.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: isFilled ? Colors.white : KidsClayTheme.speakingOrangeLip,
          ),
        ),
      ),
    );
  }
}
