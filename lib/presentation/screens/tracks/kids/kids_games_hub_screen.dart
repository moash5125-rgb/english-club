import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import '../../../widgets/kids_clay/leo_mascot_widget.dart';
import 'kids_bubble_pop_screen.dart';
import 'kids_coloring_game_screen.dart';
import 'kids_matching_game_screen.dart';
import 'kids_phonics_video_screen.dart';
import 'kids_storybook_screen.dart';
import 'kids_word_monster_screen.dart';
import 'letter_tracing_sketch_screen.dart';

/// Kids Arcade / Games Hub (Screen 05)
/// Joyful 2-column tactile 3D Game Grid uniting all 6 interactive games!
class KidsGamesHubScreen extends ConsumerWidget {
  const KidsGamesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 120;

    const defaultLevel = LevelModel(
      id: 'kids_lvl_1',
      track: 'kids',
      levelNumber: 1,
      title: 'Phonics Jungle',
      mapX: 0.5,
      mapY: 0.8,
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    );

    return KidsSkyScaffold(
      body: Column(
        children: [
          // 1. Top Header Bar (Back Button, "Kids Arcade", Stars Pill)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: KidsClayTheme.textCocoaDark,
                      size: 22,
                    ),
                  ),
                ),
                Text(
                  'Kids Arcade 🎮',
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: KidsClayTheme.textCocoaDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: KidsClayTheme.cardWarmCream,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: KidsClayTheme.treasureGold, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 15)),
                      const SizedBox(width: 4),
                      Text(
                        '$totalStars',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.textCocoaDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // 2. Mascot Header Banner: Leo with "Pick a Game!"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const LeoMascotWidget(
                  size: 64,
                  state: LeoMascotState.happy,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFED7AA), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Text('🕹️', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(
                          'Pick an Adventure Game! ✨',
                          style: GoogleFonts.fredoka(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3. 2-Column Tactile 3D Game Grid (All 6 Games)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: KidsClayTheme.cardWarmCream,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
              ),
              child: GridView.count(
                physics: const BouncingScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [
                  // Game 1: Letter Tracing
                  _buildArcadeCard(
                    context: context,
                    title: 'Letter Tracing',
                    subtitle: 'Rainbow Path',
                    emoji: '✏️',
                    accentColor: const Color(0xFFEC4899),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LetterTracingSketchScreen(level: defaultLevel),
                        ),
                      );
                    },
                  ),
                  // Game 2: Coloring Studio
                  _buildArcadeCard(
                    context: context,
                    title: 'Color & Paint',
                    subtitle: 'Talking Art Studio',
                    emoji: '🎨',
                    accentColor: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsColoringGameScreen(),
                        ),
                      );
                    },
                  ),
                  // Game 3: Match Cards
                  _buildArcadeCard(
                    context: context,
                    title: 'Match Cards',
                    subtitle: 'Talking Memory',
                    emoji: '🃏',
                    accentColor: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsMatchingGameScreen(),
                        ),
                      );
                    },
                  ),
                  // Game 4: Phonics TV
                  _buildArcadeCard(
                    context: context,
                    title: 'Phonics TV',
                    subtitle: 'Fun Animated Clips',
                    emoji: '📺',
                    accentColor: const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsPhonicsVideoScreen(level: defaultLevel),
                        ),
                      );
                    },
                  ),
                  // Game 5: Word Monster
                  _buildArcadeCard(
                    context: context,
                    title: 'Word Monster',
                    subtitle: 'Feed the Monster',
                    emoji: '👾',
                    accentColor: const Color(0xFF0EA5E9),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsWordMonsterScreen(),
                        ),
                      );
                    },
                  ),
                  // Game 6: Bubble Pop
                  _buildArcadeCard(
                    context: context,
                    title: 'Bubble Pop',
                    subtitle: 'Sound Bubbles',
                    emoji: '🫧',
                    accentColor: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsBubblePopScreen(),
                        ),
                      );
                    },
                  ),
                  // Game 7: Storybook Adventure
                  _buildArcadeCard(
                    context: context,
                    title: 'Storybook',
                    subtitle: 'Magic Tales',
                    emoji: '📚',
                    accentColor: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const KidsStorybookScreen(level: defaultLevel),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildArcadeCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String emoji,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.4),
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: KidsClayTheme.textCocoaDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
