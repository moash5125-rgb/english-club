import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_themes.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_skeleton_loader.dart';
import '../../../widgets/map/full_screen_scrollable_map.dart';
import '../../../widgets/map/level_location_pin.dart';
import 'youth_level_skills_screen.dart';

class YouthMapScreen extends ConsumerStatefulWidget {
  const YouthMapScreen({super.key});

  @override
  ConsumerState<YouthMapScreen> createState() => _YouthMapScreenState();
}

class _YouthMapScreenState extends ConsumerState<YouthMapScreen> {
  List<LevelModel> _levels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLevels();
  }

  Future<void> _loadLevels() async {
    final curriculumRepo = ref.read(curriculumRepositoryProvider);
    final levels = await curriculumRepo.getLevels('youth');
    if (mounted) {
      setState(() {
        _levels = levels;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final currentLevel = user?.currentYouthLevel ?? 1;
    final streak = user?.streak ?? 5;

    return Scaffold(
      backgroundColor: YouthNeonColors.background,
      body: _isLoading
          ? const AcademyLoadingSkeleton(
              darkMode: true,
              label: 'Initializing Cyber City Grid...',
            )
          : FullScreenScrollableMap(
              mapAsset: 'assets/images/youth_map.png',
              levels: _levels,
              currentLevelNumber: currentLevel,
              trackType: PinTrackType.youth,
              onLevelTapped: (level) async {
                await Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 300),
                    pageBuilder: (_, __, ___) =>
                        YouthLevelSkillsScreen(level: level),
                    transitionsBuilder: (_, a, __, c) =>
                        FadeTransition(opacity: a, child: c),
                  ),
                );
                if (mounted) {
                  _loadLevels();
                }
              },
              topHud: _buildYouthTopHud(streak: streak),
            ),
    );
  }

  Widget _buildYouthTopHud({required int streak}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Sleek Dark-Glass Rounded Square Back Button (Match 06 Ref)
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xCC141C2E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF00E5FF).withOpacity(0.4),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
                BoxShadow(
                  color: const Color(0xFF00E5FF).withOpacity(0.12),
                  blurRadius: 6,
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 17,
              color: Color(0xFF00E5FF),
            ),
          ),
        ),

        // Right: Glowing Flame Streak Glass Badge (Match 06 Ref)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xCC141C2E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFFF8A00).withOpacity(0.6),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
              BoxShadow(
                color: const Color(0xFFFF8A00).withOpacity(0.2),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 20,
                color: Color(0xFFFF8A00),
              ),
              const SizedBox(width: 6),
              Text(
                '$streak',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
