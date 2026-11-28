import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import '../../../widgets/kids_clay/unit_picker_sheet.dart';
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
  final LevelModel? level;

  const KidsGamesHubScreen({super.key, this.level});

  int _activeUnitForLevel(int lvlNum) {
    for (int u = 1; u <= 8; u++) {
      if (!KidsStateManager.instance.isUnitCompleted(lvlNum, u)) return u;
    }
    return 8;
  }

  Future<void> _launchPickedUnitGame({
    required BuildContext context,
    required LevelModel activeLevel,
    required List<KidsUnitSpec> units,
    required int activeUnitNum,
    required bool isAdmin,
    required String gameTitle,
    required String gameEmoji,
    required Color accentColor,
    required Widget Function(KidsUnitSpec unit) builder,
  }) async {
    final picked = await UnitPickerSheet.show(
      context: context,
      levelNumber: activeLevel.levelNumber,
      gameTitle: gameTitle,
      gameEmoji: gameEmoji,
      accentColor: accentColor,
      units: units,
      activeUnitNumber: activeUnitNum,
      isAdmin: isAdmin,
    );
    if (picked == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => builder(picked)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 120;
    final isAdmin = session.isAdmin || (user?.role == 'admin');
    final lvlNum = (level?.levelNumber ?? user?.currentKidsLevel ?? 1).clamp(1, 5);
    final activeLevel = level ??
        LevelModel(
          id: 'kids_lvl_$lvlNum',
          track: 'kids',
          levelNumber: lvlNum,
          title: 'Level $lvlNum',
          mapX: 0.5,
          mapY: 0.8,
          createdAt: '2026-01-01',
          updatedAt: '2026-01-01',
        );
    final units = KidsUnitsCatalog.getUnitsForLevel(lvlNum);
    final activeUnitNum = _activeUnitForLevel(lvlNum);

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

          // 2. Cushioned Header Banner: "Pick an Adventure Game!"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ClayPillowCard(
              borderRadius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              glowMode: ClayPillowGlow.gold,
              showInnerNest: false,
              child: Row(
                children: [
                  const Icon(
                    Icons.sports_esports_rounded,
                    color: Color(0xFFEA580C),
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Pick an Adventure Game! ✨',
                    style: GoogleFonts.fredoka(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9A3412),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. 2-Column Tactile 3D Cushioned Cream Game Grid (All 6 Games)
          Expanded(
            child: ClayCreamBoard(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              padding: const EdgeInsets.all(14.0),
              borderRadius: 30,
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
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Letter Tracing',
                      gameEmoji: '✏️',
                      accentColor: const Color(0xFFEC4899),
                      builder: (u) => LetterTracingSketchScreen(
                        level: activeLevel,
                        unit: u,
                        unitTitle: 'Unit ${u.unitNumber} • Trace',
                      ),
                    ),
                  ),
                  // Game 2: Coloring Studio
                  _buildArcadeCard(
                    context: context,
                    title: 'Color & Paint',
                    subtitle: 'Talking Art Studio',
                    emoji: '🎨',
                    accentColor: const Color(0xFF10B981),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Color & Paint',
                      gameEmoji: '🎨',
                      accentColor: const Color(0xFF10B981),
                      builder: (u) => KidsColoringGameScreen(
                        level: activeLevel,
                        unit: u,
                      ),
                    ),
                  ),
                  // Game 3: Match Cards
                  _buildArcadeCard(
                    context: context,
                    title: 'Match Cards',
                    subtitle: 'Talking Memory',
                    emoji: '🃏',
                    accentColor: const Color(0xFFF59E0B),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Match Cards',
                      gameEmoji: '🃏',
                      accentColor: const Color(0xFFF59E0B),
                      builder: (u) => KidsMatchingGameScreen(
                        level: activeLevel,
                        unit: u,
                        singleRoundMode: true,
                      ),
                    ),
                  ),
                  // Game 4: Phonics TV
                  _buildArcadeCard(
                    context: context,
                    title: 'Phonics TV',
                    subtitle: 'Fun Animated Clips',
                    emoji: '📺',
                    accentColor: const Color(0xFF6366F1),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Phonics TV',
                      gameEmoji: '📺',
                      accentColor: const Color(0xFF6366F1),
                      builder: (u) => KidsPhonicsVideoScreen(
                        level: activeLevel,
                        unit: u,
                      ),
                    ),
                  ),
                  // Game 5: Word Buddy
                  _buildArcadeCard(
                    context: context,
                    title: 'Word Buddy',
                    subtitle: 'Buddy Letter Puzzle',
                    emoji: '🦊',
                    accentColor: const Color(0xFF0EA5E9),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Word Buddy',
                      gameEmoji: '🦊',
                      accentColor: const Color(0xFF0EA5E9),
                      builder: (u) => KidsWordMonsterScreen(
                        level: activeLevel,
                        unit: u,
                        customPuzzles: u.wordFoxPuzzles,
                        unitTitle: 'Unit ${u.unitNumber}: ${u.title}',
                      ),
                    ),
                  ),
                  // Game 6: Bubble Pop
                  _buildArcadeCard(
                    context: context,
                    title: 'Bubble Pop',
                    subtitle: 'Sound Bubbles',
                    emoji: '🫧',
                    accentColor: const Color(0xFF8B5CF6),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Bubble Pop',
                      gameEmoji: '🫧',
                      accentColor: const Color(0xFF8B5CF6),
                      builder: (u) => KidsBubblePopScreen(
                        level: activeLevel,
                        unit: u,
                        customChallenges: u.bubbleChallenges,
                        unitTitle: 'Unit ${u.unitNumber}: ${u.title}',
                      ),
                    ),
                  ),
                  // Game 7: Storybook Adventure
                  _buildArcadeCard(
                    context: context,
                    title: 'Storybook',
                    subtitle: 'Magic Tales',
                    emoji: '📚',
                    accentColor: const Color(0xFF10B981),
                    onTap: () => _launchPickedUnitGame(
                      context: context,
                      activeLevel: activeLevel,
                      units: units,
                      activeUnitNum: activeUnitNum,
                      isAdmin: isAdmin,
                      gameTitle: 'Storybook',
                      gameEmoji: '📚',
                      accentColor: const Color(0xFF10B981),
                      builder: (u) => KidsStorybookScreen(
                        level: activeLevel,
                        unit: u,
                      ),
                    ),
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
    return ClayPillowCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(12),
      glowMode: ClayPillowGlow.none,
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.18),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: KidsClayTheme.textCocoaDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
