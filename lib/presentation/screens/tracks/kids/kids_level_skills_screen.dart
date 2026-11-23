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
import '../../../widgets/kids_clay/leo_mascot_widget.dart';
import 'kids_exercise_screen.dart';
import 'kids_matching_game_screen.dart';
import 'kids_phonics_video_screen.dart';
import 'kids_speaking_quest_screen.dart';
import 'letter_tracing_sketch_screen.dart';

/// Level Skills Hub (Screen 02)
/// Refactored 3D Claymorphic Hub featuring Hero Progress Ring with Leo,
/// 2x2 Grid of Tactile 3D Skill Cards, and full-width "PLAY NEXT" CTA.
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
    if (!_isSkillCompleted('listening')) {
      _openExercise('listening');
    } else if (!_isSkillCompleted('speaking')) {
      _openExercise('speaking');
    } else if (!_isSkillCompleted('writing')) {
      _openExercise('writing');
    } else {
      _openExercise('reading');
    }
  }

  @override
  Widget build(BuildContext context) {
    int completedCount = 0;
    for (final s in ['listening', 'speaking', 'writing', 'reading']) {
      if (_isSkillCompleted(s)) completedCount++;
    }
    final progressFraction = completedCount / 4.0;

    return KidsSkyScaffold(
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(KidsClayTheme.treasureGold),
              ),
            )
          : Column(
              children: [
                // 1. Top Header Bar (Back Button, Level Title, Total Stars Pill)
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
                      Column(
                        children: [
                          Text(
                            'Level ${widget.level.levelNumber}',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KidsClayTheme.speakingOrangeLip,
                            ),
                          ),
                          Text(
                            widget.level.title,
                            style: GoogleFonts.fredoka(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: KidsClayTheme.textCocoaDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: KidsClayTheme.cardWarmCream,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: KidsClayTheme.treasureGold, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Text('⭐', style: TextStyle(fontSize: 14)),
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

                // 2. Hero Banner: Leo Cheering beside Glowing Progress Ring
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ClayCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        LeoMascotWidget(
                          size: 76,
                          state: completedCount == 4
                              ? LeoMascotState.celebrate
                              : LeoMascotState.happy,
                          speechBubbleText: completedCount == 4
                              ? 'Level Mastered! 🌟'
                              : 'Let\'s finish Level ${widget.level.levelNumber}!',
                        ),
                        // Circular Level Progress Ring with Mini Treasure Chest
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: CircularProgressIndicator(
                                value: progressFraction,
                                strokeWidth: 7,
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  KidsClayTheme.actionGreen,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🎁', style: TextStyle(fontSize: 16)),
                                Text(
                                  '${(progressFraction * 100).toInt()}%',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 12,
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
                const SizedBox(height: 12),

                // 3. Warm Cream Sheet with 2x2 Grid of Colorful 3D Skill Cards
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: KidsClayTheme.cardWarmCream,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: GridView.count(
                            physics: const BouncingScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.15,
                            children: [
                              // 1. Listening (Sky Blue)
                              _buildSkillCard(
                                title: 'Listening',
                                subtitle: 'Hear & Learn',
                                emoji: '🎧',
                                color: KidsClayTheme.audioBlue,
                                isCompleted: _isSkillCompleted('listening'),
                                onTap: () => _openExercise('listening'),
                              ),
                              // 2. Speaking (Warm Orange)
                              _buildSkillCard(
                                title: 'Speaking',
                                subtitle: 'Tap & Say',
                                emoji: '🎙️',
                                color: KidsClayTheme.speakingOrange,
                                isCompleted: _isSkillCompleted('speaking'),
                                onTap: () => _openExercise('speaking'),
                              ),
                              // 3. Phonics & Tracing (Playful Purple)
                              _buildSkillCard(
                                title: 'Phonics',
                                subtitle: 'Trace & Write',
                                emoji: '✏️',
                                color: KidsClayTheme.phonicsPurple,
                                isCompleted: _isSkillCompleted('writing'),
                                onTap: () => _openExercise('writing'),
                              ),
                              // 4. Quiz (Fresh Green)
                              _buildSkillCard(
                                title: 'Quiz Quest',
                                subtitle: 'Win Stars',
                                emoji: '⭐',
                                color: KidsClayTheme.actionGreen,
                                isCompleted: _isSkillCompleted('reading'),
                                onTap: () => _openExercise('reading'),
                              ),
                            ],
                          ),
                        ),

                        // Quick Phonics TV / Games Button Row
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => KidsPhonicsVideoScreen(level: widget.level),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('📺', style: TextStyle(fontSize: 16)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Phonics TV',
                                          style: GoogleFonts.fredoka(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: KidsClayTheme.textCocoaDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => KidsMatchingGameScreen(level: widget.level),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('🃏', style: TextStyle(fontSize: 16)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Match Cards',
                                          style: GoogleFonts.fredoka(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: KidsClayTheme.textCocoaDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Bottom Primary CTA: Full-Width Chunky Green 3D "PLAY NEXT"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                  child: Clay3DButton.primary(
                    text: completedCount == 4 ? 'REVIEW LEVEL 🌟' : 'PLAY NEXT ▶',
                    width: double.infinity,
                    height: 56,
                    fontSize: 18,
                    onTap: _playNextIncompleteSkill,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSkillCard({
    required String title,
    required String subtitle,
    required String emoji,
    required Color color,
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
              color: Colors.black.withValues(alpha: 0.04),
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
                Text(emoji, style: const TextStyle(fontSize: 26)),
                if (isCompleted)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: KidsClayTheme.actionGreen,
                    size: 18,
                  )
                else
                  Icon(
                    Icons.play_circle_fill_rounded,
                    color: color,
                    size: 18,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: KidsClayTheme.textCocoaDark,
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
