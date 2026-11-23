import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';


/// Clean, game-grade Procedural 3D Clay HUD Bar:
/// Features Back Button, Stars Pill, Daily Streak Flame Pill, and Parents Gate Pill.
/// 100% vector & procedural shaders with ZERO cutouts, ZERO emojis, and ZERO lion circles.
class KidsTopHud extends StatelessWidget {
  final int stars;
  final int streakDays;
  final VoidCallback? onBackTap;
  final VoidCallback? onParentsTap;
  final VoidCallback? onStarsTap;
  final bool showBackButton;
  final bool showParentsButton;

  const KidsTopHud({
    super.key,
    this.stars = 0,
    this.streakDays = 1,
    this.onBackTap,
    this.onParentsTap,
    this.onStarsTap,
    this.showBackButton = true,
    this.showParentsButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Procedural 3D Clay Back Button
          if (showBackButton)
            _buildProcedural3DCircleButton(
              icon: Icons.arrow_back_rounded,
              color: const Color(0xFF9333EA),
              lipColor: const Color(0xFF6B21A8),
              onTap: () {
                try {
                  HapticFeedback.lightImpact();
                } catch (_) {}
                if (onBackTap != null) {
                  onBackTap!();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            )
          else
            const SizedBox(width: 44),

          // 2. Center Metrics: Procedural Stars & Streak Pills
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Stars Pill
              GestureDetector(
                onTap: onStarsTap,
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF784F17).withOpacity(0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                      const BoxShadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB300),
                        size: 20,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$stars',
                        style: GoogleFonts.fredoka(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF5A3515),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Streak Flame Pill
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFAB91), width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF784F17).withOpacity(0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                    const BoxShadow(
                      color: Colors.white,
                      blurRadius: 0,
                      offset: Offset(0, -1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFFF5722),
                      size: 20,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$streakDays',
                      style: GoogleFonts.fredoka(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB54D00),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // 3. Procedural 3D Clay Parents Lock Pill
          if (showParentsButton)
            GestureDetector(
              onTap: () {
                try {
                  HapticFeedback.lightImpact();
                } catch (_) {}
                onParentsTap?.call();
              },
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFA855F7),
                      Color(0xFF9333EA),
                      Color(0xFF7E22CE),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.8),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF581C87).withOpacity(0.4),
                      offset: const Offset(0, 3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Parents',
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildProcedural3DCircleButton({
    required IconData icon,
    required Color color,
    required Color lipColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: lipColor.withOpacity(0.5),
              blurRadius: 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
