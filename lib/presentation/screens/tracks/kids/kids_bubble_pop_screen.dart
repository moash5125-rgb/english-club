import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';

/// Sound Bubble Pop Game (Screen 06 variant)
/// Floating iridescent bubbles containing letters to pop based on audio prompts!
class KidsBubblePopScreen extends StatefulWidget {
  const KidsBubblePopScreen({super.key});

  @override
  State<KidsBubblePopScreen> createState() => _KidsBubblePopScreenState();
}

class _KidsBubblePopScreenState extends State<KidsBubblePopScreen>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  int _targetIndex = 0;
  late final AnimationController _floatAnim;

  final List<Map<String, String>> _challenges = [
    {'target': 'B', 'sound': '/b/ as in Ball', 'options': 'B,D,P,R'},
    {'target': 'A', 'sound': '/æ/ as in Apple', 'options': 'A,E,O,I'},
    {'target': 'S', 'sound': '/s/ as in Sun', 'options': 'S,C,Z,X'},
    {'target': 'T', 'sound': '/t/ as in Tiger', 'options': 'T,F,L,P'},
  ];

  @override
  void initState() {
    super.initState();
    _floatAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakTarget();
    });
  }

  @override
  void dispose() {
    _floatAnim.dispose();
    super.dispose();
  }

  void _speakTarget() {
    final current = _challenges[_targetIndex];
    OfflineSpeechService.instance.speak('Pop the letter ${current['target']}! ${current['sound']}');
  }

  void _onBubbleTapped(String letter) {
    final target = _challenges[_targetIndex]['target'];
    if (letter == target) {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}
      setState(() {
        _score += 10;
        if (_targetIndex < _challenges.length - 1) {
          _targetIndex++;
          _speakTarget();
        } else {
          _showWinModal();
        }
      });
      OfflineSpeechService.instance.speak('Pop! Excellent!');
    } else {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      OfflineSpeechService.instance.speak('Almost! Look for letter $target');
    }
  }

  void _showWinModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: KidsClayTheme.cardWarmCream,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                'BUBBLE CHAMPION! 🫧',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: KidsClayTheme.textCocoaDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You popped all letter bubbles correctly!\n+$_score Bonus Stars!',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),
              Clay3DButton.primary(
                text: 'AWESOME!',
                width: double.infinity,
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _challenges[_targetIndex];
    final letters = current['options']!.split(',');

    return KidsSkyScaffold(
      body: Column(
        children: [
          // Top HUD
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
                        '$_score',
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
                  onTap: _speakTarget,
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
          const SizedBox(height: 10),

          // Target Announcement Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF38BDF8), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎯 Pop: ', style: TextStyle(fontSize: 16)),
                Text(
                  'Letter ${current['target']} (${current['sound']})',
                  style: GoogleFonts.fredoka(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0284C7),
                  ),
                ),
              ],
            ),
          ),

          // Floating Bubbles Area
          Expanded(
            child: AnimatedBuilder(
              animation: _floatAnim,
              builder: (context, _) {
                final animVal = _floatAnim.value;
                return Center(
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: letters.map((letter) {
                      final offset = math.sin(animVal * math.pi + letters.indexOf(letter)) * 12.0;
                      return Transform.translate(
                        offset: Offset(0, offset),
                        child: GestureDetector(
                          onTap: () => _onBubbleTapped(letter),
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.85),
                                  const Color(0xFFBAE6FD).withValues(alpha: 0.7),
                                  const Color(0xFF7DD3FC).withValues(alpha: 0.85),
                                ],
                                stops: const [0.3, 0.7, 1.0],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.9),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                letter,
                                style: GoogleFonts.fredoka(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0369A1),
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
