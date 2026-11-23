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
    const pinWidth = 42.0;
    const pinHeight = 50.0;
    final themeColor = _getThemeColor();
    final isActive = widget.status == PinStatus.active;
    final isCompleted = widget.status == PinStatus.completed;
    final isLocked = widget.status == PinStatus.locked;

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
