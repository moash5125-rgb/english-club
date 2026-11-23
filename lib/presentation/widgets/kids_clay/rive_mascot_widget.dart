import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Clean, responsive Rive character & micro-interaction widget.
/// Renders vector 60/120fps animated assets with zero pixelation.
class RiveMascotWidget extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const RiveMascotWidget({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallback,
  });

  /// The Explorer Fox Mascot (Screen 04, 05, 06, 07, 09, 10)
  factory RiveMascotWidget.fox({double? width, double? height, BoxFit fit = BoxFit.contain, Widget? fallback}) {
    return RiveMascotWidget(
      assetPath: 'assets/rive/fox_character.riv',
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
    );
  }

  /// The Happy Word Monster (Screen 08)
  factory RiveMascotWidget.monster({double? width, double? height, BoxFit fit = BoxFit.contain, Widget? fallback}) {
    return RiveMascotWidget(
      assetPath: 'assets/rive/happy_monster.riv',
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
    );
  }

  /// The Cute Red Monster Alternative
  factory RiveMascotWidget.cuteRedMonster({double? width, double? height, BoxFit fit = BoxFit.contain, Widget? fallback}) {
    return RiveMascotWidget(
      assetPath: 'assets/rive/cute_red_monster.riv',
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
    );
  }

  /// The Duolingo-style animated treasure chest
  factory RiveMascotWidget.chest({double? width, double? height, BoxFit fit = BoxFit.contain, Widget? fallback}) {
    return RiveMascotWidget(
      assetPath: 'assets/rive/duolingo_chest.riv',
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
    );
  }

  /// The 3-star rating celebration
  factory RiveMascotWidget.stars({double? width, double? height, BoxFit fit = BoxFit.contain, Widget? fallback}) {
    return RiveMascotWidget(
      assetPath: 'assets/rive/game_stars.riv',
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: RiveAnimation.asset(
        assetPath,
        fit: fit,
        placeHolder: fallback ??
            const SizedBox.shrink(),
      ),
    );
  }
}
