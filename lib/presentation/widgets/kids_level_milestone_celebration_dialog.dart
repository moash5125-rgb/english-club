import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/offline_speech_service.dart';
import '../../core/widgets/tactile_press.dart';
import '../../data/models/level_model.dart';

class KidsLevelMilestoneCelebrationDialog extends StatefulWidget {
  final LevelModel level;
  final int nextLevelNumber;
  final int starsEarned;
  final VoidCallback onContinueToNextLevel;
  final VoidCallback onBackToMap;

  const KidsLevelMilestoneCelebrationDialog({
    super.key,
    required this.level,
    required this.nextLevelNumber,
    required this.starsEarned,
    required this.onContinueToNextLevel,
    required this.onBackToMap,
  });

  @override
  State<KidsLevelMilestoneCelebrationDialog> createState() =>
      _KidsLevelMilestoneCelebrationDialogState();
}

class _KidsLevelMilestoneCelebrationDialogState
    extends State<KidsLevelMilestoneCelebrationDialog>
    with TickerProviderStateMixin {
  late AnimationController _badgeController;
  late Animation<double> _badgeScale;

  late AnimationController _rotationController;
  late AnimationController _confettiController;
  final List<_ConfettiParticle> _particles = [];
  final OfflineSpeechService _speechService = OfflineSpeechService();

  @override
  void initState() {
    super.initState();

    // 1. Entrance Bounce Animation for Trophy Badge
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _badgeScale = CurvedAnimation(
      parent: _badgeController,
      curve: Curves.elasticOut,
    );
    _badgeController.forward();

    // 2. Halo Sunburst Glow Rotation
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // 3. Confetti Animation
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    final rnd = Random();
    const colors = [
      Color(0xFFFFD54F),
      Color(0xFFFF6D00),
      Color(0xFF00E676),
      Color(0xFF2979FF),
      Color(0xFFFF4081),
      Color(0xFFAA00FF),
    ];
    for (int i = 0; i < 50; i++) {
      _particles.add(
        _ConfettiParticle(
          x: rnd.nextDouble(),
          speedY: 0.2 + rnd.nextDouble() * 0.6,
          size: 6.0 + rnd.nextDouble() * 8.0,
          color: colors[rnd.nextInt(colors.length)],
          rotationSpeed: (rnd.nextDouble() - 0.5) * 8,
          wobbleFreq: 2.0 + rnd.nextDouble() * 4.0,
        ),
      );
    }

    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}

    // Kid-friendly voice celebration announcement
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        _speechService.speak(
          'Hooray! Congratulations! You completed Level ${widget.level.levelNumber}!',
          slow: false,
        );
      }
    });
  }

  @override
  void dispose() {
    _badgeController.dispose();
    _rotationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascotEmoji = widget.level.levelNumber == 1
        ? '🦁'
        : (widget.level.levelNumber == 2
            ? '🐱'
            : (widget.level.levelNumber == 3
                ? '🐝'
                : (widget.level.levelNumber == 4 ? '🐸' : '🦅')));

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // A. Animated Confetti Canvas Overlay
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _confettiController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ConfettiPainter(
                    particles: _particles,
                    progress: _confettiController.value,
                  ),
                );
              },
            ),
          ),

          // B. Main Claymorphic Card Container
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFFBEB),
                ],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: const Color(0xFFFFD54F),
                width: 3.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF9500).withOpacity(0.35),
                  blurRadius: 36,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.9),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Rotating Radiant Halo & 3D Gold Trophy
                SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Rotating Sunburst Glow
                      AnimatedBuilder(
                        animation: _rotationController,
                        builder: (context, _) {
                          return Transform.rotate(
                            angle: _rotationController.value * 2 * pi,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    const Color(0xFFFFE082).withOpacity(0.8),
                                    const Color(0xFFFFD54F).withOpacity(0.3),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.2, 0.65, 1.0],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Elastic Bouncing 3D Trophy Badge
                      ScaleTransition(
                        scale: _badgeScale,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFE082), Color(0xFFFF9100)],
                            ),
                            border: Border.all(color: Colors.white, width: 3.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6D00).withOpacity(0.4),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(
                                Icons.emoji_events_rounded,
                                size: 54,
                                color: Colors.white,
                              ),
                              Positioned(
                                bottom: 6,
                                right: 6,
                                child: Text(
                                  mascotEmoji,
                                  style: GoogleFonts.notoColorEmoji(fontSize: 22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. Celebratory Badges & Titles
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars_rounded, size: 18, color: Color(0xFFD97706)),
                      const SizedBox(width: 6),
                      Text(
                        'LEVEL ${widget.level.levelNumber} MASTERED! 🎉',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB45309),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Congratulations, Explorer! 🏆',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 6),

                Text(
                  'You mastered all skills in ${widget.level.title}!\nLevel ${widget.nextLevelNumber} is now unlocked!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Stars / Rewards Earned Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 22, color: Color(0xFFFFBA20)),
                      const SizedBox(width: 6),
                      Text(
                        '+${widget.starsEarned} Mastery Bonus Stars!',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 4. Primary Button: Next Level (if exists)
                if (widget.nextLevelNumber <= 5)
                  TactilePress(
                    onTap: () {
                      try {
                        HapticFeedback.mediumImpact();
                      } catch (_) {}
                      widget.onContinueToNextLevel();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withOpacity(0.38),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Explore Level ${widget.nextLevelNumber} 🚀',
                            style: GoogleFonts.fredoka(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // 5. Secondary Button: Return to Map
                TactilePress(
                  onTap: () {
                    try {
                      HapticFeedback.lightImpact();
                    } catch (_) {}
                    widget.onBackToMap();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        'Back to Island Map 🗺️',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double speedY;
  final double size;
  final Color color;
  final double rotationSpeed;
  final double wobbleFreq;

  const _ConfettiParticle({
    required this.x,
    required this.speedY,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    required this.wobbleFreq,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final y = ((progress * p.speedY * 1.5) % 1.0) * size.height;
      final wobble = sin((progress * 2 * pi * p.wobbleFreq) + (p.x * 10)) * 16.0;
      final x = (p.x * size.width) + wobble;

      paint.color = p.color.withOpacity(0.85);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.rotationSpeed * pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
