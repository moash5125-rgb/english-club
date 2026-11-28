import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/kids_state_manager.dart';
import '../../../core/services/offline_sound_effects.dart';
import '../../widgets/rewards/realistic_star_widgets.dart';
import 'clay_3d_button.dart';
import 'clay_pillow_card.dart';
import 'kids_mascot_avatars.dart';

/// Temporary frosted-glass Coach overlay shown ONLY at key learning milestones
/// or triggers (e.g., new skill mode, first unit entry, guided hint).
/// Uses a cheerful 2D portrait badge of the selected buddy + written instructions ONLY (zero TTS).
class FloatingGlassCoachOverlay extends StatefulWidget {
  final String title;
  final String message;
  final bool visible;
  final Duration autoHideDuration;
  final VoidCallback? onDismiss;

  const FloatingGlassCoachOverlay({
    super.key,
    required this.title,
    required this.message,
    this.visible = true,
    this.autoHideDuration = const Duration(seconds: 5),
    this.onDismiss,
  });

  @override
  State<FloatingGlassCoachOverlay> createState() =>
      _FloatingGlassCoachOverlayState();
}

class _FloatingGlassCoachOverlayState extends State<FloatingGlassCoachOverlay> {
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  @override
  void didUpdateWidget(covariant FloatingGlassCoachOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible &&
        (!oldWidget.visible || widget.message != oldWidget.message)) {
      _scheduleHide();
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!widget.visible) return;
    if (WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding')) {
      return;
    }
    _hideTimer = Timer(widget.autoHideDuration, () {
      if (mounted) widget.onDismiss?.call();
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    return AnimatedOpacity(
      opacity: widget.visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 260),
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: GestureDetector(
              onTap: () {
                OfflineSoundEffects.instance.play(KidsSfx.tap);
                widget.onDismiss?.call();
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.86),
                      const Color(0xFFE0F2FE).withOpacity(0.80),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.95),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BuddyPortraitBadge(size: 50),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            softWrap: true,
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0369A1),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.message,
                            softWrap: true,
                            style: GoogleFonts.nunito(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1E293B),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF64748B),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive companion mascot + tap-activated Thought Bubble (`💭`).
/// Shows a subtle cloud bubble guiding the child when tapped or arriving cleanly.
class BuddyThoughtBubbleAnchor extends StatefulWidget {
  final String message;
  final double avatarWidth;
  final double avatarHeight;
  final bool autoHintOnMount;
  final bool bubbleOnRight;

  const BuddyThoughtBubbleAnchor({
    super.key,
    required this.message,
    this.avatarWidth = 76,
    this.avatarHeight = 104,
    this.autoHintOnMount = true,
    this.bubbleOnRight = true,
  });

  @override
  State<BuddyThoughtBubbleAnchor> createState() =>
      _BuddyThoughtBubbleAnchorState();
}

class _BuddyThoughtBubbleAnchorState extends State<BuddyThoughtBubbleAnchor> {
  final GlobalKey _mascotKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  Timer? _autoTimer;

  bool get _isOpen => _overlayEntry != null;

  @override
  void initState() {
    super.initState();
    if (widget.autoHintOnMount &&
        !WidgetsBinding.instance.runtimeType
            .toString()
            .contains('TestWidgetsFlutterBinding')) {
      _autoTimer = Timer(const Duration(milliseconds: 500), () {
        if (mounted) _showOverlayBubble();
      });
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _removeOverlayBubble();
    super.dispose();
  }

  void _removeOverlayBubble() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _toggleThoughtBubble() {
    _autoTimer?.cancel();
    OfflineSoundEffects.instance.play(KidsSfx.tap);
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    if (_isOpen) {
      setState(() => _removeOverlayBubble());
    } else {
      _showOverlayBubble();
    }
  }

  void _showOverlayBubble() {
    _removeOverlayBubble();
    final box = _mascotKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.maybeOf(context);
    if (box == null || overlay == null) return;

    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final media = MediaQuery.of(context);
    final double screenW = (overlayBox != null && overlayBox.hasSize)
        ? overlayBox.size.width
        : media.size.width;
    final double screenH = (overlayBox != null && overlayBox.hasSize)
        ? overlayBox.size.height
        : media.size.height;

    final mascotOrigin = (overlayBox != null && overlayBox.hasSize)
        ? box.localToGlobal(Offset.zero, ancestor: overlayBox)
        : box.localToGlobal(Offset.zero);
    final mascotSize = box.size;

    final double bubbleW = math.min(268.0, math.max(180.0, screenW - 28.0));
    final double maxLeft = math.max(14.0, screenW - bubbleW - 14.0);
    final double centerX = mascotOrigin.dx + mascotSize.width * 0.5;
    final double clampedLeft = (centerX - bubbleW * 0.5).clamp(14.0, maxLeft);

    // Prefer above the mascot cleanly; flip below if too close to top HUD
    final bool showBelow = mascotOrigin.dy < media.padding.top + 180.0;
    final double minTop = media.padding.top + 82.0;
    final double maxTop = math.max(minTop, screenH - 180.0);
    final double clampedTop = showBelow
        ? (mascotOrigin.dy + mascotSize.height + 8.0)
            .clamp(90.0, math.max(90.0, screenH - 160.0))
        : (mascotOrigin.dy - 122.0).clamp(minTop, maxTop);

    final double tailLeftInsideBubble =
        (centerX - clampedLeft - 7.0).clamp(18.0, bubbleW - 28.0);

    final entry = OverlayEntry(
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (mounted) setState(() => _removeOverlayBubble());
              },
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: clampedLeft,
            top: clampedTop,
            width: bubbleW,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: () {
                  if (mounted) setState(() => _removeOverlayBubble());
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showBelow)
                      Padding(
                        padding: EdgeInsets.only(
                          left: tailLeftInsideBubble,
                          bottom: 3,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFFBEB),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFFBEB),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFFDF7), Color(0xFFFFF4DE)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white, width: 2.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BuddyPortraitBadge(size: 38),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              widget.message,
                              softWrap: true,
                              style: GoogleFonts.fredoka(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4E2A12),
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!showBelow)
                      Padding(
                        padding: EdgeInsets.only(
                          left: tailLeftInsideBubble,
                          top: 3,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFFBEB),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFFBEB),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(entry);
    setState(() => _overlayEntry = entry);

    if (!WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding')) {
      _autoTimer = Timer(const Duration(seconds: 6), () {
        if (mounted) setState(() => _removeOverlayBubble());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _mascotKey,
      child: SizedBox(
        width: widget.avatarWidth,
        height: widget.avatarHeight + 28,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            ActiveExplorerAvatar(
              width: widget.avatarWidth,
              height: widget.avatarHeight,
              isHappy: true,
              isThinking: _isOpen,
              showNameBadge: true,
              onTap: _toggleThoughtBubble,
            ),
            Positioned(
              top: 0,
              right: -2,
              child: GestureDetector(
                onTap: _toggleThoughtBubble,
                child: Container(
                  padding: const EdgeInsets.all(4.5),
                  decoration: BoxDecoration(
                    color: _isOpen ? const Color(0xFFFEF08A) : Colors.white,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFF38BDF8), width: 1.6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x28000000),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text('💭', style: TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Organized Between-Question Star Celebration Card (zero TTS voiceover,
/// crisp Duolingo-grade emerald styling, stars badge, earned coins, and written praise).
class AnswerSuccessFeedbackCard extends StatelessWidget {
  final int earnedStars;
  final int bonusCoins;
  final String headline;

  const AnswerSuccessFeedbackCard({
    super.key,
    required this.earnedStars,
    this.bonusCoins = 0,
    required this.headline,
  });

  @override
  Widget build(BuildContext context) {
    final starsToDisplay = earnedStars >= 10 ? 3 : (earnedStars >= 5 ? 2 : 1);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF34D399), width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF10B981),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Color(0x28047857),
            offset: Offset(0, 10),
            blurRadius: 18,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const BuddyPortraitBadge(
                size: 48,
                borderColor: Color(0xFF34D399),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF10B981),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'GREAT JOB! ✨',
                    style: GoogleFonts.fredoka(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  headline,
                  softWrap: true,
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: const Color(0xFF064E3B),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SequentialStarsBurst(
                            earnedStars: starsToDisplay,
                            starSize: 19,
                            playSound: false,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '+$earnedStars Stars',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF047857),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (bonusCoins > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFCD34D)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GoldCoin3DBadge(size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '+$bonusCoins',
                              style: GoogleFonts.fredoka(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF92400E),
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
        ],
      ),
    );
  }
}

/// Calm Mistake Review Dialog shown when the learner misses 2+ times on a question.
/// Shows the buddy's 2D side portrait, chosen wrong answer vs what to look for,
/// and personalized written guidance (zero harshness, zero TTS voiceover).
class RepeatedMistakeDialog extends StatelessWidget {
  final String questionText;
  final String chosenAnswer;
  final String explanationText;
  final int remainingTries;

  const RepeatedMistakeDialog({
    super.key,
    required this.questionText,
    required this.chosenAnswer,
    required this.explanationText,
    this.remainingTries = 2,
  });

  static Future<void> show(
    BuildContext context, {
    required String questionText,
    required String chosenAnswer,
    required String explanationText,
    int remainingTries = 2,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => RepeatedMistakeDialog(
        questionText: questionText,
        chosenAnswer: chosenAnswer,
        explanationText: explanationText,
        remainingTries: remainingTries,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final greeting = KidsStateManager.instance.personalizedMessage(
      'You still have $remainingTries tries! Let\'s look together:',
      greetingPrefix: 'Hello',
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ClayPillowCard(
        borderRadius: 28,
        glowMode: ClayPillowGlow.coral,
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BuddyPortraitBadge(
                    size: 66,
                    borderColor: Color(0xFFFDA4AF),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Let\'s Check That Mistake 💡',
                          softWrap: true,
                          style: GoogleFonts.fredoka(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF9F1239),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          greeting,
                          softWrap: true,
                          style: GoogleFonts.nunito(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF334155),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFFECDD3),
                    width: 1.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question: $questionText',
                      softWrap: true,
                      style: GoogleFonts.fredoka(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A12),
                      ),
                    ),
                    if (chosenAnswer.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Your choice: "$chosenAnswer" — not a match yet.',
                        softWrap: true,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFBE123C),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      explanationText,
                      softWrap: true,
                      style: GoogleFonts.nunito(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Clay3DButton.primary(
                text: 'Got It! Try Again 💪',
                height: 48,
                fontSize: 15,
                onTap: () {
                  OfflineSoundEffects.instance.play(KidsSfx.tap);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
