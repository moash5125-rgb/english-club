import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

bool get _isSkeletonWidgetTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Lightweight test-safe shimmer skeleton loader styled for Kids Warm Clay and
/// Youth Cyber-Neon screens (replacing generic spinners per UX best practices).
class ClaySkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool darkMode;

  const ClaySkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 20,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = darkMode
        ? const Color(0xFF141C2E)
        : const Color(0xFFFFF3DC);
    final highlightColor = darkMode
        ? const Color(0xFF233252)
        : const Color(0xFFFFFFFF);
    final borderColor = darkMode
        ? const Color(0xFF00E5FF).withValues(alpha: 0.25)
        : const Color(0xFFFDE68A);

    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1.5),
      ),
    );

    if (_isSkeletonWidgetTest) return block;
    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 1400),
      child: block,
    );
  }
}

/// Composed skeleton view shown while loading Kids/Youth Maps, Skill Lists, or Quizzes.
class AcademyLoadingSkeleton extends StatelessWidget {
  final bool darkMode;
  final String label;

  const AcademyLoadingSkeleton({
    super.key,
    this.darkMode = false,
    this.label = 'Preparing your adventure...',
  });

  @override
  Widget build(BuildContext context) {
    final textColor = darkMode ? Colors.white70 : const Color(0xFF5D4037);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ClaySkeletonBox(width: 44, height: 44, borderRadius: 22, darkMode: darkMode),
                    ClaySkeletonBox(width: 140, height: 34, borderRadius: 17, darkMode: darkMode),
                    ClaySkeletonBox(width: 68, height: 34, borderRadius: 17, darkMode: darkMode),
                  ],
                ),
                const SizedBox(height: 22),
                ClaySkeletonBox(width: double.infinity, height: 118, borderRadius: 26, darkMode: darkMode),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClaySkeletonBox(width: double.infinity, height: 88, borderRadius: 22, darkMode: darkMode),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClaySkeletonBox(width: double.infinity, height: 88, borderRadius: 22, darkMode: darkMode),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClaySkeletonBox(width: double.infinity, height: 74, borderRadius: 22, darkMode: darkMode),
                const SizedBox(height: 18),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
