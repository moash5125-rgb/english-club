import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/models/user_progress_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_card.dart';
import '../../../widgets/kids_clay/kids_sky_scaffold.dart';
import 'kids_exercise_screen.dart';
import 'kids_matching_game_screen.dart';
import 'kids_phonics_video_screen.dart';
import 'kids_speaking_quest_screen.dart';
import 'kids_word_monster_screen.dart';
import 'letter_tracing_sketch_screen.dart';

/// Level Skills Hub (Screen 01 Master Implementation)
/// Seamless 3D Claymorphic Level Hub featuring Curriculum Quests,
/// Embedded Level Games (Word Monster, Match Cards, TV, Tracing),
/// and zero cutouts or emojis.
class KidsLevelSkillsScreen extends ConsumerStatefulWidget {
  final LevelModel level;

  const KidsLevelSkillsScreen({
    super.key,
    required this.level,
  });

  @override
  ConsumerState<KidsLevelSkillsScreen> createState() => _KidsLevelSkillsScreenState();
}

class _KidsLevelSkillsScreenState extends ConsumerState<KidsLevelSkillsScreen> {
  List<UserProgressModel> _progressList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final session = ref.read(sessionProvider);
    final user = session.user;
    if (user != null) {
      final progressRepo = ref.read(progressRepositoryProvider);
      final list = await progressRepo.getLevelProgress(user.id, widget.level.id);
      if (mounted) {
        setState(() {
          _progressList = list;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isSkillCompleted(String skill) {
    return _progressList.any((p) =>
        p.skill.toLowerCase() == skill.toLowerCase() && p.completed);
  }

  void _openExercise(String skill) async {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    if (skill.toLowerCase() == 'writing') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LetterTracingSketchScreen(level: widget.level),
        ),
      );
      _loadProgress();
      return;
    }

    if (skill.toLowerCase() == 'speaking') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => KidsSpeakingQuestScreen(level: widget.level),
        ),
      );
      _loadProgress();
      return;
    }

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KidsExerciseScreen(
          level: widget.level,
          skill: skill,
        ),
      ),
    );

    if (completed == true) {
      _loadProgress();
    }
  }

  void _playNextIncompleteSkill() {
    const skillOrder = ['listening', 'speaking', 'writing', 'reading'];
    for (final skill in skillOrder) {
      if (!_isSkillCompleted(skill)) {
        _openExercise(skill);
        return;
      }
    }
    _openExercise('reading');
  }

  @override
  Widget build(BuildContext context) {
    int completedCount = 0;
    if (_isSkillCompleted('listening')) completedCount++;
    if (_isSkillCompleted('speaking')) completedCount++;
    if (_isSkillCompleted('writing')) completedCount++;
    if (_isSkillCompleted('reading')) completedCount++;

    final progressFraction = completedCount / 4.0;

    return KidsSkyScaffold(
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: KidsClayTheme.actionGreen),
            )
          : Column(
              children: [
                // 1. Top Navigation Bar (Level Title & Star Score)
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
                            color: const Color(0xFF9333EA),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6B21A8).withOpacity(0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            'Level ${widget.level.levelNumber}',
                            style: GoogleFonts.fredoka(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: KidsClayTheme.speakingOrangeLip,
                            ),
                          ),
                          Text(
                            widget.level.title,
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: KidsClayTheme.textCocoaDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8EC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF784F17).withOpacity(0.12),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '$completedCount/4',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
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

                // 2. Hero Level Progress Card (Clean 3D Design, Zero Emojis/Mascots in Header)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ClayCard(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Level ${widget.level.levelNumber} Quests',
                                style: GoogleFonts.fredoka(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: KidsClayTheme.textCocoaDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                completedCount == 4
                                    ? 'All Quests Mastered! 🎉'
                                    : 'Complete all 4 quests to unlock the treasure!',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Circular Progress Indicator with Chest Icon
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: CircularProgressIndicator(
                                value: progressFraction,
                                strokeWidth: 6.5,
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  KidsClayTheme.actionGreen,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.card_giftcard_rounded,
                                  color: Color(0xFFFFB300),
                                  size: 18,
                                ),
                                Text(
                                  '${(progressFraction * 100).toInt()}%',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: KidsClayTheme.textCocoaDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 3. Main Quests & Embedded Level Games Container
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: KidsClayTheme.cardWarmCream,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF784F17).withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2x2 Grid of Curriculum Quests
                        Expanded(
                          child: GridView.count(
                            physics: const BouncingScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.18,
                            children: [
                              // 1. Listening (Sky Blue)
                              _buildSkillCard(
                                title: 'Listening',
                                subtitle: 'Hear & Learn',
                                icon: Icons.headphones_rounded,
                                color: const Color(0xFF0284C7),
                                bgColor: const Color(0xFFE0F2FE),
                                isCompleted: _isSkillCompleted('listening'),
                                onTap: () => _openExercise('listening'),
                              ),
                              // 2. Speaking (Warm Orange)
                              _buildSkillCard(
                                title: 'Speaking',
                                subtitle: 'Tap & Say',
                                icon: Icons.mic_rounded,
                                color: const Color(0xFFEA580C),
                                bgColor: const Color(0xFFFFEDD5),
                                isCompleted: _isSkillCompleted('speaking'),
                                onTap: () => _openExercise('speaking'),
                              ),
                              // 3. Phonics & Tracing (Playful Purple)
                              _buildSkillCard(
                                title: 'Phonics',
                                subtitle: 'Trace & Write',
                                icon: Icons.create_rounded,
                                color: const Color(0xFF9333EA),
                                bgColor: const Color(0xFFF3E8FF),
                                isCompleted: _isSkillCompleted('writing'),
                                onTap: () => _openExercise('writing'),
                              ),
                              // 4. Quiz (Fresh Green)
                              _buildSkillCard(
                                title: 'Quiz Quest',
                                subtitle: 'Win Stars',
                                icon: Icons.auto_awesome_rounded,
                                color: const Color(0xFF16A34A),
                                bgColor: const Color(0xFFDCFCE7),
                                isCompleted: _isSkillCompleted('reading'),
                                onTap: () => _openExercise('reading'),
                              ),
                            ],
                          ),
                        ),

                        // Section Title: Level Games & Challenges
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0, bottom: 6.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.sports_esports_rounded,
                                color: Color(0xFF0284C7),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Level ${widget.level.levelNumber} Games & Challenges',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: KidsClayTheme.textCocoaDark,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Embedded Level Games Dock (Word Monster, Match Cards, TV, Tracing)
                        Row(
                          children: [
                            // Game 1: Word Monster
                            Expanded(
                              child: _buildMiniGamePill(
                                label: 'Monster',
                                icon: Icons.cruelty_free_rounded,
                                color: const Color(0xFF0284C7),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const KidsWordMonsterScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Game 2: Match Cards
                            Expanded(
                              child: _buildMiniGamePill(
                                label: 'Match',
                                icon: Icons.grid_view_rounded,
                                color: const Color(0xFF16A34A),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => KidsMatchingGameScreen(level: widget.level),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Game 3: Phonics TV
                            Expanded(
                              child: _buildMiniGamePill(
                                label: 'Watch TV',
                                icon: Icons.play_circle_rounded,
                                color: const Color(0xFF9333EA),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => KidsPhonicsVideoScreen(level: widget.level),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Game 4: Trace
                            Expanded(
                              child: _buildMiniGamePill(
                                label: 'Trace',
                                icon: Icons.gesture_rounded,
                                color: const Color(0xFFEA580C),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => LetterTracingSketchScreen(level: widget.level),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Bottom Primary CTA: Full-Width Spongy Green 3D "PLAY NEXT"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Clay3DButton.primary(
                    text: completedCount == 4 ? 'REVIEW LEVEL 🌟' : 'PLAY NEXT ▶',
                    width: double.infinity,
                    height: 54,
                    fontSize: 17,
                    onTap: _playNextIncompleteSkill,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMiniGamePill({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.fredoka(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: KidsClayTheme.textCocoaDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCompleted ? KidsClayTheme.actionGreen : const Color(0xFFE2E8F0),
            width: isCompleted ? 2.2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? KidsClayTheme.actionGreen.withOpacity(0.15)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (isCompleted)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: KidsClayTheme.actionGreen,
                    size: 20,
                  )
                else
                  Icon(
                    Icons.play_circle_fill_rounded,
                    color: color,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: KidsClayTheme.textCocoaDark,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // 3-Star Rating Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: isCompleted ? const Color(0xFFFFB300) : const Color(0xFFCBD5E1),
                ),
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: isCompleted ? const Color(0xFFFFB300) : const Color(0xFFCBD5E1),
                ),
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: isCompleted ? const Color(0xFFFFB300) : const Color(0xFFCBD5E1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
