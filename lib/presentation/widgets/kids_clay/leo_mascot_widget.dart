import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/offline_speech_service.dart';
import '../../../core/theme/kids_clay_theme.dart';

/// Reactive states for Leo Explorer Mascot
enum LeoMascotState {
  idle,
  listening,
  happy,
  encourage,
  celebrate,
}

/// Upgraded Claymorphic Leo Explorer Mascot Widget
/// Featuring 5 reactive emotional states, accessory slots, idle bobbing,
/// and warm speech bubble with on-demand audio speech.
class LeoMascotWidget extends StatefulWidget {
  final LeoMascotState state;
  final double size;
  final String? speechBubbleText;
  final String? highlightedWord;
  final VoidCallback? onSpeechBubbleTap;
  final bool autoSpeakBubble;
  final String? equippedHat; // 'safari', 'wizard', 'party', null
  final String? equippedGlasses; // 'cool', 'round', null
  final String? equippedCape; // 'hero', null

  const LeoMascotWidget({
    super.key,
    this.state = LeoMascotState.idle,
    this.size = 110.0,
    this.speechBubbleText,
    this.highlightedWord,
    this.onSpeechBubbleTap,
    this.autoSpeakBubble = false,
    this.equippedHat = 'safari',
    this.equippedGlasses,
    this.equippedCape,
  });

  @override
  State<LeoMascotWidget> createState() => _LeoMascotWidgetState();
}

class _LeoMascotWidgetState extends State<LeoMascotWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _bobAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _tiltAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _bobAnimation = Tween<double>(begin: -3.0, end: 4.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _tiltAnimation = Tween<double>(begin: -0.04, end: 0.04).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    if (widget.autoSpeakBubble && widget.speechBubbleText != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _speakText(widget.speechBubbleText!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant LeoMascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoSpeakBubble &&
        widget.speechBubbleText != null &&
        widget.speechBubbleText != oldWidget.speechBubbleText) {
      _speakText(widget.speechBubbleText!);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _speakText(String text) {
    try {
      OfflineSpeechService.instance.speak(text);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        double currentBob = _bobAnimation.value;
        double currentScale = _scaleAnimation.value;
        double currentTilt = _tiltAnimation.value;

        // Custom state animations
        if (widget.state == LeoMascotState.happy || widget.state == LeoMascotState.celebrate) {
          currentBob = -8.0 * (1.0 - (_animController.value * 2 - 1.0).abs());
          currentScale = 1.0 + 0.08 * math.sin(_animController.value * math.pi * 2);
        } else if (widget.state == LeoMascotState.listening) {
          currentTilt = 0.08;
        } else if (widget.state == LeoMascotState.encourage) {
          currentBob = 4.0 * math.sin(_animController.value * math.pi * 2);
          currentTilt = -0.05;
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // 1. Leo Mascot Body with Accessories
            Transform.translate(
              offset: Offset(0, currentBob),
              child: Transform.rotate(
                angle: currentTilt,
                child: Transform.scale(
                  scale: currentScale,
                  child: _buildLeoGraphic(),
                ),
              ),
            ),

            // 2. Speech Bubble (Optional)
            if (widget.speechBubbleText != null) ...[
              const SizedBox(width: 8),
              Flexible(
                child: _buildSpeechBubble(),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildLeoGraphic() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Cape in back
          if (widget.equippedCape == 'hero')
            Positioned(
              left: 0,
              bottom: widget.size * 0.1,
              child: Container(
                width: widget.size * 0.45,
                height: widget.size * 0.55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 4,
                      offset: const Offset(-2, 4),
                    ),
                  ],
                ),
              ),
            ),

          // Main Leo Mascot Avatar Image or Graphic
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: KidsClayTheme.speakingOrangeLip.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/avatars/avatar_lion.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildFallbackLeo(),
              ),
            ),
          ),

          // Hat in front
          if (widget.equippedHat != null)
            Positioned(
              top: -widget.size * 0.15,
              child: _buildHat(widget.equippedHat!),
            ),

          // Glasses in front
          if (widget.equippedGlasses != null)
            Positioned(
              top: widget.size * 0.28,
              child: _buildGlasses(widget.equippedGlasses!),
            ),

          // Celebration sparkles
          if (widget.state == LeoMascotState.celebrate)
            Positioned(
              top: -10,
              right: -10,
              child: const Text('✨', style: TextStyle(fontSize: 24)),
            ),
        ],
      ),
    );
  }

  Widget _buildFallbackLeo() {
    return Container(
      decoration: const BoxDecoration(
        color: KidsClayTheme.speakingOrange,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '🦁',
          style: TextStyle(fontSize: widget.size * 0.55),
        ),
      ),
    );
  }

  Widget _buildHat(String hatType) {
    if (hatType == 'safari') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFD7CCC8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF8D6E63), width: 1.5),
        ),
        child: const Text('🤠', style: TextStyle(fontSize: 22)),
      );
    } else if (hatType == 'wizard') {
      return const Text('🧙', style: TextStyle(fontSize: 24));
    } else if (hatType == 'party') {
      return const Text('🎉', style: TextStyle(fontSize: 22));
    }
    return const SizedBox.shrink();
  }

  Widget _buildGlasses(String glassesType) {
    if (glassesType == 'cool') {
      return const Text('🕶️', style: TextStyle(fontSize: 22));
    }
    return const SizedBox.shrink();
  }

  Widget _buildSpeechBubble() {
    return GestureDetector(
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        if (widget.onSpeechBubbleTap != null) {
          widget.onSpeechBubbleTap!();
        } else if (widget.speechBubbleText != null) {
          _speakText(widget.speechBubbleText!);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: KidsClayTheme.cardWarmCream,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(
            color: KidsClayTheme.cardBorder,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: _buildHighlightedSpans(
                    widget.speechBubbleText!,
                    widget.highlightedWord,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: KidsClayTheme.audioBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: KidsClayTheme.audioBlueLip.withValues(alpha: 0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.volume_up_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildHighlightedSpans(String fullText, String? targetWord) {
    if (targetWord == null || targetWord.isEmpty || !fullText.contains(targetWord)) {
      return [
        TextSpan(
          text: fullText,
          style: GoogleFonts.fredoka(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: KidsClayTheme.textCocoaDark,
          ),
        ),
      ];
    }

    final spans = <TextSpan>[];
    final parts = fullText.split(targetWord);
    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        spans.add(
          TextSpan(
            text: parts[i],
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: KidsClayTheme.textCocoaDark,
            ),
          ),
        );
      }
      if (i < parts.length - 1) {
        spans.add(
          TextSpan(
            text: targetWord,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KidsClayTheme.speakingOrangeLip,
            ),
          ),
        );
      }
    }
    return spans;
  }
}
