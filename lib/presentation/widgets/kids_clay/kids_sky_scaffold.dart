import 'package:flutter/material.dart';
import '../../../core/theme/kids_clay_theme.dart';

/// Performance-optimized Joyful Kids Scaffold featuring animated drifting clouds,
/// soft rolling green hills wrapped in RepaintBoundary, and responsive safe layout.
class KidsSkyScaffold extends StatefulWidget {
  final Widget body;
  final Widget? topHud;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool showRollingHills;
  final bool showClouds;
  final Color? backgroundColor;

  const KidsSkyScaffold({
    super.key,
    required this.body,
    this.topHud,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.showRollingHills = true,
    this.showClouds = true,
    this.backgroundColor,
  });

  @override
  State<KidsSkyScaffold> createState() => _KidsSkyScaffoldState();
}

class _KidsSkyScaffoldState extends State<KidsSkyScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cloudController;

  @override
  void initState() {
    super.initState();
    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _cloudController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor ?? KidsClayTheme.skyMid,
      bottomNavigationBar: widget.bottomNavigationBar,
      floatingActionButton: widget.floatingActionButton,
      body: Stack(
        children: [
          // 1. Sky Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: widget.backgroundColor != null
                    ? null
                    : KidsClayTheme.skyGradient,
                color: widget.backgroundColor,
              ),
            ),
          ),

          // 2. Animated Drifting Clouds (RepaintBoundary for 60fps)
          if (widget.showClouds)
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _cloudController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _DriftingCloudsPainter(
                        progress: _cloudController.value,
                      ),
                    );
                  },
                ),
              ),
            ),

          // 3. Rolling Green Hills at Bottom (RepaintBoundary)
          if (widget.showRollingHills)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 140,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RollingHillsPainter(),
                ),
              ),
            ),

          // 4. Foreground Content + Top HUD
          SafeArea(
            child: Column(
              children: [
                if (widget.topHud != null) widget.topHud!,
                Expanded(child: widget.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for soft, puffy cartoon clouds drifting horizontally
class _DriftingCloudsPainter extends CustomPainter {
  final double progress;

  _DriftingCloudsPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = const Color(0xFFB3E5FC).withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    // Cloud 1 (Top high)
    final double x1 = ((progress * size.width * 1.2) % (size.width + 180)) - 90;
    _drawCloud(canvas, Offset(x1, size.height * 0.08), 44, cloudPaint, shadowPaint);

    // Cloud 2 (Mid-left slower)
    final double x2 = (((progress * 0.7 + 0.5) * size.width * 1.2) % (size.width + 200)) - 100;
    _drawCloud(canvas, Offset(x2, size.height * 0.18), 36, cloudPaint, shadowPaint);

    // Cloud 3 (Mid-right higher)
    final double x3 = (((progress * 0.85 + 0.25) * size.width * 1.2) % (size.width + 220)) - 110;
    _drawCloud(canvas, Offset(x3, size.height * 0.28), 40, cloudPaint, shadowPaint);
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint, Paint shadow) {
    // Subtle shadow underneath
    canvas.drawCircle(center.translate(0, 4), radius * 0.9, shadow);
    canvas.drawCircle(center.translate(-radius * 0.7, 4), radius * 0.65, shadow);
    canvas.drawCircle(center.translate(radius * 0.7, 4), radius * 0.65, shadow);

    // Cloud body
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center.translate(-radius * 0.7, 2), radius * 0.7, paint);
    canvas.drawCircle(center.translate(radius * 0.7, 2), radius * 0.7, paint);
    canvas.drawCircle(center.translate(-radius * 1.2, 8), radius * 0.45, paint);
    canvas.drawCircle(center.translate(radius * 1.2, 8), radius * 0.45, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, 8), width: radius * 2.5, height: radius * 0.8),
        Radius.circular(radius * 0.4),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DriftingCloudsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Custom painter for layered, soft rolling hills at the bottom of the screen
class _RollingHillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Back Hill (Darker Emerald Green)
    final backHillPaint = Paint()
      ..color = KidsClayTheme.hillsShadowGreen.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final backPath = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.15,
        size.width * 0.7,
        size.height * 0.4,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.5,
        size.width,
        size.height * 0.35,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backHillPaint);

    // Mid Hill (Lush Green)
    final midHillPaint = Paint()
      ..color = KidsClayTheme.hillsGreen
      ..style = PaintingStyle.fill;

    final midPath = Path()
      ..moveTo(0, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.35,
        size.width * 0.55,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.75,
        size.width,
        size.height * 0.55,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(midPath, midHillPaint);

    // Front Hill (Light Vibrant Green with top highlight)
    final frontHillPaint = Paint()
      ..color = KidsClayTheme.hillsLightGreen
      ..style = PaintingStyle.fill;

    final frontPath = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.5,
        size.width * 0.8,
        size.height * 0.7,
      )
      ..quadraticBezierTo(
        size.width * 0.92,
        size.height * 0.75,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontHillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
