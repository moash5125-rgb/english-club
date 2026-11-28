import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_themes.dart';

enum PinVerdict {
  idle,
  evaluating,
  success,
  failure,
}

class PinMorphingBox extends StatefulWidget {
  final int pinLength;
  final String currentPin;
  final PinVerdict verdict;
  final VoidCallback? onAnimationComplete;

  const PinMorphingBox({
    super.key,
    this.pinLength = 6,
    required this.currentPin,
    required this.verdict,
    this.onAnimationComplete,
  });

  @override
  State<PinMorphingBox> createState() => PinMorphingBoxState();
}

class PinMorphingBoxState extends State<PinMorphingBox>
    with TickerProviderStateMixin {
  late AnimationController _mergeController;
  late Animation<double> _mergeAnimation;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // Fluid Merge inward animation (~450ms)
    _mergeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _mergeAnimation = CurvedAnimation(
      parent: _mergeController,
      curve: Curves.easeInOutCubicEmphasized,
    );

    // Damped spring horizontal shake for failure state
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );

    // Pulse animation for evaluating & success glow
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant PinMorphingBox oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.currentPin.length == widget.pinLength &&
        oldWidget.currentPin.length < widget.pinLength) {
      // 6th digit entered: Trigger Fluid Merge inward
      _mergeController.forward();
    } else if (widget.currentPin.length < widget.pinLength &&
        oldWidget.currentPin.length == widget.pinLength) {
      // PIN reset: Fluid split outward
      _mergeController.reverse();
    }

    if (widget.verdict == PinVerdict.failure &&
        oldWidget.verdict != PinVerdict.failure) {
      // Trigger horizontal shake and haptic
      try {
        HapticFeedback.heavyImpact();
      } catch (_) {}
      _shakeController.forward(from: 0.0);
    } else if (widget.verdict == PinVerdict.success &&
        oldWidget.verdict != PinVerdict.success) {
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _mergeController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 320.0;
        final boxGap = (totalWidth * 0.022).clamp(4.0, 8.0);
        final boxWidth =
            ((totalWidth - boxGap * (widget.pinLength - 1)) / widget.pinLength)
                .clamp(30.0, 44.0);
        final boxHeight = (boxWidth * 1.22).clamp(42.0, 54.0);
        final mergedWidth = totalWidth.clamp(190.0, 260.0);
        final totalSpread =
            boxWidth * widget.pinLength + boxGap * (widget.pinLength - 1);
        final startX = (totalWidth - totalSpread) / 2;

        return AnimatedBuilder(
          animation: Listenable.merge([
            _mergeAnimation,
            _shakeAnimation,
            _pulseController,
          ]),
          builder: (context, child) {
            final mergeT = _mergeAnimation.value;
            final shakeProgress = _shakeAnimation.value;
            final shakeOffset = shakeProgress > 0 && shakeProgress < 1.0
                ? sin(shakeProgress * 4 * pi) * (1.0 - shakeProgress) * 14.0
                : 0.0;

            final centerX = totalWidth / 2;

            return Transform.translate(
              offset: Offset(shakeOffset, 0),
              child: SizedBox(
                width: totalWidth,
                height: boxHeight + 10,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // =========================================================
                    // 1. The 6 Individual Sliding Glass Boxes
                    // =========================================================
                    if (mergeT < 0.99)
                      ...List.generate(widget.pinLength, (index) {
                        final naturalX = startX + index * (boxWidth + boxGap);
                        // Glide from naturalX towards center X
                        final currentX = naturalX + (centerX - (naturalX + boxWidth / 2)) * mergeT;
                        final isFilled = index < widget.currentPin.length;
                        final isActive = index == widget.currentPin.length &&
                            widget.currentPin.length < widget.pinLength;
                        final boxOpacity = (1.0 - mergeT).clamp(0.0, 1.0);

                        return Positioned(
                          left: currentX,
                          top: 5,
                          child: Opacity(
                            opacity: boxOpacity,
                            child: Container(
                              width: boxWidth,
                              height: boxHeight,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: isFilled
                                    ? LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.9)
                                    : (isActive
                                        ? LuxuryEmeraldColors.surfaceContainerHighest.withOpacity(0.9)
                                        : LuxuryEmeraldColors.surfaceContainerLow.withOpacity(0.6)),
                                border: Border.all(
                                  color: isActive
                                      ? LuxuryEmeraldColors.primary.withOpacity(0.8)
                                      : (isFilled
                                          ? LuxuryEmeraldColors.primaryContainer.withOpacity(0.5)
                                          : LuxuryEmeraldColors.outlineVariant.withOpacity(0.2)),
                                  width: isActive ? 1.5 : 1.0,
                                ),
                                boxShadow: isActive
                                    ? [
                                        BoxShadow(
                                          color: LuxuryEmeraldColors.primary.withOpacity(0.25),
                                          blurRadius: 14,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : (isFilled
                                        ? [
                                            BoxShadow(
                                              color: LuxuryEmeraldColors.primary.withOpacity(0.15),
                                              blurRadius: 8,
                                            ),
                                          ]
                                        : null),
                              ),
                              child: Center(
                                child: isFilled
                                    ? Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: LuxuryEmeraldColors.primary,
                                          boxShadow: [
                                            BoxShadow(
                                              color: LuxuryEmeraldColors.primary.withOpacity(0.9),
                                              blurRadius: 10,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
                                      )
                                    : (isActive
                                        ? Container(
                                            width: 2.5,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(2),
                                              color: LuxuryEmeraldColors.primary.withOpacity(
                                                0.4 + 0.6 * _pulseController.value,
                                              ),
                                            ),
                                          )
                                        : Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.4),
                                            ),
                                          )),
                              ),
                            ),
                          ),
                        );
                      }),

                    // =========================================================
                    // 2. The Single Merged Golden Vault Box
                    // =========================================================
                    if (mergeT > 0.01)
                      Opacity(
                        opacity: mergeT.clamp(0.0, 1.0),
                        child: _buildMergedBox(
                          width: (boxWidth + (mergedWidth - boxWidth) * mergeT),
                          height: boxHeight,
                          mergeProgress: mergeT,
                          targetWidth: mergedWidth,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMergedBox({
    required double width,
    required double height,
    required double mergeProgress,
    required double targetWidth,
  }) {
    Color borderColor;
    Color glowColor;
    Widget content;

    switch (widget.verdict) {
      case PinVerdict.success:
        borderColor = const Color(0xFF43FFBB);
        glowColor = const Color(0xFF43FFBB).withOpacity(0.45);
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF43FFBB),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 16,
                color: Color(0xFF041614),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ACCESS GRANTED',
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: const Color(0xFF43FFBB),
              ),
            ),
          ],
        );
        break;

      case PinVerdict.failure:
        borderColor = LuxuryEmeraldColors.error;
        glowColor = LuxuryEmeraldColors.error.withOpacity(0.4);
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: LuxuryEmeraldColors.error,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: Color(0xFF041614),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'INCORRECT PASSCODE',
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: LuxuryEmeraldColors.error,
              ),
            ),
          ],
        );
        break;

      case PinVerdict.evaluating:
      case PinVerdict.idle:
        borderColor = LuxuryEmeraldColors.primary;
        glowColor = LuxuryEmeraldColors.primary.withOpacity(0.25 + 0.2 * _pulseController.value);
        content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(LuxuryEmeraldColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'VERIFYING PEDIGREE...',
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: LuxuryEmeraldColors.primary,
              ),
            ),
          ],
        );
        break;
    }

    // Only reveal verdict content when merged box has reached near full width (>= 85%)
    final contentOpacity = mergeProgress >= 0.85
        ? ((mergeProgress - 0.85) / 0.15).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.95),
        border: Border.all(
          color: borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor,
            blurRadius: 20,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Opacity(
              opacity: contentOpacity,
              child: Container(
                width: targetWidth - 20,
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
