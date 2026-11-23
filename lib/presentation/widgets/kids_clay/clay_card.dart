import 'package:flutter/material.dart';
import '../../../core/theme/kids_clay_theme.dart';

/// Tactile cushioned 3D Clay Card with warm cream surface, layered soft depth,
/// rounded corners, and optional active glowing ring.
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
    Widget cardContent = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: KidsClayTheme.clayCardDecoration(
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        radius: borderRadius,
        hasActiveGlow: hasActiveGlow,
        glowColor: glowColor,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
