import 'package:flutter/material.dart';
import '../../../core/theme/kids_clay_theme.dart';

/// Animated Rocket Progress Bar featuring a rainbow gradient fill,
/// a flying rocket indicator that slides with progress, and a sparkling treasure chest.
class RocketProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final VoidCallback? onChestTap;

  const RocketProgressBar({
    super.key,
    required this.progress,
    this.height = 18.0,
    this.onChestTap,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final trackWidth = (availableWidth - 44).clamp(60.0, double.infinity);

        return SizedBox(
          height: height + 16,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              // 1. Background Groove
              Container(
                width: trackWidth,
                height: height,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(height / 2),
                  border: Border.all(
                    color: Colors.white,
                    width: 2.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(height / 2),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      widthFactor: clampedProgress,
                      heightFactor: 1.0,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              KidsClayTheme.speakingOrange,
                              KidsClayTheme.treasureGold,
                              KidsClayTheme.actionGreen,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Flying Mini-Rocket Indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                left: (clampedProgress * (trackWidth - 24)).clamp(0.0, trackWidth - 24),
                top: (height - 24) / 2 - 2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      '🚀',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),

              // 3. Sparkling Treasure Chest at the end
              Positioned(
                right: 0,
                top: (height - 32) / 2,
                child: GestureDetector(
                  onTap: onChestTap,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: KidsClayTheme.treasureGold,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: KidsClayTheme.treasureGoldLip.withValues(alpha: 0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        '🎁',
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
