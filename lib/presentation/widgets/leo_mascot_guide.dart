import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/offline_speech_service.dart';

/// Chic Cloud Guidance Overlay (Replaces Mascot with elegant cloud bubble + realistic animated pointer)
/// - Pure English text
/// - Audio ONLY plays when user explicitly taps the speaker icon (speakOnShow: false)
/// - Accompanied by a sleek, realistic bouncing pointer pointing to the next action
/// - Clean tap-to-dismiss and auto-dismiss
class LeoMascotOverlay extends StatefulWidget {
  final String message;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;
  final String actionLabel;
  final bool autoDismiss;
  final Duration autoDismissDuration;
  final bool speakOnShow;
  final Alignment alignment;
  final bool showPointer;
  final PointerDirection pointerDirection;

  const LeoMascotOverlay({
    super.key,
    required this.message,
    this.onDismiss,
    this.onAction,
    this.actionLabel = "Let's Go! 🚀",
    this.autoDismiss = true,
    this.autoDismissDuration = const Duration(seconds: 8),
    this.speakOnShow = false, // Sound only plays on speaker tap!
    this.alignment = Alignment.bottomRight,
    this.showPointer = true,
    this.pointerDirection = PointerDirection.up,
  });

  @override
  State<LeoMascotOverlay> createState() => _LeoMascotOverlayState();
}

enum PointerDirection { up, down, left, right }

class _LeoMascotOverlayState extends State<LeoMascotOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _slideAnimation;
  Timer? _dismissTimer;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _animController.forward();

    // STRICT: Sound does NOT play on show unless explicitly enabled (default is false)
    if (widget.speakOnShow) {
      _speakMessage();
    }

    if (widget.autoDismiss) {
      _dismissTimer = Timer(widget.autoDismissDuration, () {
        if (mounted) {
          _handleDismiss();
        }
      });
    }
  }

  void _speakMessage() {
    try {
      setState(() => _isSpeaking = true);
      OfflineSpeechService().speak(widget.message);
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _isSpeaking = false);
      });
    } catch (_) {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  void _handleDismiss() {
    _dismissTimer?.cancel();
    _animController.reverse().then((_) {
      if (mounted && widget.onDismiss != null) {
        widget.onDismiss!();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value.clamp(0.01, 1.0),
            alignment: widget.alignment,
            child: child,
          ),
        );
      },
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
          child: Align(
            alignment: widget.alignment,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 1. Sleek Animated Pointer Indicator pointing toward target
                  if (widget.showPointer && widget.pointerDirection == PointerDirection.up)
                    const Padding(
                      padding: EdgeInsets.only(right: 36.0, bottom: 4.0),
                      child: _ChicPointerIndicator(direction: PointerDirection.up),
                    ),

                  // 2. Chic Cloud Bubble
                  GestureDetector(
                    onTap: _handleDismiss,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFF7FAFD),
                            Color(0xFFEDF5FD),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFBAE6FD).withOpacity(0.85),
                          width: 1.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0284C7).withOpacity(0.14),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.95),
                            blurRadius: 6,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Cloud Icon + Tag + Speaker + Close
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFE0F2FE),
                                    ),
                                    child: const Icon(
                                      Icons.cloud_rounded,
                                      size: 14,
                                      color: Color(0xFF0284C7),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F2FE),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'GUIDANCE ✨',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0369A1),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  // Elegant Speaker Button (Plays speech only when tapped!)
                                  GestureDetector(
                                    onTap: () {
                                      try {
                                        HapticFeedback.lightImpact();
                                      } catch (_) {}
                                      _speakMessage();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _isSpeaking
                                            ? const Color(0xFFFEF3C7)
                                            : const Color(0xFFF1F5F9),
                                        border: Border.all(
                                          color: _isSpeaking
                                              ? const Color(0xFFFFB020)
                                              : const Color(0xFFCBD5E1),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Icon(
                                        _isSpeaking
                                            ? Icons.volume_up_rounded
                                            : Icons.volume_up_outlined,
                                        size: 16,
                                        color: _isSpeaking
                                            ? const Color(0xFFD97706)
                                            : const Color(0xFF0284C7),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Close button
                                  GestureDetector(
                                    onTap: _handleDismiss,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFFF1F5F9),
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 13,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Message Body
                          Text(
                            widget.message,
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1E293B),
                              height: 1.35,
                            ),
                          ),

                          if (widget.onAction != null) ...[
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {
                                try {
                                  HapticFeedback.lightImpact();
                                } catch (_) {}
                                _handleDismiss();
                                widget.onAction!();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0284C7).withOpacity(0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  widget.actionLabel,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  if (widget.showPointer && widget.pointerDirection == PointerDirection.down)
                    const Padding(
                      padding: EdgeInsets.only(right: 36.0, top: 4.0),
                      child: _ChicPointerIndicator(direction: PointerDirection.down),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chic, realistic animated pointer with gentle glowing pulse
class _ChicPointerIndicator extends StatefulWidget {
  final PointerDirection direction;

  const _ChicPointerIndicator({
    required this.direction,
  });

  @override
  State<_ChicPointerIndicator> createState() => _ChicPointerIndicatorState();
}

class _ChicPointerIndicatorState extends State<_ChicPointerIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final bounce = sin(_pulseController.value * pi) * 6.0;
        final glow = 0.25 + (_pulseController.value * 0.35);

        return Transform.translate(
          offset: Offset(0, widget.direction == PointerDirection.up ? -bounce : bounce),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: const Color(0xFF38BDF8),
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0284C7).withOpacity(glow),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              widget.direction == PointerDirection.up
                  ? Icons.touch_app_rounded
                  : Icons.arrow_downward_rounded,
              size: 20,
              color: const Color(0xFF0284C7),
            ),
          ),
        );
      },
    );
  }
}

/// Floating Chic Cloud Help Button (replaces Leo button with sleek cloud compass pill)
class LeoBuddyButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool hasUnread;

  const LeoBuddyButton({
    super.key,
    required this.onTap,
    this.hasUnread = true,
  });

  @override
  State<LeoBuddyButton> createState() => _LeoBuddyButtonState();
}

class _LeoBuddyButtonState extends State<LeoBuddyButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final floatY = sin(_floatController.value * pi) * 3.0;
        return Transform.translate(
          offset: Offset(0, -floatY),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () {
          try {
            HapticFeedback.lightImpact();
          } catch (_) {}
          widget.onTap();
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: const Color(0xFF38BDF8),
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.95),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.cloud_rounded,
                size: 24,
                color: Color(0xFF0284C7),
              ),
              const Positioned(
                bottom: 11,
                right: 11,
                child: Icon(
                  Icons.auto_awesome,
                  size: 11,
                  color: Color(0xFFFFB020),
                ),
              ),
              if (widget.hasUnread)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFEF4444),
                      border: Border.all(color: Colors.white, width: 1.5),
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

/// Pulsing Aura highlight to draw attention to target button/card
class LeoPulseHighlight extends StatefulWidget {
  final Widget child;
  final bool isHighlightActive;
  final double borderRadius;

  const LeoPulseHighlight({
    super.key,
    required this.child,
    this.isHighlightActive = true,
    this.borderRadius = 28,
  });

  @override
  State<LeoPulseHighlight> createState() => _LeoPulseHighlightState();
}

class _LeoPulseHighlightState extends State<LeoPulseHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isHighlightActive) return widget.child;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final progress = _pulseController.value;
        final glowSpread = 2.0 + (progress * 5.0);
        final glowAlpha = 0.35 + (progress * 0.40);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF38BDF8).withOpacity(glowAlpha),
                blurRadius: 16 + (progress * 8),
                spreadRadius: glowSpread,
              ),
            ],
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.85 + (progress * 0.15)),
              width: 2.2,
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
