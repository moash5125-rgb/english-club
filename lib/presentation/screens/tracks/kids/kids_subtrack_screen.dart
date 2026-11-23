import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/widgets/tactile_press.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/sponge_staggered_entrance.dart';
import '../../../widgets/leo_mascot_guide.dart';
import 'kids_map_screen.dart';

class KidsSubTrackScreen extends ConsumerStatefulWidget {
  const KidsSubTrackScreen({super.key});

  @override
  ConsumerState<KidsSubTrackScreen> createState() => _KidsSubTrackScreenState();
}

class _KidsSubTrackScreenState extends ConsumerState<KidsSubTrackScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  bool _showLeoGuide = true;

  void _navigateToMap() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const KidsMapScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 120;
    final totalTrophies = user?.trophies ?? 45;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FD),
      body: Stack(
        children: [
          // 1. Cheerful Light Background with Animated Floating Butterflies & Sparkles
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFE9F3FE),
                    Color(0xFFF7FAFD),
                    Color(0xFFFFFFFF),
                  ],
                ),
              ),
            ),
          ),

          // Gentle Animated Butterflies & Sparkles Canvas
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ButterfliesAndSparklesPainter(
                    progress: _animController.value,
                  ),
                );
              },
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                // Top Navigation Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Clay Back Button
                      InkWell(
                        onTap: () {
                          try {
                            HapticFeedback.lightImpact();
                          } catch (_) {}
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF3B82F6).withOpacity(0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.9),
                                blurRadius: 4,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),

                      // Title Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFBA20).withOpacity(0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          border: Border.all(
                            color: const Color(0xFFFFE082),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: Color(0xFFFF9800),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'KIDS KINGDOM 🌟',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: const Color(0xFFE65100),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Stars & Trophies Pill
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 17, color: Color(0xFFFFBA20)),
                                const SizedBox(width: 4),
                                Text(
                                  '$totalStars',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.emoji_events_rounded,
                                    size: 16, color: Color(0xFFFF9500)),
                                const SizedBox(width: 3),
                                Text(
                                  '$totalTrophies',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Scrollable Body
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Subtitle Banner
                        Text(
                          'Choose Your Learning Track',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Start your phonics adventure and explore the magic islands',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // =====================================================
                        // 1. HERO CLAY CARD: EARLY LEARNERS (Sponge Cascade 0)
                        // =====================================================
                        SpongeStaggeredEntrance(
                          index: 0,
                          direction: AxisDirection.down,
                          child: LeoPulseHighlight(
                            isHighlightActive: _showLeoGuide,
                            child: TactilePress(
                              onTap: () {
                                try {
                                  HapticFeedback.selectionClick();
                                } catch (_) {}
                                if (_showLeoGuide) {
                                  setState(() => _showLeoGuide = false);
                                }
                                _navigateToMap();
                              },
                            child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF3B82F6).withOpacity(0.12),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 8),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.95),
                                  blurRadius: 6,
                                  offset: const Offset(0, -3),
                                ),
                              ],
                              border: Border.all(
                                color: const Color(0xFFFFD54F),
                                width: 2.2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Hero Image Container
                                  Stack(
                                    children: [
                                      Container(
                                        height: 185,
                                        width: double.infinity,
                                        decoration: const BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage('assets/phonics/unit_1.jpg'),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      // Top Badges
                                      Positioned(
                                        top: 12,
                                        left: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.95),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.12),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text('🏝️ ', style: TextStyle(fontSize: 12)),
                                              Text(
                                                'Phonics Island',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFFE65100),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Level 1 Indicator
                                      Positioned(
                                        top: 12,
                                        right: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 11, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0F172A).withOpacity(0.85),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.place_rounded,
                                                  size: 13, color: Color(0xFF34D399)),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Level 1 • Ready',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF34D399),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Card Content Details
                                  Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Early Learners',
                                                    style: GoogleFonts.fredoka(
                                                      fontSize: 24,
                                                      fontWeight: FontWeight.w700,
                                                      color: const Color(0xFFE65100),
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                  Text(
                                                    'The Alphabet Adventure (A–Z)',
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,
                                                      color: const Color(0xFF64748B),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFFFFB800),
                                                    Color(0xFFFF8F00),
                                                  ],
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFFFF9500).withOpacity(0.35),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(
                                                Icons.play_arrow_rounded,
                                                size: 28,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),

                                        // Feature Badges Strip (Responsive Wrap to prevent overflow)
                                        Row(
                                          children: [
                                            _buildBadge(Icons.auto_stories_rounded, '8 Units', const Color(0xFF059669)),
                                            const SizedBox(width: 8),
                                            _buildBadge(Icons.spellcheck_rounded, '26 Letters', const Color(0xFFD946EF)),
                                            const SizedBox(width: 8),
                                            _buildBadge(Icons.draw_rounded, 'Tracing & Games', const Color(0xFF0284C7)),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        // Claymorphism Call-To-Action Button
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFFB800),
                                                Color(0xFFFF9500),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(18),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFF9500).withOpacity(0.4),
                                                blurRadius: 10,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.explore_rounded,
                                                  size: 20, color: Colors.white),
                                              const SizedBox(width: 8),
                                              Text(
                                                'ENTER PHONICS ISLAND 🌴',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  letterSpacing: 0.8,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                        const SizedBox(height: 18),

                        // =====================================================
                        // 2. SECONDARY CARD: JUNIOR EXPLORERS (Sponge Cascade 1)
                        // =====================================================
                        SpongeStaggeredEntrance(
                          index: 1,
                          direction: AxisDirection.down,
                          child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.rocket_launch_rounded,
                                  size: 24,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row with Flexible components to guarantee NO overflow
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          'Junior Explorers',
                                          style: GoogleFonts.fredoka(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF475569),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'COMING SOON',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Reading Fluency & Grammar Cove',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.lock_rounded, size: 20, color: Color(0xFFCBD5E1)),
                            ],
                          ),
                        ),
                      ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Leo Mascot Guide Overlay
          if (_showLeoGuide)
            Positioned(
              bottom: 24,
              right: 14,
              child: LeoMascotOverlay(
                message: "Welcome Explorer! ✨ Tap Early Learners (Ages 3-6) to open the magic island!",
                actionLabel: "Let's Go! 🚀",
                onDismiss: () => setState(() => _showLeoGuide = false),
                onAction: () {
                  setState(() => _showLeoGuide = false);
                  _navigateToMap();
                },
              ),
            )
          else
            Positioned(
              bottom: 24,
              right: 18,
              child: LeoBuddyButton(
                onTap: () {
                  setState(() => _showLeoGuide = true);
                },
                hasUnread: false,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.fredoka(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cheerful painter for gentle floating pastel butterflies & soft twinkling sparkles
class _ButterfliesAndSparklesPainter extends CustomPainter {
  final double progress;

  _ButterfliesAndSparklesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final butterflyPaint = Paint()..style = PaintingStyle.fill;
    final sparklePaint = Paint()..style = PaintingStyle.fill;

    // 4 Floating butterflies in pastel colors
    final butterflies = [
      {'color': const Color(0xFFFF80AB), 'baseX': 0.15, 'baseY': 0.25, 'speed': 1.0, 'scale': 1.2},
      {'color': const Color(0xFF80D8FF), 'baseX': 0.82, 'baseY': 0.38, 'speed': 0.8, 'scale': 1.0},
      {'color': const Color(0xFFFFD54F), 'baseX': 0.28, 'baseY': 0.72, 'speed': 1.1, 'scale': 0.9},
      {'color': const Color(0xFFB388FF), 'baseX': 0.75, 'baseY': 0.80, 'speed': 0.7, 'scale': 1.1},
    ];

    for (final b in butterflies) {
      final color = b['color'] as Color;
      final bx = b['baseX'] as double;
      final by = b['baseY'] as double;
      final speed = b['speed'] as double;
      final scale = b['scale'] as double;

      final t = (progress * speed) % 1.0;
      final x = (bx * size.width) + sin(t * 2 * pi) * 22;
      final y = (by * size.height) + cos(t * 2 * pi) * 16;
      final flap = sin(t * 12 * pi).abs();

      butterflyPaint.color = color.withOpacity(0.40);
      _drawButterfly(canvas, Offset(x, y), flap, scale, butterflyPaint);
    }

    // Gentle sparkles
    final sparkles = [
      Offset(size.width * 0.10, size.height * 0.45),
      Offset(size.width * 0.90, size.height * 0.20),
      Offset(size.width * 0.50, size.height * 0.15),
      Offset(size.width * 0.85, size.height * 0.65),
      Offset(size.width * 0.20, size.height * 0.85),
    ];

    for (int i = 0; i < sparkles.length; i++) {
      final pos = sparkles[i];
      final phase = sin((progress * 2 * pi) + (i * 1.3));
      final alpha = (0.2 + 0.3 * (phase + 1) / 2).clamp(0.0, 1.0);
      sparklePaint.color = const Color(0xFFFFBA20).withOpacity(alpha);
      canvas.drawCircle(pos, 2.5 + alpha * 1.5, sparklePaint);
    }
  }

  void _drawButterfly(Canvas canvas, Offset center, double flap, double scale, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Left wing
    final leftWing = Path();
    leftWing.moveTo(0, 0);
    leftWing.cubicTo(-8 * flap, -12, -16 * flap, -4, -6 * flap, 6);
    leftWing.close();
    canvas.drawPath(leftWing, paint);

    // Right wing
    final rightWing = Path();
    rightWing.moveTo(0, 0);
    rightWing.cubicTo(8 * flap, -12, 16 * flap, -4, 6 * flap, 6);
    rightWing.close();
    canvas.drawPath(rightWing, paint);

    // Body
    final bodyPaint = Paint()..color = paint.color.withOpacity(0.6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 2.5, height: 10),
      bodyPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ButterfliesAndSparklesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
