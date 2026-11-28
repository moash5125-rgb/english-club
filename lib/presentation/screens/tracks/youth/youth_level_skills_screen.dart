import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_themes.dart';
import '../../../../data/models/level_model.dart';
import '../../../../data/models/user_progress_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_skeleton_loader.dart';
import 'youth_exercise_screen.dart';

class YouthLevelSkillsScreen extends ConsumerStatefulWidget {
  final LevelModel level;

  const YouthLevelSkillsScreen({
    super.key,
    required this.level,
  });

  @override
  ConsumerState<YouthLevelSkillsScreen> createState() => _YouthLevelSkillsScreenState();
}

class _YouthLevelSkillsScreenState extends ConsumerState<YouthLevelSkillsScreen> {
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

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => YouthExerciseScreen(
          level: widget.level,
          skill: skill,
        ),
      ),
    );

    if (completed == true) {
      _loadProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 0;
    final streakDays = user?.streak ?? 5;

    final completedCount = ['listening', 'speaking', 'reading', 'writing']
        .where((s) => _isSkillCompleted(s))
        .length;

    return Scaffold(
      backgroundColor: YouthNeonColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF141C2E),
              Color(0xFF0F1524),
              Color(0xFF0E131E),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cyber HUD Top Bar (Back, Level indicator, Streak & Stars)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: const Color(0xFF1B1F2B),
                          border: Border.all(
                            color: YouthNeonColors.primary.withOpacity(0.5),
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: YouthNeonColors.primary,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        // Streak Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B1F2B),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: YouthNeonColors.secondary.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, size: 15, color: YouthNeonColors.secondary),
                              const SizedBox(width: 4),
                              Text(
                                '$streakDays DAYS',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: YouthNeonColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Stars Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B1F2B),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: YouthNeonColors.primary.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 15, color: YouthNeonColors.primary),
                              const SizedBox(width: 4),
                              Text(
                                '$totalStars',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: YouthNeonColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 2. Cyber Level Header & Lore
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEVEL 0${widget.level.levelNumber} // GRID PROTOCOL',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: YouthNeonColors.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.level.title.toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xFF1B1F2B),
                        border: Border.all(color: YouthNeonColors.primary.withOpacity(0.5)),
                      ),
                      child: const Center(
                        child: Icon(Icons.terminal_rounded, size: 24, color: YouthNeonColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3. Module Mastery Status & Progress
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171B27).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PHONETIC PROTOCOL SYNC',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              letterSpacing: 0.8,
                              color: Colors.white60,
                            ),
                          ),
                          Text(
                            '$completedCount / 4 MODULES MASTERED',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: completedCount == 4
                                  ? YouthNeonColors.primary
                                  : YouthNeonColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: completedCount / 4.0,
                          minHeight: 6,
                          backgroundColor: const Color(0xFF252A36),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            completedCount == 4
                                ? YouthNeonColors.primary
                                : YouthNeonColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 4. 2x2 Cyber HUD Module Cards
                Expanded(
                  child: _isLoading
                      ? GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.98,
                          children: List.generate(
                            4,
                            (_) => const ClaySkeletonBox(
                              width: double.infinity,
                              height: 150,
                              borderRadius: 22,
                              darkMode: true,
                            ),
                          ),
                        )
                      : GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.98,
                          children: [
                            _buildModuleCard(
                              title: 'Listening',
                              subtitle: 'AUDIO RECEPTOR',
                              desc: 'Cadence Analysis',
                              skillKey: 'listening',
                              color: YouthNeonColors.primary,
                              icon: Icons.graphic_eq_rounded,
                              isCompleted: _isSkillCompleted('listening'),
                            ),
                            _buildModuleCard(
                              title: 'Speaking',
                              subtitle: 'SPEECH CADENCE',
                              desc: 'Phonetic Synthesis',
                              skillKey: 'speaking',
                              color: YouthNeonColors.secondary,
                              icon: Icons.mic_rounded,
                              isCompleted: _isSkillCompleted('speaking'),
                            ),
                            _buildModuleCard(
                              title: 'Reading',
                              subtitle: 'TEXT SYNTAX',
                              desc: 'Context Parsing',
                              skillKey: 'reading',
                              color: const Color(0xFF43FFBB),
                              icon: Icons.data_object_rounded,
                              isCompleted: _isSkillCompleted('reading'),
                            ),
                            _buildModuleCard(
                              title: 'Writing',
                              subtitle: 'SCRIPT ENGINE',
                              desc: 'Syntax Assembly',
                              skillKey: 'writing',
                              color: const Color(0xFFFEC931),
                              icon: Icons.terminal_rounded,
                              isCompleted: _isSkillCompleted('writing'),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required String title,
    required String subtitle,
    required String desc,
    required String skillKey,
    required Color color,
    required IconData icon,
    required bool isCompleted,
  }) {
    return GestureDetector(
      onTap: () => _openExercise(skillKey),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1F2B).withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCompleted ? color : color.withOpacity(0.3),
            width: isCompleted ? 1.8 : 1.0,
          ),
          boxShadow: [
            if (isCompleted)
              BoxShadow(
                color: color.withOpacity(0.25),
                blurRadius: 12,
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: color.withOpacity(0.18),
                    border: Border.all(color: color.withOpacity(0.6)),
                  ),
                  child: Center(
                    child: Icon(icon, size: 20, color: color),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: isCompleted ? color : const Color(0xFF252A36),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isCompleted ? 'SYNCED' : 'OPEN',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: isCompleted ? const Color(0xFF001F24) : Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9.5,
                    letterSpacing: 0.8,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  desc,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
