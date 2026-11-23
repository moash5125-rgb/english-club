import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/kids_clay_theme.dart';

/// Tactile 3D pressable Claymorphic button with physical sink animation,
/// 3D bottom lip, top inner highlight, and haptic feedback.
class Clay3DButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? iconWidget;
  final Color surfaceColor;
  final Color lipColor;
  final Color highlightColor;
  final Color textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;
  final double lipHeight;
  final bool isEnabled;
  final EdgeInsetsGeometry padding;

  const Clay3DButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.iconWidget,
    this.surfaceColor = KidsClayTheme.actionGreen,
    this.lipColor = KidsClayTheme.actionGreenLip,
    this.highlightColor = KidsClayTheme.actionGreenHighlight,
    this.textColor = Colors.white,
    this.width,
    this.height = 54.0,
    this.borderRadius = 22.0,
    this.fontSize = 17.0,
    this.lipHeight = 5.0,
    this.isEnabled = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 20.0),
  });

  /// Factory for primary green action button (e.g. NEXT, PLAY, DONE)
  factory Clay3DButton.primary({
    required String text,
    VoidCallback? onTap,
    IconData? icon,
    double? width,
    double height = 54.0,
    double fontSize = 17.0,
  }) {
    return Clay3DButton(
      text: text,
      onTap: onTap,
      icon: icon,
      surfaceColor: KidsClayTheme.actionGreen,
      lipColor: KidsClayTheme.actionGreenLip,
      highlightColor: KidsClayTheme.actionGreenHighlight,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }

  /// Factory for mascot & speaking orange button (e.g. TAP & SAY)
  factory Clay3DButton.orange({
    required String text,
    VoidCallback? onTap,
    IconData? icon,
    Widget? iconWidget,
    double? width,
    double height = 56.0,
    double fontSize = 18.0,
  }) {
    return Clay3DButton(
      text: text,
      onTap: onTap,
      icon: icon,
      iconWidget: iconWidget,
      surfaceColor: KidsClayTheme.speakingOrange,
      lipColor: KidsClayTheme.speakingOrangeLip,
      highlightColor: KidsClayTheme.speakingOrangeHighlight,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }

  /// Factory for audio blue button (e.g. Speaker / Read to Me)
  factory Clay3DButton.blue({
    required String text,
    VoidCallback? onTap,
    IconData? icon,
    double? width,
    double height = 52.0,
    double fontSize = 16.0,
  }) {
    return Clay3DButton(
      text: text,
      onTap: onTap,
      icon: icon,
      surfaceColor: KidsClayTheme.audioBlue,
      lipColor: KidsClayTheme.audioBlueLip,
      highlightColor: KidsClayTheme.audioBlueHighlight,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }

  /// Factory for treasure gold button (e.g. Claim Reward, Open Chest)
  factory Clay3DButton.gold({
    required String text,
    VoidCallback? onTap,
    IconData? icon,
    double? width,
    double height = 54.0,
    double fontSize = 17.0,
  }) {
    return Clay3DButton(
      text: text,
      onTap: onTap,
      icon: icon,
      surfaceColor: KidsClayTheme.treasureGold,
      lipColor: KidsClayTheme.treasureGoldLip,
      highlightColor: KidsClayTheme.treasureGoldHighlight,
      textColor: KidsClayTheme.textCocoaDark,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }

  /// Factory for purple button (e.g. Phonics, Eraser)
  factory Clay3DButton.purple({
    required String text,
    VoidCallback? onTap,
    IconData? icon,
    double? width,
    double height = 52.0,
    double fontSize = 16.0,
  }) {
    return Clay3DButton(
      text: text,
      onTap: onTap,
      icon: icon,
      surfaceColor: KidsClayTheme.phonicsPurple,
      lipColor: KidsClayTheme.phonicsPurpleLip,
      highlightColor: KidsClayTheme.phonicsPurpleHighlight,
      width: width,
      height: height,
      fontSize: fontSize,
    );
  }

  @override
  State<Clay3DButton> createState() => _Clay3DButtonState();
}

class _Clay3DButtonState extends State<Clay3DButton> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails details) {
    if (!widget.isEnabled || widget.onTap == null) return;
    setState(() => _isPressed = true);
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  void _onTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
      widget.onTap?.call();
    }
  }

  void _onTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double sinkOffset = _isPressed ? (widget.lipHeight - 1.0) : 0.0;

    final effectiveSurface = widget.isEnabled ? widget.surfaceColor : Colors.grey.shade400;
    final effectiveLip = widget.isEnabled ? widget.lipColor : Colors.grey.shade600;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: widget.width,
        height: widget.height + widget.lipHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // 1. Bottom Lip (The physical 3D extrusion)
            Positioned(
              top: widget.lipHeight,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: effectiveLip,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Front Cap (Translates down when pressed)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOutCubic,
              top: sinkOffset,
              left: 0,
              right: 0,
              height: widget.height,
              child: Container(
                padding: widget.padding,
                decoration: BoxDecoration(
                  color: effectiveSurface,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      widget.isEnabled ? widget.highlightColor : Colors.grey.shade300,
                      effectiveSurface,
                    ],
                    stops: const [0.0, 0.4],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Top Gloss Specular Highlight Capsule
                    Positioned(
                      top: 4,
                      left: 16,
                      right: 16,
                      height: widget.height * 0.35,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.borderRadius),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.5),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (widget.iconWidget != null) ...[
                          widget.iconWidget!,
                          const SizedBox(width: 8),
                        ] else if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            color: widget.textColor,
                            size: widget.fontSize + 4,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.text,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: GoogleFonts.fredoka(
                                fontSize: widget.fontSize,
                                fontWeight: FontWeight.w700,
                                color: widget.textColor,
                                letterSpacing: 0.8,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    offset: const Offset(0, 1.5),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
