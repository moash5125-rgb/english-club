import 'package:flutter/material.dart';
import '../rewards/realistic_treasure_chest.dart';

/// Animated Rocket Progress Bar matching Image 3:
/// Striped rainbow candy progress fill inside a cushioned cream-white groove,
/// a flying red-gold 3D rocket indicator, and a glowing golden treasure chest.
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
    final clampedProgress = progress.clamp(0.08, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final trackWidth = (availableWidth - 42).clamp(60.0, double.infinity);

        return SizedBox(
          height: height + 20,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              // 1. Puffy Cream Groove Track
              Container(
                width: trackWidth,
                height: height,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E8),
                  borderRadius: BorderRadius.circular(height / 2),
                  border: Border.all(color: Colors.white, width: 2.4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF8BB8D8),
                      offset: Offset(0, 3),
                      blurRadius: 0,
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
                              Color(0xFFFF595E),
                              Color(0xFFFF924C),
                              Color(0xFFFFCA3A),
                              Color(0xFF8AC926),
                              Color(0xFF1982C4),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 2,
                              left: 4,
                              right: 4,
                              height: 4,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.45),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Flying Rocket Indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                left: (clampedProgress * (trackWidth - 26)).clamp(0.0, trackWidth - 26),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFFFD54F), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0284C7).withOpacity(0.28),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🚀', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),

              // 3. Glowing Golden Treasure Chest Goal
              Positioned(
                right: 0,
                child: GestureDetector(
                  onTap: onChestTap,
                  child: RealisticTreasureChest(
                    tier: ChestTier.gold,
                    size: 38,
                    isReadyToOpen: progress >= 0.85,
                    isOpen: progress >= 1.0,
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
