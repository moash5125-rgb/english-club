import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/kids_clay_theme.dart';

/// True 3D Claymorphic Container with Dual-Light illumination,
/// convex curvature, physical sink on press, and elastic bounce return.
class TrueClayContainer extends StatefulWidget {
  final Widget child;
  final Color surfaceColor;
  final Color? lipColor;
  final Color? highlightColor;
  final double borderRadius;
  final double depth;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isBreathing;
  final bool hasActiveGlow;
  final Color glowColor;

  const TrueClayContainer({
    super.key,
    required this.child,
    this.surfaceColor = KidsClayTheme.cardWarmCream,
    this.lipColor,
    this.highlightColor,
    this.borderRadius = 24.0,
    this.depth = 6.0,
    this.padding = const EdgeInsets.all(14.0),
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.isSelected = false,
    this.isBreathing = false,
    this.hasActiveGlow = false,
    this.glowColor = KidsClayTheme.treasureGold,
  });

  /// Factory for 3D Clay Action Buttons (Green, Orange, Blue, Purple)
  factory TrueClayContainer.button({
    Key? key,
    required Widget child,
    required Color color,
    Color? lipColor,
    double borderRadius = 22.0,
    double depth = 5.0,
    double? width,
    double height = 54.0,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 20.0),
    EdgeInsetsGeometry? margin,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return TrueClayContainer(
      key: key,
      surfaceColor: color,
      lipColor: lipColor ?? _darkenColor(color, 0.22),
      highlightColor: _lightenColor(color, 0.25),
      borderRadius: borderRadius,
      depth: depth,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      onTap: onTap,
      isSelected: isSelected,
      child: child,
    );
  }

  static Color _darkenColor(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  static Color _lightenColor(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  @override
  State<TrueClayContainer> createState() => _TrueClayContainerState();
}

class _TrueClayContainerState extends State<TrueClayContainer>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _idleAnim;

  @override
  void initState() {
    super.initState();
    _idleAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (widget.isBreathing) {
      _idleAnim.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(TrueClayContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isBreathing && !_idleAnim.isAnimating) {
      _idleAnim.repeat(reverse: true);
    } else if (!widget.isBreathing && _idleAnim.isAnimating) {
      _idleAnim.stop();
    }
  }

  @override
  void dispose() {
    _idleAnim.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
    widget.onTap!();
  }

  void _handleTapCancel() {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final double sinkY = _isPressed ? widget.depth * 0.7 : 0.0;
    final double scale = _isPressed ? 0.96 : 1.0;
    final double currentLip = _isPressed ? 1.5 : widget.depth;

    final resolvedLipColor = widget.lipColor ??
        TrueClayContainer._darkenColor(widget.surfaceColor, 0.18);
    final resolvedHighlight = widget.highlightColor ??
        TrueClayContainer._lightenColor(widget.surfaceColor, 0.22);

    Widget content = AnimatedBuilder(
      animation: _idleAnim,
      builder: (context, child) {
        final floatY = widget.isBreathing
            ? sin(_idleAnim.value * 2 * pi) * 2.0
            : 0.0;

        return Transform.translate(
          offset: Offset(0, sinkY + floatY),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: widget.width,
              height: widget.height,
              margin: widget.margin,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                // Convex Directional Surface Gradient
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    resolvedHighlight,
                    widget.surfaceColor,
                    resolvedLipColor.withOpacity(0.9),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
                // Outer Ambient and Depth Shadows
                boxShadow: [
                  // Ambient diffuse shadow
                  BoxShadow(
                    color: resolvedLipColor.withOpacity(_isPressed ? 0.2 : 0.35),
                    blurRadius: _isPressed ? 6.0 : 16.0,
                    offset: Offset(0, _isPressed ? 3.0 : 8.0),
                    spreadRadius: _isPressed ? 0.0 : 1.0,
                  ),
                  // Drop contact shadow
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4.0,
                    offset: const Offset(0, 2.0),
                  ),
                  // Active golden glow
                  if (widget.hasActiveGlow || widget.isSelected)
                    BoxShadow(
                      color: widget.glowColor.withOpacity(0.65),
                      blurRadius: 18.0,
                      spreadRadius: 2.5,
                      offset: Offset.zero,
                    ),
                ],
                // Physical Bottom Lip Border
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.45),
                    width: 1.8,
                  ),
                  left: BorderSide(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.2,
                  ),
                  right: BorderSide(
                    color: resolvedLipColor.withOpacity(0.7),
                    width: 1.5,
                  ),
                  bottom: BorderSide(
                    color: resolvedLipColor,
                    width: currentLip,
                  ),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius - 2),
                child: Stack(
                  children: [
                    // Top-Left Specular Reflection Streak
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 12,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.35),
                              Colors.white.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Child padding and content
                    Padding(
                      padding: widget.padding,
                      child: widget.child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}
