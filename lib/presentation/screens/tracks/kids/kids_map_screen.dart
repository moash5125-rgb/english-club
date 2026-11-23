import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/map/full_screen_scrollable_map.dart';
import '../../../widgets/map/level_location_pin.dart';
import '../../../widgets/leo_mascot_guide.dart';
import 'kids_games_hub_screen.dart';
import 'kids_level_skills_screen.dart';

class KidsMapScreen extends ConsumerStatefulWidget {
  const KidsMapScreen({super.key});

  @override
  ConsumerState<KidsMapScreen> createState() => _KidsMapScreenState();
}

class _KidsMapScreenState extends ConsumerState<KidsMapScreen>
    with SingleTickerProviderStateMixin {
  List<LevelModel> _levels = [];
  bool _isLoading = true;
  bool _showLeoGuide = true;

  // Realistic Fog reveal animation controller
  late final AnimationController _fogController;
  late final Animation<double> _fogOpacity;
  late final Animation<double> _fogDisperse;

  @override
  void initState() {
    super.initState();

    // 4.4-second cinematic realistic layered fog reveal
    _fogController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    );

    _fogOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _fogController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _fogDisperse = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fogController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadLevels();
  }

  @override
  void dispose() {
    _fogController.dispose();
    super.dispose();
  }

  Future<void> _loadLevels() async {
    final curriculumRepo = ref.read(curriculumRepositoryProvider);
    final levels = await curriculumRepo.getLevels('kids');
    // Display all 5 progressive levels on Phonics Island
    final activeLevels = levels.where((l) => l.levelNumber <= 5).toList();
    activeLevels.sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    if (mounted) {
      setState(() {
        _levels = activeLevels.isNotEmpty ? activeLevels : (levels.isNotEmpty ? [levels.first] : []);
        _isLoading = false;
      });
      // Start fog reveal after levels are ready
      _fogController.forward();
    }
  }

  void _onLevelTapped(LevelModel level) async {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    // Cinematic zoom-in transition into Level 1 Curriculum
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => KidsLevelSkillsScreen(level: level),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final scale = Tween<double>(begin: 0.72, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOut),
          );
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      ),
    );

    if (mounted) {
      _loadLevels();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final bool isAdmin = session.isAdmin || (user?.role == 'admin');
    final currentLevel = isAdmin ? 5 : (user?.currentKidsLevel ?? 1);
    final stars = user?.stars ?? 120;
    final trophies = user?.trophies ?? 45;
    final avatar = (user?.avatarPath.isNotEmpty ?? false)
        ? user!.avatarPath
        : 'assets/avatars/avatar_lion.png';

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFBA20)),
              ),
            )
          : Stack(
              children: [
                // 1. Phonics Island Map with Level 1 Pin
                FullScreenScrollableMap(
                  mapAsset: 'assets/images/kids_map.png',
                  levels: _levels,
                  currentLevelNumber: currentLevel,
                  trackType: PinTrackType.kids,
                  isAdmin: isAdmin,
                  onLevelTapped: _onLevelTapped,
                  topHud: _buildKidsTopHud(
                    avatar: avatar,
                    stars: stars,
                    trophies: trophies,
                  ),
                ),

                // 2. Realistic Fog / Cloud Dissolve Reveal Layer
                AnimatedBuilder(
                  animation: _fogController,
                  builder: (context, _) {
                    final opacity = _fogOpacity.value;
                    if (opacity <= 0.001) return const SizedBox.shrink();

                    return Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _RealisticIslandFogPainter(
                            opacity: opacity,
                            disperseProgress: _fogDisperse.value,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // 3. Leo Mascot Guide Overlay
                if (_showLeoGuide)
                  Positioned(
                    bottom: 24,
                    right: 14,
                    child: LeoMascotOverlay(
                      message: "Welcome to Phonics Island! ✨ Tap Level 1 to enter Alphabet Kingdom!",
                      actionLabel: "Let's Go! 🚀",
                      onDismiss: () => setState(() => _showLeoGuide = false),
                      onAction: () {
                        setState(() => _showLeoGuide = false);
                        if (_levels.isNotEmpty) {
                          _onLevelTapped(_levels.first);
                        }
                      },
                    ),
                  )
                else
                  Positioned(
                    bottom: 24,
                    right: 18,
                    child: LeoBuddyButton(
                      onTap: () {
                        setState(() => _showLeoGuide = true);
                      },
                      hasUnread: false,
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildKidsTopHud({
    required String avatar,
    required int stars,
    required int trophies,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Claymorphism Back Button + Circular Avatar
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                try {
                  HapticFeedback.lightImpact();
                } catch (_) {}
                Navigator.of(context).pop();
              },
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // User Avatar with Soft Clay Ring
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFFFBA20),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFBA20).withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  avatar,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.face_rounded,
                    color: Color(0xFFFFBA20),
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Right: Playstation Controller Button + Stars & Trophies Badges
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stars Badge
            _buildGlassBadge(
              iconWidget: const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFBA20),
                size: 20,
              ),
              value: '$stars',
              accentColor: const Color(0xFFFFBA20),
            ),
            const SizedBox(width: 8),

            // Playstation Controller Button (Opens Kids Games Hub)
            InkWell(
              onTap: () {
                try {
                  HapticFeedback.selectionClick();
                } catch (_) {}
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const KidsGamesHubScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFFFF9500),
                    width: 2.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF9500).withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.sports_esports_rounded,
                  size: 24,
                  color: Color(0xFFFF9500),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGlassBadge({
    required Widget iconWidget,
    required String value,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: accentColor.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget,
          const SizedBox(width: 5),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}

/// Multi-tiered photorealistic cloud & fog painter that dissipates gradually and unevenly across island regions
class _RealisticIslandFogPainter extends CustomPainter {
  final double opacity;
  final double disperseProgress;

  _RealisticIslandFogPainter({
    required this.opacity,
    required this.disperseProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.0) return;

    // Atmospheric overall sky mist that slowly lifts
    final overallAlpha = (opacity * 0.90).clamp(0.0, 1.0);
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(overallAlpha)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 1. TOP TIER CLOUDS: Mountain peaks & top sky (Clears early: progress 0.08 -> 0.55)
    final topProgress = ((disperseProgress - 0.08) / 0.47).clamp(0.0, 1.0);
    final topOpacity = (1.0 - topProgress) * opacity;
    if (topOpacity > 0.005) {
      final driftX = topProgress * size.width * 0.45;
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.35 + driftX, size.height * 0.18),
        radius: size.width * 0.42,
        opacity: topOpacity,
      );
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.75 + driftX * 0.8, size.height * 0.24),
        radius: size.width * 0.48,
        opacity: topOpacity * 0.95,
      );
    }

    // 2. MID TIER CLOUDS: Cascading waterfalls & center cliffs (Clears midway: progress 0.25 -> 0.78)
    final midProgress = ((disperseProgress - 0.25) / 0.53).clamp(0.0, 1.0);
    final midOpacity = (1.0 - midProgress) * opacity;
    if (midOpacity > 0.005) {
      final driftX = -midProgress * size.width * 0.40;
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.20 + driftX, size.height * 0.48),
        radius: size.width * 0.52,
        opacity: midOpacity,
      );
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.65 + driftX * 0.7, size.height * 0.52),
        radius: size.width * 0.50,
        opacity: midOpacity * 0.92,
      );
    }

    // 3. LOW TIER CLOUDS: Level 1 path & bottom sea mist (Clears last: progress 0.45 -> 0.96)
    final lowProgress = ((disperseProgress - 0.45) / 0.51).clamp(0.0, 1.0);
    final lowOpacity = (1.0 - lowProgress) * opacity;
    if (lowOpacity > 0.005) {
      final driftY = lowProgress * size.height * 0.15;
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.50, size.height * 0.78 + driftY),
        radius: size.width * 0.60,
        opacity: lowOpacity,
      );
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.22, size.height * 0.85 + driftY * 0.8),
        radius: size.width * 0.44,
        opacity: lowOpacity * 0.85,
      );
      _drawCloudCluster(
        canvas: canvas,
        center: Offset(size.width * 0.82, size.height * 0.82 + driftY * 0.8),
        radius: size.width * 0.46,
        opacity: lowOpacity * 0.88,
      );
    }
  }

  void _drawCloudCluster({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double opacity,
  }) {
    final cloudPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity((opacity * 0.96).clamp(0.0, 1.0)),
          const Color(0xFFE2F0FD).withOpacity((opacity * 0.75).clamp(0.0, 1.0)),
          const Color(0xFFF1F8FF).withOpacity((opacity * 0.35).clamp(0.0, 1.0)),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.4, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, cloudPaint);
  }

  @override
  bool shouldRepaint(covariant _RealisticIslandFogPainter oldDelegate) {
    return oldDelegate.opacity != opacity ||
        oldDelegate.disperseProgress != disperseProgress;
  }
}
