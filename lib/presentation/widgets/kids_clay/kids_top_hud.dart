import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../rewards/realistic_star_widgets.dart';

/// Sleek, high-mounted Procedural 3D Clay HUD Capsule Bar:
/// Features clean 2-tier layout on Island 1 so Back, Stars, Coins, Streak,
/// Journal shortcut, Resume pill, and Parents Gate never collide or clip.
class KidsTopHud extends StatelessWidget {
  final int stars;
  final int? coins;
  final int streakDays;
  final VoidCallback? onBackTap;
  final VoidCallback? onParentsTap;
  final VoidCallback? onStarsTap;
  final VoidCallback? onCoinsTap;
  final VoidCallback? onJournalTap;
  final String? resumeLabel;
  final VoidCallback? onResumeTap;
  final bool showBackButton;
  final bool showParentsButton;

  const KidsTopHud({
    super.key,
    this.stars = 0,
    this.coins,
    this.streakDays = 1,
    this.onBackTap,
    this.onParentsTap,
    this.onStarsTap,
    this.onCoinsTap,
    this.onJournalTap,
    this.resumeLabel,
    this.onResumeTap,
    this.showBackButton = true,
    this.showParentsButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10.0, 2.0, 10.0, 4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // 1. Compact Back Button
              if (showBackButton)
                _buildProcedural3DCircleButton(
                  icon: Icons.arrow_back_rounded,
                  color: const Color(0xFF0284C7),
                  lipColor: const Color(0xFF0369A1),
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
                const SizedBox(width: 36),

              const SizedBox(width: 6),

              // 2. Clean Balanced Metric Capsules (Stars | Coins | Streak)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: onStarsTap,
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8EC).withOpacity(0.94),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF784F17).withOpacity(0.14),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Realistic3DStar(size: 18),
                              const SizedBox(width: 4),
                              Text(
                                '$stars',
                                style: GoogleFonts.fredoka(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF5A3515),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (coins != null) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: onCoinsTap,
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8EC).withOpacity(0.94),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFFACC15), width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF784F17).withOpacity(0.14),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const GoldCoin3DBadge(size: 17),
                                const SizedBox(width: 4),
                                Text(
                                  '$coins',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8EC).withOpacity(0.94),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFFFAB91), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF784F17).withOpacity(0.14),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF5722), size: 16),
                            const SizedBox(width: 3),
                            Text(
                              '$streakDays',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB54D00),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // 3. Optional My Journal Button + Parents Gate
              if (onJournalTap != null) ...[
                _buildProcedural3DCircleButton(
                  icon: Icons.auto_stories_rounded,
                  color: const Color(0xFF8B5CF6),
                  lipColor: const Color(0xFF5B21B6),
                  onTap: onJournalTap!,
                ),
                const SizedBox(width: 6),
              ],

              if (showParentsButton)
                GestureDetector(
                  onTap: () {
                    try {
                      HapticFeedback.lightImpact();
                    } catch (_) {}
                    onParentsTap?.call();
                  },
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF38BDF8),
                          Color(0xFF0284C7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0284C7).withOpacity(0.30),
                          offset: const Offset(0, 2),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_rounded, color: Colors.white, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'Parents',
                          style: GoogleFonts.fredoka(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (onJournalTap == null)
                const SizedBox(width: 36),
            ],
          ),

          // 4. Uncluttered Second-Tier Resume Rocket Pill (never crushes top stats!)
          if (resumeLabel != null && onResumeTap != null)
            Padding(
              padding: const EdgeInsets.only(top: 5.0),
              child: GestureDetector(
                onTap: () {
                  try {
                    HapticFeedback.mediumImpact();
                  } catch (_) {}
                  onResumeTap!();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 1.6),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF15803D).withOpacity(0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Continue: $resumeLabel',
                          softWrap: true,
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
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
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.94),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: lipColor.withOpacity(0.45),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }
}
