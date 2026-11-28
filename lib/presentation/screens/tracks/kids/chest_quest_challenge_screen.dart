import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/kids_clay/rive_mascot_widget.dart';

/// Interactive Milestone Chest Challenge hosted by **Sobo** (`assets/rive/sobo_guardian.riv`
/// with its full Rive State Machine + pointer interactions + reaction triggers).
/// Kids answer 2 unit questions + complete 1 mini gem-tap round before the chest opens!
class ChestQuestChallengeScreen extends StatefulWidget {
  final int levelNumber;
  final KidsUnitSpec unit;

  const ChestQuestChallengeScreen({
    super.key,
    required this.levelNumber,
    required this.unit,
  });

  @override
  State<ChestQuestChallengeScreen> createState() =>
      _ChestQuestChallengeScreenState();
}

class _ChestQuestChallengeScreenState extends State<ChestQuestChallengeScreen> {
  final RiveMascotController _soboCtrl = RiveMascotController();
  late final List<_ChestMiniRound> _rounds;
  int _roundIndex = 0;
  int _wrongAttempts = 0;
  bool _soboHappy = false;
  bool _roundSolved = false;
  String? _selectedOpt;
  String? _errorTip;

  // Mini gem-pop round state
  final Set<int> _poppedGemIndexes = <int>{};
  int _gemTargetStep = 0;

  @override
  void initState() {
    super.initState();
    _rounds = _buildRoundsForUnit(widget.unit);
  }

  List<_ChestMiniRound> _buildRoundsForUnit(KidsUnitSpec unit) {
    final rounds = <_ChestMiniRound>[];
    final wordFox = unit.wordFoxPuzzles;
    final bubbles = unit.bubbleChallenges;

    if (wordFox.isNotEmpty) {
      final p = wordFox.first;
      final word = (p['targetWord'] as String? ?? 'CAT').toUpperCase();
      final missing = (p['missing'] as String? ?? word[0]).toUpperCase();
      final slots = (p['slots'] as List<dynamic>? ?? ['?', ...word.split('')])
          .map((e) => '$e')
          .join(' ');
      final opts = (p['options'] as List<dynamic>? ?? [missing, 'Z', 'Q', 'X'])
          .map((e) => '$e'.toUpperCase())
          .take(4)
          .toList();
      if (!opts.contains(missing)) opts[0] = missing;
      rounds.add(
        _ChestMiniRound.question(
          prompt: 'Help Sobo complete "$word": which missing piece fills $slots?',
          options: opts,
          correct: missing,
          explanation:
              'In "$word", look closely at $slots — the missing sound/letter is "$missing".',
        ),
      );
    }

    if (bubbles.isNotEmpty) {
      final b = bubbles.first;
      final target = (b['target'] ?? 'A').toUpperCase();
      final word = b['word'] ?? target;
      final rawOpts = (b['options'] ?? '$target,B,C,D')
          .split(',')
          .map((e) => e.trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .take(4)
          .toList();
      if (!rawOpts.contains(target)) rawOpts.insert(0, target);
      rounds.add(
        _ChestMiniRound.question(
          prompt:
              '${b['hint'] ?? 'Find the key sound'}: Which tile starts/matches "$word"?',
          options: rawOpts.take(4).toList(),
          correct: target,
          explanation:
              '"$word" uses "$target"! Tap "$target" to unlock Sobo\'s key.',
        ),
      );
    }

    // Fallback Q if catalog entries were empty
    if (rounds.isEmpty) {
      rounds.add(
        const _ChestMiniRound.question(
          prompt: 'Which letter starts the word APPLE?',
          options: ['A', 'B', 'M', 'S'],
          correct: 'A',
          explanation: 'APPLE begins with the bright vowel sound A.',
        ),
      );
    }

    // Final Mini-Game Burst: Ordered Gem Tap 1 -> 2 -> 3
    final letters = widget.unit.speakingWords
        .map((w) => (w['word'] ?? '').trim())
        .where((w) => w.isNotEmpty)
        .take(3)
        .toList();
    final gemLabels = letters.length == 3 ? letters : ['KEY', 'GEM', 'STAR'];
    rounds.add(_ChestMiniRound.gemBurst(gemLabels));
    return rounds;
  }

  void _pickAnswer(String opt) {
    if (_roundSolved) return;
    final round = _rounds[_roundIndex];
    final isRight =
        opt.trim().toLowerCase() == round.correct.trim().toLowerCase();
    setState(() => _selectedOpt = opt);

    if (isRight) {
      OfflineSoundEffects.instance.play(KidsSfx.chime);
      _soboCtrl.fireReaction();
      setState(() {
        _soboHappy = true;
        _roundSolved = true;
        _wrongAttempts = 0;
        _errorTip = null;
      });
      Future.delayed(const Duration(milliseconds: 650), _advanceRound);
    } else {
      OfflineSoundEffects.instance.play(KidsSfx.oops);
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}
      setState(() {
        _soboHappy = false;
        _wrongAttempts++;
        _errorTip = _wrongAttempts >= 2
            ? KidsStateManager.instance.personalizedMessage(
                round.explanation,
                greetingPrefix: 'Tip for you',
              )
            : KidsStateManager.instance.personalizedMessage(
                'Not quite "$opt"! Try once more — look closely at the clue.',
              );
      });
    }
  }

  void _tapGem(int idx) {
    if (_roundSolved || _poppedGemIndexes.contains(idx)) return;
    if (idx == _gemTargetStep) {
      OfflineSoundEffects.instance.play(KidsSfx.star);
      _soboCtrl.fireReaction();
      setState(() {
        _poppedGemIndexes.add(idx);
        _gemTargetStep++;
        _soboHappy = true;
        _errorTip = null;
      });
      if (_gemTargetStep >= 3) {
        setState(() => _roundSolved = true);
        Future.delayed(const Duration(milliseconds: 520), _advanceRound);
      }
    } else {
      OfflineSoundEffects.instance.play(KidsSfx.oops);
      setState(() {
        _errorTip = KidsStateManager.instance.personalizedMessage(
          'Tap the glowing keys in order: Step #${_gemTargetStep + 1} next!',
        );
      });
    }
  }

  void _advanceRound() {
    if (!mounted) return;
    if (_roundIndex < _rounds.length - 1) {
      setState(() {
        _roundIndex++;
        _roundSolved = false;
        _selectedOpt = null;
        _soboHappy = false;
        _wrongAttempts = 0;
        _errorTip = null;
      });
    } else {
      OfflineSoundEffects.instance.play(KidsSfx.streak);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = _rounds[_roundIndex];
    final guardianGreeting = KidsStateManager.instance.personalizedMessage(
      'Solve Challenge ${_roundIndex + 1}/${_rounds.length} to unlock Unit ${widget.unit.unitNumber} Chest!',
    );

    return Scaffold(
      backgroundColor: const Color(0xFF312E81),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4338CA),
              Color(0xFF6D28D9),
              Color(0xFF1E1B4B),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(false),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white54, width: 1.6),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: (_roundIndex + 1) / _rounds.length,
                          minHeight: 10,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFACC15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '${_roundIndex + 1}/${_rounds.length}',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: Column(
                    children: [
                      // Sobo Rive Guardian Stage (Dedicated Chest & Mini-Game Host!)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              OfflineSoundEffects.instance.play(KidsSfx.tap);
                              _soboCtrl.fireReaction();
                            },
                            child: Container(
                              width: 144,
                              height: 148,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFFDE047),
                                  width: 2.8,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 12,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: RiveMascotWidget.sobo(
                                  width: 132,
                                  height: 136,
                                  isHappy: _soboHappy,
                                  mood: _soboHappy ? SoboMood.yes : SoboMood.hello,
                                  controller: _soboCtrl,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ClayPillowCard(
                              borderRadius: 22,
                              glowMode: ClayPillowGlow.gold,
                              showInnerNest: false,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sobo Chest Guardian ✨',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF7C3AED),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    guardianGreeting,
                                    softWrap: true,
                                    style: GoogleFonts.fredoka(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1E293B),
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Active Challenge Card
                      if (!round.isGemBurst) ...[
                        ClayPillowCard(
                          width: double.infinity,
                          borderRadius: 26,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Text(
                                round.prompt,
                                textAlign: TextAlign.center,
                                softWrap: true,
                                style: GoogleFonts.fredoka(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF4E2A12),
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 16),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: round.options.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.45,
                                ),
                                itemBuilder: (context, idx) {
                                  final opt = round.options[idx];
                                  final selected = _selectedOpt == opt;
                                  final right = selected && _roundSolved;
                                  final wrong = selected && !_roundSolved;
                                  return ClayPillowCard(
                                    borderRadius: 20,
                                    glowMode: right
                                        ? ClayPillowGlow.green
                                        : (wrong
                                            ? ClayPillowGlow.coral
                                            : ClayPillowGlow.none),
                                    onTap: () => _pickAnswer(opt),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          opt,
                                          textAlign: TextAlign.center,
                                          softWrap: true,
                                          style: GoogleFonts.fredoka(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: right
                                                ? const Color(0xFF15803D)
                                                : const Color(0xFF4E2A12),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        ClayPillowCard(
                          width: double.infinity,
                          borderRadius: 26,
                          glowMode: ClayPillowGlow.rainbow,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Text(
                                'Final Key Mini-Game! 🔑\nTap the 3 Magic Chest Locks in order (1 → 2 → 3)!',
                                textAlign: TextAlign.center,
                                softWrap: true,
                                style: GoogleFonts.fredoka(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF4E2A12),
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: List.generate(3, (i) {
                                  final unlocked =
                                      _poppedGemIndexes.contains(i);
                                  final nextUp = i == _gemTargetStep;
                                  return GestureDetector(
                                    onTap: () => _tapGem(i),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      width: 88,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: unlocked
                                              ? const [
                                                  Color(0xFF4ADE80),
                                                  Color(0xFF16A34A),
                                                ]
                                              : (nextUp
                                                  ? const [
                                                      Color(0xFFFDE047),
                                                      Color(0xFFF59E0B),
                                                    ]
                                                  : const [
                                                      Color(0xFFE0E7FF),
                                                      Color(0xFFC7D2FE),
                                                    ]),
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2.5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x33000000),
                                            offset: Offset(0, 4),
                                            blurRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            unlocked ? '💎' : '🔑',
                                            style:
                                                const TextStyle(fontSize: 28),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '#${i + 1}\n${round.gemLabels[i]}',
                                            textAlign: TextAlign.center,
                                            softWrap: true,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: unlocked
                                                  ? Colors.white
                                                  : const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Buddy Portrait Mistake / Hint Box on wrong attempts
                      if (_errorTip != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFFFDA4AF),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const BuddyPortraitBadge(size: 50),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _errorTip!,
                                  softWrap: true,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF9F1239),
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      Clay3DButton(
                        text: 'Back to Path',
                        height: 46,
                        fontSize: 14,
                        surfaceColor: const Color(0xFF64748B),
                        lipColor: const Color(0xFF334155),
                        highlightColor: const Color(0xFF94A3B8),
                        onTap: () => Navigator.of(context).pop(false),
                      ),
                    ],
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

class _ChestMiniRound {
  final bool isGemBurst;
  final String prompt;
  final List<String> options;
  final String correct;
  final String explanation;
  final List<String> gemLabels;

  const _ChestMiniRound.question({
    required this.prompt,
    required this.options,
    required this.correct,
    required this.explanation,
  })  : isGemBurst = false,
        gemLabels = const [];

  const _ChestMiniRound.gemBurst(this.gemLabels)
      : isGemBurst = true,
        prompt = '',
        options = const [],
        correct = '',
        explanation = '';
}
