import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/services/offline_speech_service.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import '../../../widgets/rewards/celebration_dialogs.dart';

/// Sound Bubble Pop Game (Curriculum-Adaptive across Levels 1–5)
/// Floating iridescent 3D soap bubbles tailored to the current Level's phonics objective!
class KidsBubblePopScreen extends StatefulWidget {
  final LevelModel? level;
  final KidsUnitSpec? unit;
  final int? initialIndex;
  final List<Map<String, String>>? customChallenges;
  final String? unitTitle;

  const KidsBubblePopScreen({
    super.key,
    this.level,
    this.unit,
    this.initialIndex,
    this.customChallenges,
    this.unitTitle,
  });

  @override
  State<KidsBubblePopScreen> createState() => _KidsBubblePopScreenState();
}

class _KidsBubblePopScreenState extends State<KidsBubblePopScreen>
    with TickerProviderStateMixin {
  int _score = 0;
  int _targetIndex = 0;
  int _streak = 0;
  bool _showStreakBanner = false;
  String? _poppingLetter;
  int _popAwardPoints = 10;
  String? _wrongLetter;
  bool _isLocked = false;
  late final AnimationController _floatAnim;
  late final AnimationController _popController;
  late final AnimationController _wobbleController;
  late List<Map<String, String>> _challenges;
  List<String> _currentShuffledLetters = [];

  static const Map<int, List<Map<String, String>>> _levelChallenges = {
    // Level 1: Alphabet Letters A-Z
    1: [
      {'target': 'A', 'word': 'Apple', 'hint': 'Letter A (as in Apple)', 'options': 'A,E,O,I'},
      {'target': 'B', 'word': 'Bear', 'hint': 'Letter B (as in Bear)', 'options': 'B,D,P,R'},
      {'target': 'C', 'word': 'Cat', 'hint': 'Letter C (as in Cat)', 'options': 'C,G,O,S'},
      {'target': 'M', 'word': 'Monkey', 'hint': 'Letter M (as in Monkey)', 'options': 'M,N,W,H'},
      {'target': 'S', 'word': 'Sun', 'hint': 'Letter S (as in Sun)', 'options': 'S,C,Z,X'},
      {'target': 'T', 'word': 'Tiger', 'hint': 'Letter T (as in Tiger)', 'options': 'T,F,L,P'},
    ],
    // Level 2: Short Vowels & CVC Word Families
    2: [
      {'target': 'AT', 'word': 'Cat', 'hint': '-AT ending (as in Cat)', 'options': 'AT,AN,IG,OP'},
      {'target': 'AN', 'word': 'Fan', 'hint': '-AN ending (as in Fan)', 'options': 'AN,AT,UG,ED'},
      {'target': 'ET', 'word': 'Jet', 'hint': '-ET ending (as in Jet)', 'options': 'ET,EN,IG,OT'},
      {'target': 'IG', 'word': 'Pig', 'hint': '-IG ending (as in Pig)', 'options': 'IG,IN,OP,UG'},
      {'target': 'OP', 'word': 'Top', 'hint': '-OP ending (as in Top)', 'options': 'OP,OT,AT,UG'},
      {'target': 'UG', 'word': 'Bug', 'hint': '-UG ending (as in Bug)', 'options': 'UG,UT,AN,IG'},
    ],
    // Level 3: Long Vowels & Vowel Teams
    3: [
      {'target': 'AI', 'word': 'Rain', 'hint': 'AI sound (as in Rain)', 'options': 'AI,EE,OA,UE'},
      {'target': 'EE', 'word': 'Bee', 'hint': 'EE sound (as in Bee)', 'options': 'EE,AI,OA,OW'},
      {'target': 'OA', 'word': 'Boat', 'hint': 'OA sound (as in Boat)', 'options': 'OA,EE,AI,IE'},
      {'target': 'EA', 'word': 'Leaf', 'hint': 'EA sound (as in Leaf)', 'options': 'EA,OA,UI,AI'},
      {'target': 'OO', 'word': 'Moon', 'hint': 'OO sound (as in Moon)', 'options': 'OO,EA,AI,OW'},
      {'target': 'UE', 'word': 'Blue', 'hint': 'UE sound (as in Blue)', 'options': 'UE,EE,OA,AI'},
    ],
    // Level 4: Consonant Blends & Digraphs
    4: [
      {'target': 'SH', 'word': 'Ship', 'hint': 'SH sound (as in Ship)', 'options': 'SH,CH,TH,WH'},
      {'target': 'CH', 'word': 'Chick', 'hint': 'CH sound (as in Chick)', 'options': 'CH,SH,TH,PH'},
      {'target': 'TH', 'word': 'Three', 'hint': 'TH sound (as in Three)', 'options': 'TH,SH,CH,WH'},
      {'target': 'CL', 'word': 'Clock', 'hint': 'CL blend (as in Clock)', 'options': 'CL,BL,FL,SL'},
      {'target': 'FR', 'word': 'Frog', 'hint': 'FR blend (as in Frog)', 'options': 'FR,DR,BR,GR'},
      {'target': 'ST', 'word': 'Star', 'hint': 'ST blend (as in Star)', 'options': 'ST,SP,SN,SW'},
    ],
    // Level 5: Advanced R-Controlled & Diphthongs
    5: [
      {'target': 'AR', 'word': 'Car', 'hint': 'AR sound (as in Car)', 'options': 'AR,OR,ER,IR'},
      {'target': 'OR', 'word': 'Horse', 'hint': 'OR sound (as in Horse)', 'options': 'OR,AR,UR,OI'},
      {'target': 'IR', 'word': 'Bird', 'hint': 'IR sound (as in Bird)', 'options': 'IR,AR,OR,OU'},
      {'target': 'OI', 'word': 'Coin', 'hint': 'OI sound (as in Coin)', 'options': 'OI,OU,AR,OR'},
      {'target': 'OU', 'word': 'Cloud', 'hint': 'OU sound (as in Cloud)', 'options': 'OU,OI,OY,AU'},
      {'target': 'OW', 'word': 'Owl', 'hint': 'OW sound (as in Owl)', 'options': 'OW,OI,AW,ER'},
    ],
  };

  @override
  void initState() {
    super.initState();
    final lvl = widget.level?.levelNumber ?? 1;
    final unitChallenges =
        widget.customChallenges ?? widget.unit?.bubbleChallenges;
    _challenges = (unitChallenges != null && unitChallenges.isNotEmpty)
        ? unitChallenges
        : (_levelChallenges[lvl] ?? _levelChallenges[1]!);

    final isUnitScoped =
        (unitChallenges != null && unitChallenges.isNotEmpty) ||
            widget.unit != null;
    final savedIdx = isUnitScoped
        ? (widget.initialIndex ?? 0)
        : (widget.initialIndex ??
            KidsStateManager.instance.getActivityIndex(lvl, 'bubbles'));
    _targetIndex = savedIdx.clamp(0, _challenges.length - 1);

    _floatAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );

    _prepareCurrentRound();
  }

  void _prepareCurrentRound() {
    final current = _challenges[_targetIndex];
    final letters = current['options']!.split(',');
    letters.shuffle();
    setState(() {
      _currentShuffledLetters = letters;
      _poppingLetter = null;
      _wrongLetter = null;
      _isLocked = false;
    });

    final lvl = widget.level?.levelNumber ?? 1;
    KidsStateManager.instance.setLastLocation(
      levelNumber: lvl,
      activityType: 'bubbles',
      itemIndex: _targetIndex,
      label: 'Lv.$lvl Bubbles ${_targetIndex + 1}/${_challenges.length}',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakTarget();
    });
  }

  @override
  void dispose() {
    _floatAnim.dispose();
    _popController.dispose();
    _wobbleController.dispose();
    OfflineSpeechService.instance.stopTts();
    super.dispose();
  }

  Future<void> _speakTarget() async {
    final current = _challenges[_targetIndex];
    await OfflineSpeechService.instance.stopTts();
    OfflineSpeechService.instance.speak(
      'Pop ${current['target']} as in ${current['word']}!',
    );
  }

  Future<void> _onBubbleTapped(String letter) async {
    if (_isLocked) return;
    final target = _challenges[_targetIndex]['target'];
    final lvl = widget.level?.levelNumber ?? 1;

    await OfflineSpeechService.instance.stopTts();

    if (letter == target) {
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}

      final newStreak = _streak + 1;
      final hitFiveStreak = newStreak > 0 && newStreak % 5 == 0;
      final hitCombo = hitFiveStreak || (newStreak > 0 && newStreak % 3 == 0);
      final earned = hitFiveStreak ? 20 : 10;
      final bonusCoins = hitFiveStreak ? 15 : (hitCombo ? 5 : 2);
      KidsStateManager.instance.incrementSolvedQuestions(lvl);
      KidsStateManager.instance.addExplorerCoins(bonusCoins);
      KidsStateManager.instance.addStarsToChestPool(earned);
      if (hitFiveStreak) {
        OfflineSoundEffects.instance.play(KidsSfx.streak);
      } else if (hitCombo) {
        OfflineSoundEffects.instance.play(KidsSfx.chime);
      }

      setState(() {
        _isLocked = true;
        _streak = newStreak;
        _score += earned;
        _popAwardPoints = earned;
        _poppingLetter = letter;
        _wrongLetter = null;
        _showStreakBanner = hitCombo;
      });
      _popController.forward(from: 0.0);

      await Future.delayed(Duration(milliseconds: hitFiveStreak ? 550 : 380));

      if (!mounted) return;
      setState(() => _showStreakBanner = false);

      if (_targetIndex < _challenges.length - 1) {
        setState(() {
          _targetIndex++;
        });
        _prepareCurrentRound();
      } else {
        await KidsStateManager.instance.setActivityIndex(lvl, 'bubbles', 0);
        if (mounted) _showWinModal();
      }
    } else {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      setState(() {
        _streak = 0;
        _wrongLetter = letter;
        _showStreakBanner = false;
      });
      _wobbleController.forward(from: 0.0).then((_) {
        if (mounted) setState(() => _wrongLetter = null);
      });
      OfflineSoundEffects.instance.play(KidsSfx.oops);
    }
  }

  void _showWinModal() {
    KidsStateManager.instance.addExplorerCoins(20);
    KidsStateManager.instance.addStarsToChestPool(_score);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EpicSkillVictoryDialog(
        title: 'BUBBLE CHAMPION! 🫧',
        subtitle:
            'You popped all bubbles in Level ${widget.level?.levelNumber ?? 1}!',
        starsEarned: _score,
        coinsEarned: 20,
        buttonText: 'AWESOME! 🎉',
        onDone: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop(true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _challenges[_targetIndex];
    final letters = _currentShuffledLetters.isNotEmpty
        ? _currentShuffledLetters
        : current['options']!.split(',');

    return KidsSkyScaffold(
      body: Stack(
        children: [
          Column(
            children: [
              // Top HUD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        child: const Icon(Icons.close_rounded, color: KidsClayTheme.textCocoaDark),
                      ),
                    ),
                    ClayPillowCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      glowMode: ClayPillowGlow.gold,
                      showInnerNest: false,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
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

              // Target Announcement Pillow Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClayPillowCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  glowMode: ClayPillowGlow.sky,
                  showInnerNest: false,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🎯 Pop: ', style: TextStyle(fontSize: 16)),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            current['hint']!,
                            style: GoogleFonts.fredoka(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0369A1),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3D Iridescent Crystal Bubbles Area
              Expanded(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _floatAnim,
                    _popController,
                    _wobbleController,
                  ]),
                  builder: (context, _) {
                    final animVal = _floatAnim.value;
                    const bubbleThemes = [
                      [Color(0xFFFF7AA2), Color(0xFFEC4899)],
                      [Color(0xFF38BDF8), Color(0xFF0284C7)],
                      [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                      [Color(0xFFA78BFA), Color(0xFF7C3AED)],
                    ];

                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 54),
                        child: Wrap(
                          spacing: 28,
                          runSpacing: 26,
                          alignment: WrapAlignment.center,
                          children: letters.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final letter = entry.value;
                            final theme = bubbleThemes[idx % bubbleThemes.length];
                            final offsetY = math.sin(animVal * 2 * math.pi + idx * 1.6) * 14.0;
                            final offsetX = math.cos(animVal * 2 * math.pi + idx * 1.2) * 8.0;
                            final baseScale = 1.0 + math.sin(animVal * 2 * math.pi + idx) * 0.035;

                            final isPoppingThis = _poppingLetter == letter;
                            final isWrongThis = _wrongLetter == letter;
                            final wobbleDx = isWrongThis
                                ? math.sin(_wobbleController.value * 5 * math.pi) * 8.0
                                : 0.0;

                            // Juicy burst pop curve: brief swell to 1.28x then snap vanish while sparks erupt!
                            final pt = isPoppingThis ? _popController.value : 0.0;
                            final bubbleScale = isPoppingThis
                                ? (pt < 0.25
                                    ? 1.0 + (pt / 0.25) * 0.28
                                    : (1.28 * (1.0 - ((pt - 0.25) / 0.75))).clamp(0.0, 1.3))
                                : baseScale;
                            final bubbleOpacity = isPoppingThis
                                ? (1.0 - (pt * 1.35)).clamp(0.0, 1.0)
                                : 1.0;

                            return Transform.translate(
                              offset: Offset(offsetX + wobbleDx, offsetY),
                              child: SizedBox(
                                width: 120,
                                height: 120,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Splash Ring + Crystal Sparks + "+10 ⭐" when popped!
                                    if (isPoppingThis && pt > 0.0)
                                      CustomPaint(
                                        size: const Size(146, 146),
                                        painter: _BubbleBurstPainter(
                                          progress: pt,
                                          primaryColor: theme[0],
                                          accentColor: theme[1],
                                        ),
                                      ),
                                    if (isPoppingThis && pt > 0.12)
                                      Transform.translate(
                                        offset: Offset(0, -18 - pt * 42),
                                        child: Opacity(
                                          opacity: (1.0 - pt).clamp(0.0, 1.0),
                                          child: ClayPuffyLetter(
                                            text: '+$_popAwardPoints ⭐',
                                            fontSize: 22,
                                            colors: const [
                                              Color(0xFFFDE047),
                                              Color(0xFFF59E0B),
                                            ],
                                          ),
                                        ),
                                      ),

                                    // 3D Crystal Soap Bubble
                                    if (bubbleOpacity > 0.01)
                                      Opacity(
                                        opacity: bubbleOpacity,
                                        child: Transform.scale(
                                          scale: bubbleScale,
                                          child: GestureDetector(
                                            onTap: () => _onBubbleTapped(letter),
                                            child: SizedBox(
                                              width: 112,
                                              height: 112,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  CustomPaint(
                                                    size: const Size(112, 112),
                                                    painter: _Realistic3DBubblePainter(
                                                      baseColor: theme[0],
                                                      edgeColor: theme[1],
                                                      phase: animVal + idx * 0.25,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(14),
                                                    child: FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      child: ClayPuffyLetter(
                                                        text: letter,
                                                        fontSize: letter.length > 1 ? 30 : 40,
                                                        colors: const [
                                                          Colors.white,
                                                          Color(0xFFFFF8E1),
                                                        ],
                                                        outlineColor: theme[1],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // Customized Interactive Explorer Buddy celebrating pops!
          Positioned(
            left: 10,
            bottom: 8,
            child: IgnorePointer(
              child: ActiveExplorerAvatar(
                width: 82,
                height: 118,
                isHappy: _poppingLetter != null || _streak > 0,
                isThinking: _wrongLetter != null,
                showNameBadge: false,
              ),
            ),
          ),

          if (_showStreakBanner)
            Positioned(
              top: 110,
              left: 18,
              right: 18,
              child: IgnorePointer(
                child: Center(
                  child: StreakComboCelebrationBanner(
                    streakCount: _streak,
                    bonusCoins: _streak % 5 == 0 ? 15 : 5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders a true translucent 3D iridescent soap/crystal bubble with specular crescent,
/// colorful Fresnel rainbow rim highlight, depth shadow, and bottom light caustic.
class _Realistic3DBubblePainter extends CustomPainter {
  final Color baseColor;
  final Color edgeColor;
  final double phase;

  const _Realistic3DBubblePainter({
    required this.baseColor,
    required this.edgeColor,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.46;
    final rect = Rect.fromCircle(center: center, radius: r);

    // 1. Soft colored drop shadow beneath sphere
    canvas.drawCircle(
      center.translate(0, 6),
      r * 0.96,
      Paint()
        ..color = edgeColor.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // 2. Translucent soap-film volumetric body gradient
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.34),
        radius: 0.95,
        colors: [
          Colors.white.withValues(alpha: 0.88),
          baseColor.withValues(alpha: 0.30),
          baseColor.withValues(alpha: 0.56),
          edgeColor.withValues(alpha: 0.88),
        ],
        stops: const [0.05, 0.42, 0.78, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, r, bodyPaint);

    // 3. Subtle iridescent rainbow sweep rim
    final rainbowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..shader = SweepGradient(
        startAngle: phase * math.pi,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          const Color(0xFF67E8F9).withValues(alpha: 0.75),
          const Color(0xFFF472B6).withValues(alpha: 0.75),
          const Color(0xFFFDE047).withValues(alpha: 0.75),
          Colors.white.withValues(alpha: 0.95),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, r - 1.5, rainbowPaint);

    // 4. Sharp curved glossy top-left specular crescent
    final arcRect = Rect.fromCircle(center: center, radius: r * 0.78);
    canvas.drawArc(
      arcRect,
      -math.pi * 0.82,
      math.pi * 0.34,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.14
        ..color = Colors.white.withValues(alpha: 0.82),
    );

    // 5. Crisp twin specular droplet & lower bounce caustic
    canvas.drawCircle(
      center.translate(-r * 0.34, -r * 0.52),
      r * 0.08,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 0.84),
      math.pi * 0.22,
      math.pi * 0.26,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.08
        ..color = Colors.white.withValues(alpha: 0.52),
    );
  }

  @override
  bool shouldRepaint(covariant _Realistic3DBubblePainter old) =>
      old.phase != phase || old.baseColor != baseColor;
}

/// Paints an expanding celebratory shockwave ring & crystal water/star burst on tap!
class _BubbleBurstPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;

  const _BubbleBurstPainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.48;
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    // Expanding shockwave ring
    canvas.drawCircle(
      center,
      maxR * (0.35 + progress * 0.65),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * fade + 1.0
        ..color = Colors.white.withValues(alpha: fade * 0.9),
    );

    // 10 radiating sparkles & splash droplets
    const count = 10;
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + 0.2;
      final dist = maxR * (0.28 + progress * 0.72);
      final pt = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      final dropR = (6.5 - progress * 4.5).clamp(1.2, 7.0);
      final color = i.isEven
          ? primaryColor.withValues(alpha: fade)
          : const Color(0xFFFDE047).withValues(alpha: fade);
      canvas.drawCircle(pt, dropR, Paint()..color = color);
      canvas.drawCircle(
        pt.translate(-1, -1),
        dropR * 0.4,
        Paint()..color = Colors.white.withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BubbleBurstPainter old) =>
      old.progress != progress;
}
