import 'package:flutter/material.dart';
import '../../../core/theme/kids_clay_theme.dart';
import 'clay_pillow_card.dart';

/// Tactile cushioned 3D Clay Card backed by [ClayPillowCard] so every card in Kids Track
/// renders with warm puffy cream highlights, inner nest softness, and rounded 3D depth.
class ClayCard extends StatelessWidget {
  final Widget child;
  final Color surfaceColor;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final bool hasActiveGlow;
  final Color glowColor;
  final VoidCallback? onTap;

  const ClayCard({
    super.key,
    required this.child,
    this.surfaceColor = KidsClayTheme.cardWarmCream,
    this.borderColor = KidsClayTheme.cardBorder,
    this.borderRadius = 26.0,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.width,
    this.height,
    this.hasActiveGlow = false,
    this.glowColor = KidsClayTheme.treasureGold,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = ClayPillowCard(
      width: width,
      height: height,
      borderRadius: borderRadius,
      padding: padding,
      glowMode: hasActiveGlow
          ? (glowColor == KidsClayTheme.actionGreen
              ? ClayPillowGlow.rainbow
              : ClayPillowGlow.gold)
          : ClayPillowGlow.none,
      onTap: onTap,
      child: child,
    );

    if (margin != null) {
      return Padding(padding: margin!, child: card);
    }
    return card;
  }
}
