import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/kids_clay_theme.dart';

/// Top HUD Bar for Kids screens:
/// Displays Back Button, Stars/Coins Pill, Daily Streak Flame Pill, and locked Parents Pill.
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
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Back Button (or Stars if back is hidden)
          if (showBackButton)
            GestureDetector(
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
              child: Image.asset(
                'assets/images/kids_clay/btn_back_purple_3d.png',
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => _buildCircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  color: KidsClayTheme.phonicsPurple,
                  lipColor: KidsClayTheme.phonicsPurpleLip,
                  onTap: () {
                    if (onBackTap != null) {
                      onBackTap!();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                ),
              ),
            )
          else
            const SizedBox(width: 44),

          // 2. Center Metrics (Stars Pill & Streak Pill)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Stars Pill (3D Asset)
              GestureDetector(
                onTap: onStarsTap,
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EC),
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB300).withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/kids_clay/stars_hud_pill_3d.png',
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Text('⭐', style: TextStyle(fontSize: 14)),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$stars',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.textCocoaDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Streak Flame Pill
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EC),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: const Color(0xFFFFAB91), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7043).withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/kids_clay/streak_hud_pill_3d.png',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text('🔥', style: TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$streakDays',
                      style: GoogleFonts.fredoka(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: KidsClayTheme.speakingOrangeLip,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // 3. Parents Gate Locked Pill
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: KidsClayTheme.phonicsPurple,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: KidsClayTheme.phonicsPurpleLip.withValues(alpha: 0.5),
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/kids_clay/parents_hud_pill_3d.png',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.lock_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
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

  Widget _buildCircleIconButton({
    required IconData icon,
    required Color color,
    required Color lipColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: lipColor.withValues(alpha: 0.4),
              blurRadius: 6,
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
