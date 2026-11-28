import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../../data/models/level_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_skeleton_loader.dart';
import '../../../widgets/kids_clay/glass_coach_and_bubbles.dart';
import '../../../widgets/kids_clay/kids_top_hud.dart';
import '../../../widgets/map/full_screen_scrollable_map.dart';
import '../../../widgets/map/level_location_pin.dart';
import '../../../widgets/rewards/chest_reward_dialog.dart';
import '../../../widgets/rewards/realistic_treasure_chest.dart';
import 'chest_quest_challenge_screen.dart';
import 'kids_leo_wardrobe_screen.dart';
import 'kids_level_skills_screen.dart';
import 'kids_progress_journal_screen.dart';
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

  // Realistic Fog reveal animation controller
  late final AnimationController _fogController;
  late final Animation<double> _fogOpacity;
  late final Animation<double> _fogDisperse;

  @override
  void initState() {
    super.initState();
    KidsStateManager.instance.init();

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

  void _handleQuickResume(KidsSavedLocation saved) async {
    if (_levels.isEmpty) return;
    final targetLevel = _levels.firstWhere(
      (l) => l.levelNumber == saved.levelNumber,
      orElse: () => _levels.first,
    );
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KidsLevelSkillsScreen(
          level: targetLevel,
          autoResumeLocation: saved,
        ),
      ),
    );

    if (mounted) {
      _loadLevels();
    }
  }

  List<Widget> _buildBetweenLevelChests({
    required double screenW,
    required double mapH,
    required int currentLevel,
    required bool isAdmin,
  }) {
    if (_levels.length < 2) return const [];
    final widgets = <Widget>[];
    for (int i = 0; i < _levels.length - 1; i++) {
      final prev = _levels[i];
      final next = _levels[i + 1];
      final midY = ((prev.mapY + next.mapY) * 0.5).clamp(0.08, 0.92);
      final midXRaw = (prev.mapX + next.mapX) * 0.5;
      final shiftDir = i.isEven ? -0.15 : 0.15;
      final midX = (midXRaw + shiftDir).clamp(0.16, 0.84);
      final left = (midX * screenW - 30).clamp(10.0, screenW - 76.0);
      final top = (midY * mapH - 32).clamp(90.0, mapH - 80.0);

      final canOpen = isAdmin || currentLevel > prev.levelNumber;
      final isOpened = KidsStateManager.instance.isChestOpened(prev.levelNumber, 99);

      widgets.add(
        Positioned(
          left: left,
          top: top,
          child: GestureDetector(
            onTap: () => _handleIslandMilestoneChestTap(
              prevLevel: prev,
              canOpen: canOpen,
              isOpened: isOpened,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RealisticTreasureChest(
                  tier: prev.levelNumber >= 3 ? ChestTier.gold : ChestTier.silver,
                  size: 56,
                  isOpen: isOpened,
                  isLocked: !canOpen,
                  isReadyToOpen: canOpen && !isOpened,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isOpened
                        ? const Color(0xFF16A34A)
                        : (canOpen
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF334155)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: Text(
                    isOpened
                        ? 'Lv.${prev.levelNumber} Done ✓'
                        : (canOpen ? 'Chest ${prev.levelNumber}' : 'Locked 🔒'),
                    style: GoogleFonts.fredoka(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Future<void> _handleIslandMilestoneChestTap({
    required LevelModel prevLevel,
    required bool canOpen,
    required bool isOpened,
  }) async {
    if (!canOpen) {
      OfflineSoundEffects.instance.play(KidsSfx.oops);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          content: Text(
            KidsStateManager.instance.personalizedMessage(
              'Complete Level ${prevLevel.levelNumber} to unlock this Island Bridge Chest!',
            ),
            style: GoogleFonts.fredoka(color: Colors.white),
          ),
        ),
      );
      return;
    }

    final bridgeUnit =
        KidsUnitsCatalog.getUnitsForLevel(prevLevel.levelNumber).last;
    if (!isOpened) {
      final passed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ChestQuestChallengeScreen(
            levelNumber: prevLevel.levelNumber,
            unit: bridgeUnit,
          ),
        ),
      );
      if (passed != true || !mounted) return;
    }

    OfflineSoundEffects.instance.play(KidsSfx.chest);
    final collected = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EpicChestOpeningDialog(
        payload: ChestRewardPayload(
          tier: prevLevel.levelNumber >= 3 ? ChestTier.rainbow : ChestTier.gold,
          title: KidsStateManager.instance.personalizedMessage(
            'ISLAND BRIDGE TREASURE! 🎁',
            greetingPrefix: 'Hooray',
          ),
          subtitle: 'Level ${prevLevel.levelNumber} Bridge Milestone',
          coins: 90,
          stars: 35,
          unlockedBadge: 'Island Explorer',
          alreadyOpened: isOpened,
        ),
      ),
    );

    if (collected == true && !isOpened && mounted) {
      await KidsStateManager.instance.markChestOpened(prevLevel.levelNumber, 99);
      await KidsStateManager.instance.addExplorerCoins(90);
      await KidsStateManager.instance.addStarsToChestPool(35);
      ref.read(sessionProvider.notifier).awardStars(35);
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
      body: _isLoading
          ? const AcademyLoadingSkeleton(label: 'Charting Phonics Island...')
          : Stack(
              children: [
                // 1. Phonics Island Map: ALWAYS Starts at Level 1 at bottom, with scroll-linked fog above!
                ValueListenableBuilder<int>(
                  valueListenable: KidsStateManager.instance.revision,
                  builder: (context, _, __) {
                    final savedLoc = KidsStateManager.instance.getLastSavedLocation();
                    return FullScreenScrollableMap(
                      mapAsset: 'assets/images/kids_map.png',
                      levels: _levels,
                      currentLevelNumber: currentLevel,
                      initialScrollLevelNumber: 1,
                      trackType: PinTrackType.kids,
                      isAdmin: isAdmin,
                      onLevelTapped: _onLevelTapped,
                      extraMapChildrenBuilder: (screenW, mapH) =>
                          _buildBetweenLevelChests(
                        screenW: screenW,
                        mapH: mapH,
                        currentLevel: currentLevel,
                        isAdmin: isAdmin,
                      ),
                      overlayChild: Positioned(
                        left: 12,
                        bottom: 16,
                        child: BuddyThoughtBubbleAnchor(
                          message: KidsStateManager.instance.personalizedMessage(
                            'Tap any unlocked island to explore its 8 units, or unlock glowing milestone chests between islands!',
                          ),
                          autoHintOnMount: false,
                        ),
                      ),
                      topHud: KidsTopHud(
                        stars: stars,
                        coins: KidsStateManager.instance.getExplorerCoins(),
                        streakDays: user?.streak ?? 5,
                        resumeLabel: savedLoc?.label,
                        onResumeTap: savedLoc != null
                            ? () => _handleQuickResume(savedLoc)
                            : null,
                        onStarsTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KidsProgressJournalScreen(),
                          ),
                        ),
                        onCoinsTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KidsLeoWardrobeScreen(),
                          ),
                        ),
                        onJournalTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KidsProgressJournalScreen(),
                          ),
                        ),
                        showBackButton: true,
                        showParentsButton: true,
                        onParentsTap: _showParentalGateModal,
                        onBackTap: () => Navigator.of(context).pop(),
                      ),
                    );
                  },
                ),

                // 2. Brief Smooth Entrance Mist Overlay
                AnimatedBuilder(
                  animation: _fogController,
                  builder: (context, _) {
                    final opacity = _fogOpacity.value;
                    if (opacity <= 0.001) return const SizedBox.shrink();

                    return Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _RealisticIslandFogPainter(
                            opacity: opacity * 0.45,
                            disperseProgress: _fogDisperse.value,
                          ),
                        ),
                      ),
                    );
                  },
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
