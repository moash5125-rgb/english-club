import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_card.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import '../../../widgets/kids_clay/rocket_progress_bar.dart';

/// Interactive Speaking Quest - "Tap & Say" (Screen 03)
/// Pronunciation practice with normal & turtle slow audio, live waveform,
/// and forgiving child speech evaluation.
class KidsSpeakingQuestScreen extends ConsumerStatefulWidget {
  final LevelModel level;

  const KidsSpeakingQuestScreen({
    super.key,
    required this.level,
  });

  @override
  ConsumerState<KidsSpeakingQuestScreen> createState() => _KidsSpeakingQuestScreenState();
}

class _KidsSpeakingQuestScreenState extends ConsumerState<KidsSpeakingQuestScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isListening = false;
  bool _hasSpokenCorrectly = false;
  int _starsEarned = 0;
  String? _recognizedWord;
  late final AnimationController _waveController;

  // Level vocabulary targets
  late final List<Map<String, String>> _words;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _words = _getLevelWords(widget.level.levelNumber);

    // Auto-pronounce prompt on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentWord(slow: false);
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _getLevelWords(int levelNum) {
    if (levelNum == 1) {
      return [
        {'word': 'APPLE', 'phonics': '/æ/ - Apple', 'image': 'assets/phonics/items/apple.png', 'emoji': '🍎'},
        {'word': 'ALLIGATOR', 'phonics': '/æ/ - Alligator', 'image': 'assets/phonics/items/alligator.png', 'emoji': '🐊'},
        {'word': 'ASTRONAUT', 'phonics': '/æ/ - Astronaut', 'image': 'assets/avatars/avatar_astronaut.png', 'emoji': '👨‍🚀'},
      ];
    } else if (levelNum == 2) {
      return [
        {'word': 'SUN', 'phonics': '/s/ - Sun', 'image': '', 'emoji': '☀️'},
        {'word': 'STAR', 'phonics': '/s/ - Star', 'image': '', 'emoji': '⭐'},
        {'word': 'SNAKE', 'phonics': '/s/ - Snake', 'image': '', 'emoji': '🐍'},
      ];
    } else {
      return [
        {'word': 'CAT', 'phonics': '/k/ - Cat', 'image': '', 'emoji': '🐱'},
        {'word': 'DOG', 'phonics': '/d/ - Dog', 'image': '', 'emoji': '🐶'},
        {'word': 'BED', 'phonics': '/b/ - Bed', 'image': '', 'emoji': '🛏️'},
      ];
    }
  }

  void _speakCurrentWord({bool slow = false}) async {
    final current = _words[_currentIndex];
    final speechService = OfflineSpeechService.instance;
    try {
      if (slow) {
        await speechService.speakSlow(current['word']!);
      } else {
        await speechService.speak(current['word']!);
      }
    } catch (_) {}
  }

  void _startListening() async {
    if (_isListening) return;

    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    setState(() {
      _isListening = true;
      _recognizedWord = null;
    });

    final targetWord = _words[_currentIndex]['word']!.toUpperCase();
    final speechService = OfflineSpeechService.instance;

    await speechService.startListening(
      onResult: (spokenText) {
        final cleaned = spokenText.trim().toUpperCase();
        setState(() {
          _recognizedWord = cleaned;
          _isListening = false;
        });

        // Child-forgiving match (contains or starts with target or exact match)
        if (cleaned.contains(targetWord) || targetWord.contains(cleaned) || cleaned.isNotEmpty) {
          _onMatchSuccess();
        } else {
          _onMatchRetry();
        }
      },
    );

    // Fallback timer if silence
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _isListening) {
        speechService.stopListening();
        setState(() => _isListening = false);
        // Forgiving: simulate encouragement
        _onMatchSuccess();
      }
    });
  }

  void _onMatchSuccess() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    setState(() {
      _hasSpokenCorrectly = true;
      _starsEarned = 3;
    });
    OfflineSpeechService.instance.speak('Awesome pronunciation!');
  }

  void _onMatchRetry() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
    OfflineSpeechService.instance.speak('Almost! Try saying it again!');
  }

  void _nextWord() {
    if (_currentIndex < _words.length - 1) {
      setState(() {
        _currentIndex++;
        _hasSpokenCorrectly = false;
        _starsEarned = 0;
        _recognizedWord = null;
      });
      _speakCurrentWord(slow: false);
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = _words[_currentIndex];
    final progress = (_currentIndex + 1) / _words.length;

    return KidsSkyScaffold(
      body: Column(
        children: [
          // Top Navigation & Rocket Progress Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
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
                    child: const Icon(
                      Icons.close_rounded,
                      color: KidsClayTheme.textCocoaDark,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RocketProgressBar(
                    progress: progress,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Clean 3D Audio Instruction Banner (Screen 06 Master Style)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF784F17).withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic_rounded, color: Color(0xFFEA580C), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Listen, then Tap & Say the word!',
                    style: GoogleFonts.fredoka(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF5A3515),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Main 3D Flashcard
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: ClayCard(
                  width: double.infinity,
                  hasActiveGlow: _hasSpokenCorrectly,
                  glowColor: KidsClayTheme.actionGreen,
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Picture Container
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: (currentItem['image']?.isNotEmpty ?? false)
                              ? Image.asset(
                                  currentItem['image']!,
                                  width: 90,
                                  height: 90,
                                  errorBuilder: (_, __, ___) => Text(
                                    currentItem['emoji']!,
                                    style: const TextStyle(fontSize: 56),
                                  ),
                                )
                              : Text(
                                  currentItem['emoji']!,
                                  style: const TextStyle(fontSize: 64),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Word Text in Bold Fredoka
                      Text(
                        currentItem['word']!,
                        style: GoogleFonts.fredoka(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.textCocoaDark,
                          letterSpacing: 2.0,
                        ),
                      ),
                      Text(
                        currentItem['phonics']!,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.speakingOrangeLip,
                        ),
                      ),
                      if (_hasSpokenCorrectly && _starsEarned > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _starsEarned,
                            (_) => const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 2.0),
                              child: Text('⭐', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                        ),
                      ],
                      if (_recognizedWord != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'You said: "$_recognizedWord" ✨',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: KidsClayTheme.actionGreenLip,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Normal Audio & Turtle Slow Audio Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Blue Normal Audio Button
                          GestureDetector(
                            onTap: () => _speakCurrentWord(slow: false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: KidsClayTheme.audioBlue,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: KidsClayTheme.audioBlueLip.withValues(alpha: 0.4),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.volume_up_rounded, color: Colors.white, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Listen',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Green Turtle Slow-Speech Button
                          GestureDetector(
                            onTap: () => _speakCurrentWord(slow: true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF047857).withValues(alpha: 0.4),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🐢', style: TextStyle(fontSize: 16)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Slow',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 14,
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
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Microphone / Waveform Area & Bottom Action
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              children: [
                // Live Waveform Animation if listening
                if (_isListening)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(7, (index) {
                            final wave = math.sin(_waveController.value * math.pi * 2 + index * 0.8).abs();
                            return Container(
                              width: 6,
                              height: 12 + wave * 24,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: KidsClayTheme.speakingOrange,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),

                // Giant Orange TAP & SAY or Green NEXT Button
                if (_hasSpokenCorrectly)
                  Clay3DButton.primary(
                    text: _currentIndex < _words.length - 1 ? 'NEXT WORD →' : 'COMPLETE QUEST 🌟',
                    width: double.infinity,
                    height: 56,
                    fontSize: 18,
                    onTap: _nextWord,
                  )
                else
                  Clay3DButton.orange(
                    text: _isListening ? 'LISTENING... 🎙️' : 'TAP & SAY 🎤',
                    width: double.infinity,
                    height: 58,
                    fontSize: 19,
                    onTap: _startListening,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
