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
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.close_rounded, color: KidsClayTheme.textCocoaDark),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: KidsClayTheme.cardWarmCream,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: KidsClayTheme.treasureGold, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 16)),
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
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: KidsClayTheme.audioBlue,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: KidsClayTheme.audioBlueLip.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.volume_up_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // 2. Centerpiece: Furry Blue Monster
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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
                      // Monster Body (Fluffy Blue Round Creature)
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Monster Eyes
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildEye(),
                                const SizedBox(width: 8),
                                _buildEye(),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Monster Mouth
                            Text(
                              _isSuccess ? '😋' : '😮',
                              style: const TextStyle(fontSize: 28),
                            ),
                          ],
                        ),
                      ),
                      // Monster Holding Picture Badge
                      Positioned(
                        bottom: -16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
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
                const SizedBox(height: 36),

                // 3. Wooden Letter Tray: C - A - [ ? ]
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7CCC8),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF8D6E63), width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLetterTile(puzzle['slot1'] as String),
                      const SizedBox(width: 10),
                      _buildLetterTile(puzzle['slot2'] as String),
                      const SizedBox(width: 10),
                      _buildSlotTile(
                        _selectedLetter ?? '?',
                        isFilled: _selectedLetter != null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 4. Bouncy Colorful Letter Options Tray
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
                  Clay3DButton.primary(
                    text: _currentIndex < _puzzles.length - 1 ? 'NEXT MONSTER →' : 'YOU WON! 🌟',
                    width: double.infinity,
                    height: 56,
                    fontSize: 18,
                    onTap: _nextPuzzle,
                  )
                else ...[
                  Text(
                    'Tap the missing letter to feed the monster!',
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
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEC4899),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFBE185D).withValues(alpha: 0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              opt,
                              style: GoogleFonts.fredoka(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildEye() {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            shape: BoxShape.circle,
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
