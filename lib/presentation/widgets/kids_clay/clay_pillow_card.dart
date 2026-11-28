import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

enum ClayPillowGlow {
  none,
  rainbow,
  green,
  coral,
  gold,
  sky,
}

/// Tactile, puffy 3D Warm-Cream Cushion ("Pillow") Card matching the uploaded 3D block art (`block_card_blank.png`).
/// - When square/block-proportioned (or [useBlockAsset] is true), renders `assets/kids_v2/block_card_blank.png`
///   directly for pixel-exact orange glossy 3D bevels and cream cushion interior.
/// - For wide horizontal banners/pills, renders matching orange-amber glossy rims & cream cushion dome.
/// - Supports vibrant Rainbow/Green/Coral/Gold/Sky halo glows on selection, active glow, or errors.
class ClayPillowCard extends StatefulWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final ClayPillowGlow glowMode;
  final bool showInnerNest;
  final Color? tintTop;
  final Color? tintBottom;
  final bool? useBlockAsset;

  const ClayPillowCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 26.0,
    this.padding = const EdgeInsets.all(12.0),
    this.onTap,
    this.glowMode = ClayPillowGlow.none,
    this.showInnerNest = true,
    this.tintTop,
    this.tintBottom,
    this.useBlockAsset,
  });

  @override
  State<ClayPillowCard> createState() => _ClayPillowCardState();
}

class _ClayPillowCardState extends State<ClayPillowCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius;

    final topCream = widget.tintTop ??
        (widget.glowMode == ClayPillowGlow.green
            ? const Color(0xFFF3FFF5)
            : widget.glowMode == ClayPillowGlow.coral
                ? const Color(0xFFFFF4F4)
                : widget.glowMode == ClayPillowGlow.gold
                    ? const Color(0xFFFFFAEB)
                    : const Color(0xFFFFF6DC));

    final bottomCream = widget.tintBottom ??
        (widget.glowMode == ClayPillowGlow.green
            ? const Color(0xFFD5F5DD)
            : widget.glowMode == ClayPillowGlow.coral
                ? const Color(0xFFFEDCDC)
                : widget.glowMode == ClayPillowGlow.gold
                    ? const Color(0xFFFCE9B8)
                    : const Color(0xFFFFDE9F));

    final rimColor = widget.glowMode == ClayPillowGlow.green
        ? const Color(0xFF4ADE80)
        : widget.glowMode == ClayPillowGlow.coral
            ? const Color(0xFFFB7185)
            : const Color(0xFFFFA726);

    final lipColor = widget.glowMode == ClayPillowGlow.green
        ? const Color(0xFF16A34A)
        : widget.glowMode == ClayPillowGlow.coral
            ? const Color(0xFFE11D48)
            : const Color(0xFFE68A00);

    Widget buildInterior({required bool canUseBlock}) {
      if (canUseBlock && widget.tintTop == null) {
        // Pixel-exact uploaded 3D orange-rimmed glossy cream block asset
        return Stack(
          fit: StackFit.loose,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/kids_v2/block_card_blank.png',
                fit: BoxFit.fill,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            if (widget.glowMode == ClayPillowGlow.rainbow ||
                widget.glowMode == ClayPillowGlow.green)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius * 0.72),
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF6EE7B7).withOpacity(0.42),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else if (widget.glowMode == ClayPillowGlow.coral)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius * 0.72),
                      color: const Color(0xFFFB7185).withOpacity(0.18),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ],
        );
      }

      return Stack(
        fit: StackFit.loose,
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 3,
            left: 10,
            right: 10,
            height: 15,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.84),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.showInnerNest)
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius * 0.72),
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.08),
                        radius: 0.75,
                        colors: widget.glowMode == ClayPillowGlow.rainbow ||
                                widget.glowMode == ClayPillowGlow.green
                            ? [
                                const Color(0xFF6EE7B7).withOpacity(0.45),
                                const Color(0xFFE6CE9F).withOpacity(0.28),
                                Colors.transparent,
                              ]
                            : [
                                const Color(0xFFD6B98A).withOpacity(0.36),
                                const Color(0xFFE6CE9F).withOpacity(0.16),
                                Colors.transparent,
                              ],
                        stops: const [0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ],
      );
    }

    Widget pillow = AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: widget.width,
        height: widget.height,
        padding: EdgeInsets.all(widget.glowMode == ClayPillowGlow.none ? 0 : 3.2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius + 2),
          gradient: _outerGlowGradient(),
          boxShadow: _outerShadows(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final knownW = widget.width ??
                (constraints.hasBoundedWidth ? constraints.maxWidth : 0);
            final knownH = widget.height ??
                (constraints.hasBoundedHeight ? constraints.maxHeight : 0);
            // Keep raster `block_card_blank.png` strictly for square-ish cards so wide pills/cards NEVER get stretched side borders!
            final autoBlock = knownW > 0 &&
                knownH > 0 &&
                (knownW / knownH) >= 0.80 &&
                (knownW / knownH) <= 1.28;
            final canUseBlock = widget.useBlockAsset ?? autoBlock;
            final usingAssetBg = canUseBlock && widget.tintTop == null;

            return Container(
              decoration: usingAssetBg
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7B572D).withOpacity(0.18),
                          offset: Offset(0, _isPressed ? 2.0 : 6.0),
                          blurRadius: 12,
                        ),
                      ],
                    )
                  : BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [topCream, bottomCream],
                      ),
                      border: Border.all(
                        color: rimColor,
                        width: 2.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: lipColor.withOpacity(0.62),
                          offset: Offset(0, _isPressed ? 2.0 : 4.8),
                          blurRadius: 0,
                        ),
                        BoxShadow(
                          color: const Color(0xFF7B572D).withOpacity(0.18),
                          offset: const Offset(0, 8),
                          blurRadius: 14,
                        ),
                      ],
                    ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius - 1.5),
                child: buildInterior(canUseBlock: canUseBlock),
              ),
            );
          },
        ),
      ),
    );

    if (widget.onTap == null) return pillow;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (mounted) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      onTapCancel: () {
        if (mounted) setState(() => _isPressed = false);
      },
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        widget.onTap!();
      },
      child: pillow,
    );
  }

  Gradient? _outerGlowGradient() {
    switch (widget.glowMode) {
      case ClayPillowGlow.rainbow:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF8A3D),
            Color(0xFFFACC15),
            Color(0xFF4ADE80),
            Color(0xFF38BDF8),
            Color(0xFFA855F7),
          ],
        );
      case ClayPillowGlow.green:
        return const LinearGradient(
          colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
        );
      case ClayPillowGlow.coral:
        return const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
        );
      case ClayPillowGlow.gold:
        return const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        );
      case ClayPillowGlow.sky:
        return const LinearGradient(
          colors: [Color(0xFF7DD3FC), Color(0xFF0284C7)],
        );
      case ClayPillowGlow.none:
        return null;
    }
  }

  List<BoxShadow> _outerShadows() {
    switch (widget.glowMode) {
      case ClayPillowGlow.rainbow:
        return [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.32),
            blurRadius: 16,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: const Color(0xFFA855F7).withOpacity(0.24),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ];
      case ClayPillowGlow.green:
        return [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.35),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ];
      case ClayPillowGlow.coral:
        return [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.30),
            blurRadius: 12,
          ),
        ];
      case ClayPillowGlow.gold:
        return [
          BoxShadow(
            color: const Color(0xFFF59E0B).withOpacity(0.34),
            blurRadius: 14,
          ),
        ];
      case ClayPillowGlow.sky:
        return [
          BoxShadow(
            color: const Color(0xFF0EA5E9).withOpacity(0.28),
            blurRadius: 12,
          ),
        ];
      case ClayPillowGlow.none:
        return const [];
    }
  }
}

/// Large warm cream cushion board container (e.g. outer card frame behind 2x2 tiles in Image 3).
class ClayCreamBoard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  const ClayCreamBoard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.borderRadius = 34.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFAF0), Color(0xFFFCEFD7)],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFFE6D0A7),
            offset: Offset(0, 6),
            blurRadius: 0,
          ),
          BoxShadow(
            color: const Color(0xFF6B4226).withOpacity(0.14),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Glossy 3D Puffy Candy Letter matching the toy-like sculpted letters in Image 4.
/// Renders thick cocoa outline, rich colorful candy gradient, upper sheen & gentle 3D tilt.
class ClayPuffyLetter extends StatelessWidget {
  final String text;
  final double fontSize;
  final List<Color>? colors;
  final Color outlineColor;
  final double tiltRadians;

  const ClayPuffyLetter({
    super.key,
    required this.text,
    this.fontSize = 36,
    this.colors,
    this.outlineColor = const Color(0xFF4A250B),
    this.tiltRadians = 0.0,
  });

  static List<Color> paletteFor(String key) {
    const palettes = [
      [Color(0xFF7DD3FC), Color(0xFF0284C7)], // Candy Sky Blue
      [Color(0xFFFF85A1), Color(0xFFE11D48)], // Berry Pink
      [Color(0xFFFDE047), Color(0xFFF97316)], // Sunny Mango
      [Color(0xFF86EFAC), Color(0xFF16A34A)], // Mint Lime
      [Color(0xFFC4B5FD), Color(0xFF7C3AED)], // Grape Purple
      [Color(0xFFFDBA74), Color(0xFFEA580C)], // Tangerine
    ];
    return palettes[key.hashCode.abs() % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final activeColors = colors ?? paletteFor(text);
    final scaledSize = text.length > 2
        ? (fontSize * 0.65).clamp(16.0, fontSize)
        : (text.length == 2 ? (fontSize * 0.80).clamp(18.0, fontSize) : fontSize);

    final baseStyle = GoogleFonts.fredoka(
      fontSize: scaledSize,
      fontWeight: FontWeight.w800,
      height: 1.05,
    );

    return Transform.rotate(
      angle: tiltRadians,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 4.0),
        child: Stack(
          alignment: Alignment.center,
          children: [
          // Soft bottom cast shadow
          Transform.translate(
            offset: const Offset(0, 3.2),
            child: Text(
              text,
              style: baseStyle.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 5.5
                  ..strokeJoin = StrokeJoin.round
                  ..color = outlineColor.withOpacity(0.35),
              ),
            ),
          ),

          // Solid warm outline border
          Text(
            text,
            style: baseStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 4.6
                ..strokeJoin = StrokeJoin.round
                ..color = outlineColor,
            ),
          ),

          // Candy glossy gradient fill
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: activeColors,
            ).createShader(bounds),
            child: Text(
              text,
              style: baseStyle.copyWith(
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.white.withOpacity(0.55),
                    offset: const Offset(0, -1.2),
                    blurRadius: 1.5,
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

/// Puffy Cream 3D Speech Bubble with Rainbow-colored highlighted target word
/// and integrated Glossy 3D Blue Audio Button (Image 3 style!).
class ClaySpeechBubble extends StatelessWidget {
  final String prefixText;
  final String? highlightedWord;
  final String? subtitleText;
  final VoidCallback onAudioTap;
  final bool isSpeaking;

  const ClaySpeechBubble({
    super.key,
    required this.prefixText,
    this.highlightedWord,
    this.subtitleText,
    required this.onAudioTap,
    this.isSpeaking = false,
  });

  static const List<Color> _rainbowWordColors = [
    Color(0xFFE11D48), // Rose Red
    Color(0xFFF97316), // Vivid Orange
    Color(0xFFEAB308), // Sunny Amber
    Color(0xFF16A34A), // Fresh Green
    Color(0xFF0284C7), // Ocean Blue
    Color(0xFF9333EA), // Royal Purple
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerLeft,
      children: [
        // Left speech tail pointer toward Fox
        Positioned(
          left: -9,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
        ),

        // Main Cream Pillow Bubble
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFDF7), Color(0xFFF5E5C5)],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFFDCC296),
                offset: Offset(0, 4.5),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Color(0x1E000000),
                offset: Offset(0, 8),
                blurRadius: 14,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      prefixText,
                      softWrap: true,
                      style: GoogleFonts.fredoka(
                        fontSize: highlightedWord != null ? 15.0 : 15.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A12),
                        height: 1.24,
                      ),
                    ),
                    if (highlightedWord != null && highlightedWord!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Wrap(
                          children: highlightedWord!
                              .toUpperCase()
                              .split('')
                              .asMap()
                              .entries
                              .map((e) {
                            final ch = e.value;
                            final c = _rainbowWordColors[
                                e.key % _rainbowWordColors.length];
                            return Text(
                              ch,
                              style: GoogleFonts.fredoka(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: c,
                                letterSpacing: 0.6,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    if (subtitleText != null && subtitleText!.isNotEmpty)
                      Text(
                        subtitleText!,
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8B6540),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Glossy 3D Sky-Blue Circle Audio Button
              GestureDetector(
                onTap: () {
                  try {
                    HapticFeedback.lightImpact();
                  } catch (_) {}
                  onAudioTap();
                },
                child: AnimatedScale(
                  scale: isSpeaking ? 1.09 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF60C8FF), Color(0xFF0284C7)],
                      ),
                      border: Border.all(color: Colors.white, width: 2.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF035388),
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                        BoxShadow(
                          color: Color(0x330284C7),
                          offset: Offset(0, 7),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 4,
                          child: Container(
                            width: 24,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.42),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        Icon(
                          isSpeaking
                              ? Icons.volume_up_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Borderless glossy 3D puffed letter cutout (`assets/kids_v2/glyphs/`)
/// used directly inside single-frame `ClayPillowCard`s so quiz tiles
/// avoid any nested card-inside-card frame.
class KidsGlossyLetterGlyph extends StatelessWidget {
  final String text;
  final double size;

  const KidsGlossyLetterGlyph({
    super.key,
    required this.text,
    this.size = 76.0,
  });

  static String? _glyphForChar(String ch) {
    if (ch.length != 1) return null;
    final code = ch.codeUnitAt(0);
    if (code >= 65 && code <= 90) {
      return 'assets/kids_v2/glyphs/upper_$ch.png';
    }
    if (code >= 97 && code <= 122) {
      return 'assets/kids_v2/glyphs/lower_$ch.png';
    }
    return null;
  }

  Widget _buildChar(String ch, double charSize) {
    final asset = _glyphForChar(ch);
    if (asset == null) {
      return ClayPuffyLetter(
        text: ch,
        fontSize: charSize * 0.62,
      );
    }
    return Image.asset(
      asset,
      width: charSize,
      height: charSize,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => ClayPuffyLetter(
        text: ch,
        fontSize: charSize * 0.62,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    if (trimmed.length <= 1) {
      return _buildChar(trimmed, size);
    }
    final subSize = (size * 0.66).clamp(32.0, size);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: trimmed
            .split('')
            .map(
              (c) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: _buildChar(c, subSize),
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Renders the user's exact glossy 3D orange-rimmed letter block tile
/// (`assets/kids_v2/letters/upper_A.png`..`upper_Z.png`, `lower_a.png`..`lower_z.png`)
/// or pairs of tiles for 2-letter phonics blends (`AI`, `SH`, `CK`, `OR`).
class KidsLetterBlockTile extends StatelessWidget {
  final String text;
  final double size;
  final double tiltRadians;
  final bool isHinted;
  final ClayPillowGlow glowMode;
  final VoidCallback? onTap;

  const KidsLetterBlockTile({
    super.key,
    required this.text,
    this.size = 62.0,
    this.tiltRadians = 0.0,
    this.isHinted = false,
    this.glowMode = ClayPillowGlow.none,
    this.onTap,
  });

  static String? _assetForChar(String ch) {
    if (ch.length != 1) return null;
    final code = ch.codeUnitAt(0);
    if (code >= 65 && code <= 90) {
      return 'assets/kids_v2/letters/upper_$ch.png';
    }
    if (code >= 97 && code <= 122) {
      return 'assets/kids_v2/letters/lower_$ch.png';
    }
    return null;
  }

  Widget _singleGlyph(String ch, double tileSize) {
    final asset = _assetForChar(ch);
    if (asset == null) {
      return ClayPuffyLetter(
        text: ch,
        fontSize: tileSize * 0.56,
      );
    }
    return Image.asset(
      asset,
      width: tileSize,
      height: tileSize,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => ClayPuffyLetter(
        text: ch,
        fontSize: tileSize * 0.56,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final isSingle = trimmed.length == 1;
    final Widget tileGraphic;

    if (isSingle) {
      tileGraphic = _singleGlyph(trimmed, size);
    } else {
      final chars = trimmed.split('');
      final subSize = (size * 0.78).clamp(38.0, size);
      tileGraphic = Row(
        mainAxisSize: MainAxisSize.min,
        children: chars.map((c) => _singleGlyph(c, subSize)).toList(),
      );
    }

    final content = Transform.rotate(
      angle: tiltRadians,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.24),
          boxShadow: [
            if (isHinted || glowMode == ClayPillowGlow.gold)
              BoxShadow(
                color: const Color(0xFFFACC15).withOpacity(0.75),
                blurRadius: 16,
                spreadRadius: 2,
              )
            else if (glowMode == ClayPillowGlow.rainbow ||
                glowMode == ClayPillowGlow.green)
              BoxShadow(
                color: const Color(0xFF4ADE80).withOpacity(0.65),
                blurRadius: 14,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: const Color(0xFF5A3515).withOpacity(0.24),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: tileGraphic,
      ),
    );

    if (onTap == null) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        onTap!();
      },
      child: content,
    );
  }
}
