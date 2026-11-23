import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/kids_top_hud.dart';
import '../../../widgets/map/full_screen_scrollable_map.dart';
import '../../../widgets/map/level_location_pin.dart';
import '../../../widgets/leo_mascot_guide.dart';
import 'kids_games_hub_screen.dart';
import 'kids_leo_wardrobe_screen.dart';
import 'kids_level_skills_screen.dart';
import 'parent_hub_screen.dart';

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

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavTab(
                assetPath: 'assets/images/kids_clay/nav_map_3d.png',
                icon: Icons.map_rounded,
                label: 'Map',
                isActive: true,
                onTap: () {},
              ),
              _buildBottomNavTab(
                assetPath: 'assets/images/kids_clay/nav_games_3d.png',
                icon: Icons.sports_esports_rounded,
                label: 'Games',
                isActive: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const KidsGamesHubScreen(),
                    ),
                  );
                },
              ),
              _buildBottomNavTab(
                assetPath: 'assets/images/kids_clay/nav_pets_3d.png',
                icon: Icons.face_rounded,
                label: 'My Explorer',
                isActive: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const KidsLeoWardrobeScreen(),
                    ),
                  );
                },
              ),
              _buildBottomNavTab(
                assetPath: 'assets/images/kids_clay/nav_rewards_3d.png',
                icon: Icons.shield_rounded,
                label: 'Parents',
                isActive: false,
                onTap: _showParentalGateModal,
              ),
            ],
          ),
        ),
      ),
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
                  topHud: KidsTopHud(
                    stars: stars,
                    streakDays: 5,
                    showBackButton: true,
                    showParentsButton: true,
                    onParentsTap: _showParentalGateModal,
                    onBackTap: () => Navigator.of(context).pop(),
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

  Widget _buildBottomNavTab({
    String? assetPath,
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFFEF3C7) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: assetPath != null
                ? Image.asset(
                    assetPath,
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      icon,
                      size: 24,
                      color: isActive ? KidsClayTheme.speakingOrangeLip : const Color(0xFF64748B),
                    ),
                  )
                : Icon(
                    icon,
                    size: 24,
                    color: isActive ? KidsClayTheme.speakingOrangeLip : const Color(0xFF64748B),
                  ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive ? KidsClayTheme.textCocoaDark : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  void _showParentalGateModal() {
    const num1 = 4;
    const num2 = 5;
    const expectedAnswer = num1 * num2;
    final answerCtrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: KidsClayTheme.cardWarmCream,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: KidsClayTheme.cardBorder, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: KidsClayTheme.phonicsPurple,
                    ),
                    child: const Icon(Icons.lock_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Parents Only 🔒',
                    style: GoogleFonts.fredoka(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: KidsClayTheme.textCocoaDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Please solve this math question to enter:\n$num1 × $num2 = ?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: KidsClayTheme.textCocoaMedium,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: answerCtrl,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(fontSize: 20, color: KidsClayTheme.textCocoaDark),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Answer',
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: KidsClayTheme.cardBorder),
                      ),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 6),
                    Text(errorText!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.fredoka(color: KidsClayTheme.textCocoaLight),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Clay3DButton.primary(
                          text: 'ENTER',
                          height: 44,
                          fontSize: 15,
                          onTap: () {
                            if (answerCtrl.text.trim() == '$expectedAnswer') {
                              Navigator.of(ctx).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ParentHubScreen(),
                                ),
                              );
                            } else {
                              setDialogState(() {
                                errorText = 'Incorrect answer. Try again!';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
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
