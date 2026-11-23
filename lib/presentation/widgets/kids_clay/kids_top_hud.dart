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
            _buildCircleIconButton(
              icon: Icons.arrow_back_rounded,
              color: KidsClayTheme.phonicsPurple,
              lipColor: KidsClayTheme.phonicsPurpleLip,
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

          // 2. Center Metrics (Stars Pill & Streak Pill)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Stars Pill
              GestureDetector(
                onTap: onStarsTap,
                child: _buildMetricPill(
                  emoji: '⭐',
                  value: '$stars',
                  surfaceColor: KidsClayTheme.cardWarmCream,
                  borderColor: KidsClayTheme.treasureGold,
                  textColor: KidsClayTheme.textCocoaDark,
                ),
              ),
              const SizedBox(width: 10),

              // Streak Flame Pill
              _buildMetricPill(
                emoji: '🔥',
                value: '$streakDays',
                surfaceColor: KidsClayTheme.cardWarmCream,
                borderColor: KidsClayTheme.speakingOrange,
                textColor: KidsClayTheme.speakingOrangeLip,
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: KidsClayTheme.phonicsPurple,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: KidsClayTheme.phonicsPurpleLip.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 14,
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

  Widget _buildMetricPill({
    required String emoji,
    required String value,
    required Color surfaceColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(width: 5),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
