import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/level_model.dart';

enum PinTrackType { kids, youth }
enum PinStatus { locked, active, completed }

class LevelLocationPin extends StatefulWidget {
  final LevelModel level;
  final PinTrackType trackType;
  final PinStatus status;
  final VoidCallback onTap;
  final double bobbingOffset; // Drives gentle active floating motion

  const LevelLocationPin({
    super.key,
    required this.level,
    required this.trackType,
    required this.status,
    required this.onTap,
    this.bobbingOffset = 0.0,
  });

  @override
  State<LevelLocationPin> createState() => _LevelLocationPinState();
}

class _LevelLocationPinState extends State<LevelLocationPin>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Kids track vibrant rainbow palette
  static const List<Color> _kidsPinColors = [
    Color(0xFFFF4FD8), // Pink
    Color(0xFF43FFBB), // Mint Cyan
    Color(0xFFFFBA20), // Golden Amber
    Color(0xFF4FA8FF), // Electric Blue
  ];

  // Youth track cyber neon palette
  static const List<Color> _youthPinColors = [
    Color(0xFF00E5FF), // Neon Cyan
    Color(0xFFFF8A00), // Neon Amber
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.status == PinStatus.locked) {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}
      _shakeController.forward(from: 0.0);

      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: widget.trackType == PinTrackType.kids
              ? const Color(0xFF0D1B6B)
              : const Color(0xFF0E131E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: widget.trackType == PinTrackType.kids
                  ? const Color(0xFF43FFBB).withOpacity(0.6)
                  : const Color(0xFF00E5FF).withOpacity(0.6),
              width: 1.0,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          content: Row(
            children: [
              Icon(
                Icons.lock_rounded,
                size: 18,
                color: widget.trackType == PinTrackType.kids
                    ? const Color(0xFFFFBA20)
                    : const Color(0xFFFF8A00),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Finish Level ${widget.level.levelNumber - 1} to unlock "${widget.level.title}"!',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 1800),
        ),
      );
    } else {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {}
      widget.onTap();
    }
  }

  Color _getThemeColor() {
    final idx = (widget.level.levelNumber - 1);
    if (widget.trackType == PinTrackType.kids) {
      return _kidsPinColors[idx % _kidsPinColors.length];
    } else {
      return _youthPinColors[idx % _youthPinColors.length];
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _getThemeColor();
    final isActive = widget.status == PinStatus.active;
    final isCompleted = widget.status == PinStatus.completed;
    final isLocked = widget.status == PinStatus.locked;

    if (widget.trackType == PinTrackType.kids) {
      return AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          final shakeProgress = _shakeAnimation.value;
          final shakeOffset = shakeProgress > 0 && shakeProgress < 1.0
              ? sin(shakeProgress * 4 * pi) * (1.0 - shakeProgress) * 8.0
              : 0.0;

          return Transform.translate(
            offset: Offset(
              shakeOffset,
              isActive ? widget.bobbingOffset : 0.0,
            ),
            child: child,
          );
        },
        child: GestureDetector(
          onTap: _handleTap,
          behavior: HitTestBehavior.opaque,
          child: _buildKidsClaySteppingStone(
            isActive: isActive,
            isCompleted: isCompleted,
            isLocked: isLocked,
            color: themeColor,
          ),
        ),
      );
    }

    const pinWidth = 42.0;
    const pinHeight = 50.0;

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shakeProgress = _shakeAnimation.value;
        final shakeOffset = shakeProgress > 0 && shakeProgress < 1.0
            ? sin(shakeProgress * 4 * pi) * (1.0 - shakeProgress) * 8.0
            : 0.0;

        return Transform.translate(
          offset: Offset(
            shakeOffset,
            isActive ? widget.bobbingOffset : 0.0,
          ),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _handleTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Floating Crown / Badge above Active Level Pin
            if (isActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Icon(
                  widget.trackType == PinTrackType.kids
                      ? Icons.auto_awesome_rounded
                      : Icons.radar_rounded,
                  size: 15,
                  color: widget.trackType == PinTrackType.kids
                      ? const Color(0xFFFFBA20)
                      : const Color(0xFF00E5FF),
                ),
              )
            else
              const SizedBox(height: 17),

            // Teardrop Pin Head with Glow Halo & Pulsing Sonar Ring
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Active Pulsing Sonar Bloom
                if (isActive)
                  Positioned(
                    top: -6,
                    left: -6,
                    right: -6,
                    bottom: -6,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: themeColor.withOpacity(0.6),
                            blurRadius: 18,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Teardrop Pin Shape Canvas
                CustomPaint(
                  size: const Size(pinWidth, pinHeight),
                  painter: _TeardropPinPainter(
                    color: isLocked ? const Color(0xFF1E2838) : themeColor,
                    borderColor: isLocked
                        ? Colors.white.withOpacity(0.2)
                        : (isCompleted ? const Color(0xFFFFD700) : Colors.white),
                    isLocked: isLocked,
                    isCompleted: isCompleted,
                    trackType: widget.trackType,
                  ),
                ),

                // Center Icon / Level Number
                Positioned(
                  top: 9,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isLocked
                          ? const Color(0xFF0B1320)
                          : const Color(0xFF041014),
                      border: Border.all(
                        color: isLocked
                            ? Colors.white12
                            : themeColor.withOpacity(0.5),
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: isLocked
                          ? const Icon(
                              Icons.lock_rounded,
                              size: 12,
                              color: Color(0xFF7A8B9E),
                            )
                          : Text(
                              '${widget.level.levelNumber}',
                              style: widget.trackType == PinTrackType.kids
                                  ? GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isCompleted
                                          ? const Color(0xFFFFBA20)
                                          : themeColor,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: isCompleted
                                          ? const Color(0xFF43FFBB)
                                          : themeColor,
                                    ),
                            ),
                    ),
                  ),
                ),

                // Completed Star / Checkmark Badge
                if (isCompleted)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.trackType == PinTrackType.kids
                            ? const Color(0xFFFFBA20)
                            : const Color(0xFF43FFBB),
                        border: Border.all(color: Colors.white, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: (widget.trackType == PinTrackType.kids
                                    ? const Color(0xFFFFBA20)
                                    : const Color(0xFF43FFBB))
                                .withOpacity(0.8),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          widget.trackType == PinTrackType.kids
                              ? Icons.star_rounded
                              : Icons.check_rounded,
                          size: 10,
                          color: const Color(0xFF041014),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),

            // Mini Floating Glass Label Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xCC050C1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isLocked
                      ? Colors.white.withOpacity(0.15)
                      : themeColor.withOpacity(0.65),
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                widget.trackType == PinTrackType.kids
                    ? 'Lv. ${widget.level.levelNumber}'
                    : 'LVL ${widget.level.levelNumber}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: isLocked
                      ? const Color(0xFF6E7E91)
                      : (isCompleted ? const Color(0xFFFFDCA1) : Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKidsClaySteppingStone({
    required bool isActive,
    required bool isCompleted,
    required bool isLocked,
    required Color color,
  }) {
    final baseColor = isLocked
        ? const Color(0xFFB0BEC5)
        : (isCompleted ? const Color(0xFF58CC02) : color);
    final lipColor = isLocked
        ? const Color(0xFF78909C)
        : (isCompleted ? const Color(0xFF3F9A00) : const Color(0xFFD95D14));

    // Choose authentic 3D stepping stone asset based on level number
    final levelNum = widget.level.levelNumber;
    String? stoneAsset;
    if (levelNum == 1) {
      stoneAsset = 'assets/images/kids_clay/stepping_stone_1_pink.png';
    } else if (levelNum == 2) {
      stoneAsset = 'assets/images/kids_clay/stepping_stone_2_blue.png';
    } else if (levelNum == 3) {
      stoneAsset = 'assets/images/kids_clay/stepping_stone_3_green.png';
    } else if (levelNum == 4) {
      stoneAsset = 'assets/images/kids_clay/stepping_stone_4_purple.png';
    } else if (levelNum >= 5) {
      stoneAsset = 'assets/images/kids_clay/rainbow_chest_3d.png';
    }

    return SizedBox(
      width: 72,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 3 Floating Gold Stars above completed levels
          if (isCompleted)
            const Padding(
              padding: EdgeInsets.only(bottom: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('⭐', style: TextStyle(fontSize: 10)),
                  SizedBox(width: 2),
                  Text('⭐', style: TextStyle(fontSize: 13)),
                  SizedBox(width: 2),
                  Text('⭐', style: TextStyle(fontSize: 10)),
                ],
              ),
            )
          else if (isActive)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC800),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFC800).withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Text(
                  'START!',
                  style: GoogleFonts.fredoka(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E2723),
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 18),

          // 3D Circular Clay Stepping Stone
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Active Glowing Bloom
                if (isActive)
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFC800).withValues(alpha: 0.75),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),

                // Authentic 3D Stepping Stone Render or Fallback Clay Cap
                if (stoneAsset != null)
                  Opacity(
                    opacity: isLocked ? 0.45 : 1.0,
                    child: Image.asset(
                      stoneAsset,
                      width: 54,
                      height: 54,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _buildFallbackClayCap(baseColor, lipColor, isLocked),
                    ),
                  )
                else
                  _buildFallbackClayCap(baseColor, lipColor, isLocked),

                // Center Icon if locked
                if (isLocked)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.lock_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 3),

          // Title pill below stepping stone
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isLocked ? const Color(0xFFCBD5E1) : const Color(0xFFFFD54F),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              'Lv. ${widget.level.levelNumber}',
              style: GoogleFonts.fredoka(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isLocked ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackClayCap(Color baseColor, Color lipColor, bool isLocked) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          bottom: 0,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: lipColor,
            ),
          ),
        ),
        Positioned(
          top: 0,
          child: Container(
            width: 48,
            height: 43,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: baseColor,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  baseColor.withValues(alpha: 0.85),
                  baseColor,
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: isLocked
                  ? const Icon(
                      Icons.lock_rounded,
                      size: 18,
                      color: Colors.white70,
                    )
                  : Text(
                      '${widget.level.levelNumber}',
                      style: GoogleFonts.fredoka(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 1.5),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TeardropPinPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final bool isLocked;
  final bool isCompleted;
  final PinTrackType trackType;

  _TeardropPinPainter({
    required this.color,
    required this.borderColor,
    required this.isLocked,
    required this.isCompleted,
    required this.trackType,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;

    final path = Path()
      ..moveTo(w / 2, h)
      ..quadraticBezierTo(w * 0.08, h * 0.62, 0, r)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..quadraticBezierTo(w * 0.92, h * 0.62, w / 2, h)
      ..close();

    // Grounded Drop Shadow
    canvas.drawShadow(path, Colors.black.withOpacity(0.6), 6.0, true);

    // Multi-stop 3D Gradient Fill
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isLocked
            ? [const Color(0xFF2C394B), const Color(0xFF202A38), const Color(0xFF151D28)]
            : [
                color.withOpacity(0.95),
                color,
                color.withOpacity(0.75),
              ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Specular Highlight
    final glossPath = Path()
      ..moveTo(r, 2)
      ..arcToPoint(Offset(w - 6, r), radius: Radius.circular(r - 2))
      ..lineTo(r, r - 3)
      ..close();
    final glossPaint = Paint()
      ..color = Colors.white.withOpacity(isLocked ? 0.08 : 0.38)
      ..style = PaintingStyle.fill;
    canvas.drawPath(glossPath, glossPaint);

    // Outer Crisp Border
    final borderPaint = Paint()
      ..color = borderColor.withOpacity(isLocked ? 0.3 : 0.9)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _TeardropPinPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.isLocked != isLocked ||
        oldDelegate.isCompleted != isCompleted ||
        oldDelegate.trackType != trackType;
  }
}
