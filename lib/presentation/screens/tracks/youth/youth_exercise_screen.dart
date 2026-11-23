import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/app_themes.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../../data/models/exercise_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../providers/app_providers.dart';

class YouthExerciseScreen extends ConsumerStatefulWidget {
  final LevelModel level;
  final String skill;

  const YouthExerciseScreen({
    super.key,
    required this.level,
    required this.skill,
  });

  @override
  ConsumerState<YouthExerciseScreen> createState() => _YouthExerciseScreenState();
}

class _YouthExerciseScreenState extends ConsumerState<YouthExerciseScreen>
    with SingleTickerProviderStateMixin {
  final OfflineSpeechService _speechService = OfflineSpeechService();

  List<ExerciseModel> _exercises = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  int _starsEarnedSession = 0;

  // Selected state
  String? _selectedOption;
  List<String> _assembledTiles = [];
  List<String> _availableTiles = [];
  String _spokenText = '';
  double _spokenScore = 0.0;
  bool _isListening = false;

  // Verdict state
  bool? _isCorrect;
  bool _isPlayingAudio = false;
  double _speechRate = 0.50; // normal speed

  late AnimationController _spectrumController;

  @override
  void initState() {
    super.initState();
    _spectrumController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _loadExercises();
  }

  @override
  void dispose() {
    _spectrumController.dispose();
    _speechService.stopTts();
    _speechService.stopListening();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    final curriculumRepo = ref.read(curriculumRepositoryProvider);
    final list = await curriculumRepo.getExercises(widget.level.id, skill: widget.skill);

    if (mounted) {
      setState(() {
        _exercises = list;
        _isLoading = false;
        _currentIndex = 0;
        _setupCurrentExercise();
      });
    }
  }

  void _setupCurrentExercise() {
    _selectedOption = null;
    _isCorrect = null;
    _spokenText = '';
    _spokenScore = 0.0;
    _isListening = false;

    if (_exercises.isEmpty || _currentIndex >= _exercises.length) return;
    final ex = _exercises[_currentIndex];

    // Setup writing tiles
    if (widget.skill.toLowerCase() == 'writing') {
      final answer = ex.correctAnswer.trim();
      final words = answer.split(' ');
      _availableTiles = List.from(words)..shuffle(Random(42));
      _assembledTiles = [];
    }

    // Auto-play audio on listening
    if (widget.skill.toLowerCase() == 'listening' && ex.audioText != null) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _playAudio(ex.audioText!);
      });
    }
  }

  Future<void> _playAudio(String text) async {
    if (!mounted) return;
    setState(() => _isPlayingAudio = true);
    await _speechService.speak(text, slow: _speechRate < 0.45);
    if (mounted) setState(() => _isPlayingAudio = false);
  }

  Future<void> _startVoiceRecognition(String target) async {
    if (_isListening) {
      await _speechService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    setState(() {
      _isListening = true;
      _spokenText = 'Recording phonetic pulse...';
    });

    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    await _speechService.startListening(
      onResult: (words) {
        if (!mounted) return;
        final score = _speechService.computePronunciationScore(target, words);
        setState(() {
          _spokenText = words;
          _spokenScore = score;
        });
      },
    );

    // Auto stop after 5s
    Future.delayed(const Duration(milliseconds: 5000), () {
      if (mounted && _isListening) {
        _speechService.stopListening();
        setState(() => _isListening = false);
      }
    });
  }

  void _checkAnswer() {
    if (_exercises.isEmpty) return;
    final currentEx = _exercises[_currentIndex];
    bool correct = false;

    final skill = widget.skill.toLowerCase();
    if (skill == 'listening' || skill == 'reading') {
      if (_selectedOption == null) return;
      correct = _selectedOption!.trim().toLowerCase() ==
          currentEx.correctAnswer.trim().toLowerCase();
    } else if (skill == 'speaking') {
      correct = _spokenScore >= 0.65;
    } else if (skill == 'writing') {
      final assembled = _assembledTiles.join(' ');
      correct = assembled.trim().toLowerCase() ==
          currentEx.correctAnswer.trim().toLowerCase();
    }

    setState(() {
      _isCorrect = correct;
      if (correct) {
        _starsEarnedSession += 5;
        try {
          HapticFeedback.mediumImpact();
        } catch (_) {}
      } else {
        try {
          HapticFeedback.heavyImpact();
        } catch (_) {}
      }
    });
  }

  Future<void> _proceedNext() async {
    if (_currentIndex + 1 < _exercises.length) {
      setState(() {
        _currentIndex++;
        _setupCurrentExercise();
      });
    } else {
      await _finishSkillSession();
    }
  }

  Future<void> _finishSkillSession() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    if (user == null) {
      Navigator.of(context).pop(true);
      return;
    }

    final progressRepo = ref.read(progressRepositoryProvider);
    final result = await progressRepo.completeSkillAndCheckLevelUnlock(
      userId: user.id,
      levelId: widget.level.id,
      track: widget.level.track,
      levelNumber: widget.level.levelNumber,
      skill: widget.skill,
      score: 100,
      starsEarned: 15,
    );

    ref.read(sessionProvider.notifier).updateUser(result.updatedUser);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _YouthCelebrationDialog(
        result: result,
        level: widget.level,
        skill: widget.skill,
        onDone: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop(true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E131E),
        body: Center(
          child: CircularProgressIndicator(color: YouthNeonColors.primary),
        ),
      );
    }

    if (_exercises.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0E131E),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.code_rounded, size: 50, color: YouthNeonColors.primary),
                const SizedBox(height: 16),
                Text(
                  'No exercises loaded for this protocol module.',
                  style: GoogleFonts.plusJakartaSans(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Return to Grid'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentEx = _exercises[_currentIndex];
    final totalCount = _exercises.length;
    final syncPercent = (((_currentIndex + 1) / totalCount) * 100).toInt();

    return Scaffold(
      backgroundColor: YouthNeonColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF141C2E),
              Color(0xFF0E131E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Cyber HUD Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFF252A36).withOpacity(0.8),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HUD SESSION',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: YouthNeonColors.primary,
                              ),
                            ),
                            Text(
                              'Interactive Practice',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B1F2B),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: YouthNeonColors.primary.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: YouthNeonColors.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'SYNC',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: YouthNeonColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF252A36),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: YouthNeonColors.secondary),
                              const SizedBox(width: 4),
                              Text(
                                '+$_starsEarnedSession',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: YouthNeonColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. HUD Metric Ribbon: Progress & Streak
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'PHONETIC PROTOCOL',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10,
                                  letterSpacing: 1.0,
                                  color: YouthNeonColors.primary,
                                ),
                              ),
                              Text(
                                '$syncPercent% SYNC',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (_currentIndex + 1) / totalCount,
                              minHeight: 5,
                              backgroundColor: const Color(0xFF303541),
                              valueColor: const AlwaysStoppedAnimation<Color>(YouthNeonColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF252A36),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: YouthNeonColors.secondary.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded, size: 15, color: YouthNeonColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            '5 DAYS',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: YouthNeonColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 3. Scrollable Interactive Practice Stage with Fluid Micro-Transition
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    transitionBuilder: (child, anim) {
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey('youth_stage_$_currentIndex'),
                      child: Column(
                        children: [
                          // Audio Cadence Master Card
                          _buildMasterCadenceCard(currentEx),
                          const SizedBox(height: 14),

                          // Interactive Stage Based on Skill
                          _buildInteractiveOptions(currentEx),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Kinetic Submit Trigger Button & Telemetry
              _buildSubmitPanel(currentEx),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMasterCadenceCard(ExerciseModel currentEx) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1F2B).withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF303541),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: YouthNeonColors.primary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'PHONETIC SYNTHESIS • B2',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: YouthNeonColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'NODE // 0${widget.level.levelNumber}',
                style: GoogleFonts.jetBrainsMono(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Linguistic Query Prompt
          Text(
            currentEx.promptText,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Isolate cadence pattern and determine the most contextually synchronized structure.',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.white60,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          // Interactive Neon Spectrum Equalizer Visualizer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF090E19),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                // Animated Frequency Bars
                AnimatedBuilder(
                  animation: _spectrumController,
                  builder: (context, _) {
                    return SizedBox(
                      height: 42,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(18, (idx) {
                          final phase = (idx * 0.18);
                          final h = 8.0 +
                              28.0 *
                                  sin((_spectrumController.value + phase) * pi)
                                      .abs();
                          final isCyan = idx % 2 == 0;
                          final color = isCyan
                              ? YouthNeonColors.primary
                              : YouthNeonColors.secondary;

                          return Container(
                            width: 3.5,
                            height: _isPlayingAudio ? h : (8.0 + (idx % 3) * 4.0),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: [
                                if (_isPlayingAudio)
                                  BoxShadow(
                                    color: color.withOpacity(0.5),
                                    blurRadius: 4,
                                  ),
                              ],
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Controls Ribbon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (currentEx.audioText != null) {
                              _playAudio(currentEx.audioText!);
                            } else {
                              _playAudio(currentEx.correctAnswer);
                            }
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: YouthNeonColors.primary,
                            ),
                            child: Icon(
                              _isPlayingAudio ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 20,
                              color: const Color(0xFF001F24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '0:12 / 0:34',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _speechRate = (_speechRate == 0.50) ? 0.32 : 0.50;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF252A36),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _speechRate == 0.50 ? '1.0x' : '0.5x',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: YouthNeonColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Cadence Recalibration Mic Module
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF171B27),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cadence Recalibration',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Match phonetic pulse directly with AI',
                      style: GoogleFonts.inter(fontSize: 10.5, color: Colors.white54),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _startVoiceRecognition(currentEx.correctAnswer),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF252A36),
                      border: Border.all(
                        color: _isListening
                            ? const Color(0xFFFF8A00)
                            : YouthNeonColors.primary.withOpacity(0.6),
                      ),
                    ),
                    child: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      size: 20,
                      color: _isListening ? const Color(0xFFFF8A00) : YouthNeonColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_spokenText.isNotEmpty && _spokenText != 'Recording phonetic pulse...') ...[
            const SizedBox(height: 8),
            Text(
              'Synthesized: "$_spokenText" • Score: ${(_spokenScore * 100).toInt()}%',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: _spokenScore >= 0.65 ? YouthNeonColors.primary : YouthNeonColors.secondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractiveOptions(ExerciseModel currentEx) {
    final skill = widget.skill.toLowerCase();

    if (skill == 'writing') {
      return _buildWritingModules(currentEx);
    } else {
      return _buildVerticalTacticalCards(currentEx);
    }
  }

  Widget _buildVerticalTacticalCards(ExerciseModel currentEx) {
    List<String> options = [];
    try {
      if (currentEx.optionsJson != null) {
        options = List<String>.from(jsonDecode(currentEx.optionsJson!));
      }
    } catch (_) {}
    if (options.isEmpty) {
      options = [
        currentEx.correctAnswer,
        'Synthesizing disparate data streams efficiently',
        'Reconciling conflicting stakeholder directives',
        'Facilitating synchronized multi-modal communication',
      ];
    }

    final letters = ['A', 'B', 'C', 'D'];

    return Column(
      children: List.generate(min(options.length, 4), (idx) {
        final opt = options[idx];
        final isSelected = _selectedOption == opt;

        return TactilePress(
          onTap: () {
            if (_isCorrect != null) return;
            setState(() => _selectedOption = opt);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF252A36)
                  : const Color(0xFF1B1F2B).withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? YouthNeonColors.primary : Colors.white10,
                width: isSelected ? 1.5 : 1.0,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: YouthNeonColors.primary.withOpacity(0.2),
                    blurRadius: 14,
                  ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: isSelected
                        ? YouthNeonColors.primary
                        : const Color(0xFF303541),
                  ),
                  child: Center(
                    child: Text(
                      letters[idx],
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? const Color(0xFF001F24) : Colors.white70,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opt,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '[${opt.split(' ').first.toUpperCase()}-cadence]',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: isSelected ? YouthNeonColors.primary : Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                  size: 18,
                  color: isSelected ? YouthNeonColors.primary : Colors.white24,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWritingModules(ExerciseModel currentEx) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1F2B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Synthesize Sentence Syntax:',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              letterSpacing: 0.8,
              color: YouthNeonColors.primary,
            ),
          ),
          const SizedBox(height: 12),

          // Assembled Slot Box
          Container(
            constraints: const BoxConstraints(minHeight: 52),
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF090E19),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: YouthNeonColors.primary.withOpacity(0.5)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _assembledTiles.map((tile) {
                return GestureDetector(
                  onTap: () {
                    if (_isCorrect != null) return;
                    setState(() {
                      _assembledTiles.remove(tile);
                      _availableTiles.add(tile);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: YouthNeonColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tile,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF001F24),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Available Tokens
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableTiles.map((tile) {
              return GestureDetector(
                onTap: () {
                  if (_isCorrect != null) return;
                  setState(() {
                    _availableTiles.remove(tile);
                    _assembledTiles.add(tile);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252A36),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    tile,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitPanel(ExerciseModel ex) {
    final hasVerdict = _isCorrect != null;
    final isSuccess = _isCorrect == true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Color(0xFF0E131E),
        border: Border(
          top: BorderSide(color: Colors.white12, width: 1.0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Precision Metrics Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF171B27),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology_rounded, size: 15, color: YouthNeonColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      'AI Cadence Model v4.2',
                      style: GoogleFonts.jetBrainsMono(fontSize: 10.5, color: Colors.white60),
                    ),
                  ],
                ),
                Text(
                  '98.4% PRECISION',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: YouthNeonColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Verdict feedback if tested
          if (hasVerdict)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    isSuccess ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                    color: isSuccess ? YouthNeonColors.primary : YouthNeonColors.secondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isSuccess
                          ? 'Protocol Verified: Cadence aligned (+5 Stars)'
                          : 'Alignment divergence: Expected "${ex.correctAnswer}"',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSuccess ? YouthNeonColors.primary : YouthNeonColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Submit CTA Button
          GestureDetector(
            onTap: () {
              if (hasVerdict) {
                if (isSuccess) {
                  _proceedNext();
                } else {
                  setState(() => _setupCurrentExercise());
                }
              } else {
                _checkAnswer();
              }
            },
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00E5FF),
                    Color(0xFF00DAF3),
                    Color(0xFFFF8A00),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.35),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    hasVerdict
                        ? (isSuccess ? 'PROCEED TO NEXT NODE' : 'RECALIBRATE PROTOCOL')
                        : 'SUBMIT ANSWER',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: const Color(0xFF001F24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Color(0xFF001F24),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Cyber Celebration Dialog for Youth Track
class _YouthCelebrationDialog extends StatelessWidget {
  final LevelUnlockResult result;
  final LevelModel level;
  final String skill;
  final VoidCallback onDone;

  const _YouthCelebrationDialog({
    required this.result,
    required this.level,
    required this.skill,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF141C2E),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: YouthNeonColors.primary, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: YouthNeonColors.primary.withOpacity(0.35),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: YouthNeonColors.primary.withOpacity(0.15),
                border: Border.all(color: YouthNeonColors.primary, width: 1.5),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                size: 36,
                color: YouthNeonColors.primary,
              ),
            ),
            const SizedBox(height: 16),

            Text(
              result.isLevelUnlocked ? 'PROTOCOL COMPLETE' : 'MODULE MASTERED',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: YouthNeonColors.primary,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              result.isLevelUnlocked
                  ? 'All 4 modules verified for Level ${level.levelNumber} ("${level.title}"). Level ${result.newLevelNumber} is now unlocked on the City Grid.'
                  : 'Module "${skill.toUpperCase()}" synthesized successfully. Maintain streak cadence for next clearance.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 12.5, color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTag('STARS', '+${result.starsEarned}', YouthNeonColors.primary),
                if (result.isLevelUnlocked) ...[
                  const SizedBox(width: 10),
                  _buildTag('TROPHY', '+1 UNLOCKED', YouthNeonColors.secondary),
                ],
              ],
            ),
            const SizedBox(height: 22),

            GestureDetector(
              onTap: onDone,
              child: Container(
                width: double.infinity,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: YouthNeonColors.primary,
                ),
                child: Center(
                  child: Text(
                    result.isLevelUnlocked ? 'RETURN TO MAP GRID' : 'CONTINUE',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF001F24),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String title, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0E131E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        '$title: $val',
        style: GoogleFonts.jetBrainsMono(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
