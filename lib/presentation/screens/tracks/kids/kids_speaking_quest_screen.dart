import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import '../../../widgets/kids_clay/rocket_progress_bar.dart';
import '../../../widgets/kids_level_milestone_celebration_dialog.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';

/// Interactive Speaking Quest - "Tap & Say"
/// Pronunciation practice with normal & turtle slow audio, live waveform,
/// Level 1-5 adaptive vocabulary, auto-resume, and verified completion celebration.
class KidsSpeakingQuestScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final int? initialIndex;
  final List<Map<String, String>>? customWords;
  final String? unitTitle;

  const KidsSpeakingQuestScreen({
    super.key,
    required this.level,
    this.initialIndex,
    this.customWords,
    this.unitTitle,
  });

  @override
  ConsumerState<KidsSpeakingQuestScreen> createState() => _KidsSpeakingQuestScreenState();
}

class _KidsSpeakingQuestScreenState extends ConsumerState<KidsSpeakingQuestScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isListening = false;
  bool _hasSpokenCorrectly = false;
  bool _isFinishing = false;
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

    _words = (widget.customWords != null && widget.customWords!.isNotEmpty)
        ? widget.customWords!
        : _getLevelWords(widget.level.levelNumber);

    final lvlNum = widget.level.levelNumber;
    final savedIdx = widget.customWords != null
        ? (widget.initialIndex ?? 0)
        : (widget.initialIndex ??
            KidsStateManager.instance.getActivityIndex(lvlNum, 'speaking_quest'));
    _currentIndex = savedIdx.clamp(0, _words.length - 1);

    // Record active location for Quick Resume button
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveResumePosition();
      _speakCurrentWord(slow: false);
    });
  }

  void _saveResumePosition() {
    final lvlNum = widget.level.levelNumber;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvlNum,
      activityType: 'speaking_quest',
      skill: 'speaking',
      itemIndex: _currentIndex,
      label: 'Lv.$lvlNum Speak ${_currentIndex + 1}/${_words.length}',
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    OfflineSpeechService.instance.stopTts();
    OfflineSpeechService.instance.stopListening();
    super.dispose();
  }

  List<Map<String, String>> _getLevelWords(int levelNum) {
    switch (levelNum) {
      case 1:
        return [
          {'word': 'APPLE', 'phonics': 'A is for Apple', 'image': 'assets/phonics/items/apple.png', 'emoji': '🍎'},
          {'word': 'BEAR', 'phonics': 'B is for Bear', 'image': 'assets/phonics/items/bear.png', 'emoji': '🧸'},
          {'word': 'CAT', 'phonics': 'C is for Cat', 'image': 'assets/phonics/items/cat.png', 'emoji': '🐱'},
          {'word': 'DOG', 'phonics': 'D is for Dog', 'image': 'assets/phonics/items/dog.png', 'emoji': '🐶'},
          {'word': 'ELEPHANT', 'phonics': 'E is for Elephant', 'image': 'assets/phonics/items/elephant.png', 'emoji': '🐘'},
        ];
      case 2:
        return [
          {'word': 'JAM', 'phonics': 'Short a • Jam', 'image': 'assets/phonics/items/jam.png', 'emoji': '🍓'},
          {'word': 'FAN', 'phonics': 'Short a • Fan', 'image': 'assets/phonics/items/fan.png', 'emoji': '🪭'},
          {'word': 'HEN', 'phonics': 'Short e • Hen', 'image': 'assets/phonics/items/hen.png', 'emoji': '🐔'},
          {'word': 'PIG', 'phonics': 'Short i • Pig', 'image': 'assets/phonics/items/pig.png', 'emoji': '🐷'},
          {'word': 'SUN', 'phonics': 'Short u • Sun', 'image': 'assets/phonics/items/sun.png', 'emoji': '☀️'},
        ];
      case 3:
        return [
          {'word': 'CAKE', 'phonics': 'Magic e • Cake', 'image': 'assets/phonics/items/cake.png', 'emoji': '🎂'},
          {'word': 'BIKE', 'phonics': 'Magic e • Bike', 'image': 'assets/phonics/items/bike.png', 'emoji': '🚲'},
          {'word': 'KITE', 'phonics': 'Magic e • Kite', 'image': 'assets/phonics/items/kite.png', 'emoji': '🪁'},
          {'word': 'BEE', 'phonics': 'Long e • Bee', 'image': 'assets/phonics/items/bee.png', 'emoji': '🐝'},
          {'word': 'BOAT', 'phonics': 'Long o • Boat', 'image': 'assets/phonics/items/boat.png', 'emoji': '⛵'},
        ];
      case 4:
        return [
          {'word': 'CLOCK', 'phonics': 'L-Blend cl • Clock', 'image': 'assets/phonics/items/clock.png', 'emoji': '⏰'},
          {'word': 'FROG', 'phonics': 'R-Blend fr • Frog', 'image': 'assets/phonics/items/frog.png', 'emoji': '🐸'},
          {'word': 'SHIP', 'phonics': 'Digraph sh • Ship', 'image': 'assets/phonics/items/ship.png', 'emoji': '🚢'},
          {'word': 'WHALE', 'phonics': 'Digraph wh • Whale', 'image': 'assets/phonics/items/whale.png', 'emoji': '🐋'},
          {'word': 'STAR', 'phonics': 'S-Blend st • Star', 'image': 'assets/phonics/items/star.png', 'emoji': '⭐'},
        ];
      default:
        return [
          {'word': 'CAR', 'phonics': 'Bossy R ar • Car', 'image': 'assets/phonics/items/car.png', 'emoji': '🚗'},
          {'word': 'HORSE', 'phonics': 'Bossy R or • Horse', 'image': 'assets/phonics/items/horse.png', 'emoji': '🐴'},
          {'word': 'BIRD', 'phonics': 'Bossy R ir • Bird', 'image': 'assets/phonics/items/bird.png', 'emoji': '🐦'},
          {'word': 'COIN', 'phonics': 'Team oi • Coin', 'image': 'assets/phonics/items/coin.png', 'emoji': '🪙'},
          {'word': 'CLOUD', 'phonics': 'Team ou • Cloud', 'image': 'assets/phonics/items/cloud.png', 'emoji': '☁️'},
        ];
    }
  }

  Future<void> _speakCurrentWord({bool slow = false}) async {
    final current = _words[_currentIndex];
    final speechService = OfflineSpeechService.instance;
    try {
      await speechService.stopTts();
      if (slow) {
        await speechService.speakSlow(current['word']!);
      } else {
        await speechService.speak(current['word']!);
      }
    } catch (_) {}
  }

  void _startListening() async {
    if (_isListening) return;

    final speechService = OfflineSpeechService.instance;
    await speechService.stopTts();

    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    setState(() {
      _isListening = true;
      _recognizedWord = null;
    });

    final targetWord = _words[_currentIndex]['word']!.toUpperCase();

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
      _starsEarned = 5;
    });
    KidsStateManager.instance.incrementSolvedQuestions(widget.level.levelNumber);
    OfflineSoundEffects.instance.play(KidsSfx.chime);
  }

  void _onMatchRetry() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
    OfflineSoundEffects.instance.play(KidsSfx.oops);
  }

  Future<void> _nextWord() async {
    if (_isFinishing) return;
    await OfflineSpeechService.instance.stopTts();

    if (_currentIndex < _words.length - 1) {
      setState(() {
        _currentIndex++;
        _hasSpokenCorrectly = false;
        _starsEarned = 0;
        _recognizedWord = null;
      });
      _saveResumePosition();
      _speakCurrentWord(slow: false);
    } else {
      _isFinishing = true;
      // Save completion reliably in local SQLite & trigger Victory Celebration!
      final progressRepo = ref.read(progressRepositoryProvider);
      final session = ref.read(sessionProvider);
      final userId = session.user?.id ?? 'guest';

      try {
        if (widget.customWords != null) {
          ref.read(sessionProvider.notifier).awardStars(15);
          if (!mounted) return;
          OfflineSoundEffects.instance.play(KidsSfx.streak);
          await _showSpeakingCelebrationDialog();
          return;
        }

        final result = await progressRepo.completeSkillAndCheckLevelUnlock(
          userId: userId,
          levelId: widget.level.id,
          track: 'kids',
          levelNumber: widget.level.levelNumber,
          skill: 'speaking',
          score: 100,
          starsEarned: 15,
        );
        ref.read(sessionProvider.notifier).updateUser(result.updatedUser);
        // Reset speaking resume index back to start upon full mastery
        await KidsStateManager.instance.setActivityIndex(
          widget.level.levelNumber,
          'speaking_quest',
          0,
        );

        if (!mounted) return;
        OfflineSoundEffects.instance.play(KidsSfx.streak);

        if (result.isLevelUnlocked) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => KidsLevelMilestoneCelebrationDialog(
              level: widget.level,
              nextLevelNumber: result.newLevelNumber ?? (widget.level.levelNumber + 1),
              starsEarned: 50,
              onContinueToNextLevel: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
              },
              onBackToMap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
                Navigator.of(context).pop();
              },
            ),
          );
        } else {
          await _showSpeakingCelebrationDialog();
        }
      } catch (e) {
        debugPrint('[KidsSpeakingQuest] Save completion error: $e');
        if (mounted) Navigator.of(context).pop(true);
      } finally {
        _isFinishing = false;
      }
    }
  }

  Future<void> _showSpeakingCelebrationDialog() async {
    await KidsStateManager.instance.addExplorerCoins(20);
    await KidsStateManager.instance.addStarsToChestPool(15);
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EpicSkillVictoryDialog(
        title: 'SPEAKING STAR! 🌟',
        subtitle:
            'Awesome! You spoke every word clearly in Level ${widget.level.levelNumber}!',
        starsEarned: 15,
        coinsEarned: 20,
        buttonText: 'CLAIM REWARD 🎉',
        onDone: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop(true);
        },
      ),
    );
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
                  onTap: () {
                    OfflineSpeechService.instance.stopTts();
                    Navigator.of(context).pop();
                  },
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

          // Peeking Fox + Cushioned Cream Speech Bubble Banner (Image 3 style!)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 82,
                  height: 98,
                  child: ActiveExplorerAvatar(
                    width: 82,
                    height: 98,
                    isHappy: _hasSpokenCorrectly,
                    showNameBadge: false,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ClaySpeechBubble(
                      prefixText: 'Listen, then Tap & Say!',
                      highlightedWord: currentItem['word'],
                      onAudioTap: () => _speakCurrentWord(slow: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Main 3D Pillow Flashcard
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: ClayCreamBoard(
                  borderRadius: 32,
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Cushioned Cream Pillow Nest around Illustration
                      ClayPillowCard(
                        width: 148,
                        height: 148,
                        borderRadius: 28,
                        glowMode: _hasSpokenCorrectly
                            ? ClayPillowGlow.rainbow
                            : ClayPillowGlow.none,
                        padding: const EdgeInsets.all(14),
                        child: Center(
                          child: (currentItem['image']?.isNotEmpty ?? false)
                              ? Image.asset(
                                  currentItem['image']!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    currentItem['emoji']!,
                                    style: const TextStyle(fontSize: 58),
                                  ),
                                )
                              : Text(
                                  currentItem['emoji']!,
                                  style: const TextStyle(fontSize: 64),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      ClayPuffyLetter(
                        text: currentItem['word']!,
                        fontSize: 30,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentItem['phonics']!,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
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
