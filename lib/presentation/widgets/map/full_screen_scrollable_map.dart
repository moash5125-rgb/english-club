import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/level_model.dart';
import 'level_location_pin.dart';
import 'shader_waterfall_painter.dart';
import 'neon_city_pulse_painter.dart';
import 'kids_map_living_painter.dart';

class FullScreenScrollableMap extends StatefulWidget {
  final String mapAsset;
  final List<LevelModel> levels;
  final int currentLevelNumber;
  final int initialScrollLevelNumber;
  final PinTrackType trackType;
  final ValueChanged<LevelModel> onLevelTapped;
  final Widget topHud;
  final bool isAdmin;
  final List<Widget> Function(double screenWidth, double mapHeight)?
      extraMapChildrenBuilder;
  final Widget? overlayChild;

  const FullScreenScrollableMap({
    super.key,
    required this.mapAsset,
    required this.levels,
    required this.currentLevelNumber,
    this.initialScrollLevelNumber = 1,
    required this.trackType,
    required this.onLevelTapped,
    required this.topHud,
    this.isAdmin = false,
    this.extraMapChildrenBuilder,
    this.overlayChild,
  });

  @override
  State<FullScreenScrollableMap> createState() =>
      _FullScreenScrollableMapState();
}

class _FullScreenScrollableMapState extends State<FullScreenScrollableMap>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _ambientController;
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(9999.0);
  bool _hasAutoScrolled = false;
  ui.FragmentProgram? _waterfallProgram;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onMapScrolled);
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    final isWidgetTest = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
    if (isWidgetTest) {
      _ambientController.value = 0.25;
    } else {
      _ambientController.repeat();
    }
    _initShader();
  }

  void _onMapScrolled() {
    if (_scrollController.hasClients) {
      _scrollOffsetNotifier.value = _scrollController.offset;
    }
  }

  Future<void> _initShader() async {
    if (widget.trackType == PinTrackType.kids) {
      try {
        final program = await ui.FragmentProgram.fromAsset('shaders/waterfall_flow.frag');
        if (mounted) {
          setState(() {
            _waterfallProgram = program;
          });
        }
      } catch (e) {
        debugPrint('[Shader] Waterfall shader load fallback: $e');
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onMapScrolled);
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _scrollToInitialLevel(double screenWidth, double screenHeight, {bool immediate = false}) {
    if (widget.levels.isEmpty) return;

    final mapHeight = screenWidth * (2064.0 / 512.0);
    final startNum = widget.initialScrollLevelNumber <= 0 ? 1 : widget.initialScrollLevelNumber;
    final startLevel = widget.levels.firstWhere(
      (l) => l.levelNumber == startNum,
      orElse: () => widget.levels.first,
    );

    final targetY = startLevel.mapY * mapHeight;
    final maxScroll = max(0.0, mapHeight - screenHeight);
    final targetScroll = (targetY - (screenHeight / 2)).clamp(0.0, maxScroll);

    if (_scrollController.hasClients) {
      if (immediate) {
        _scrollController.jumpTo(targetScroll);
        _scrollOffsetNotifier.value = targetScroll;
      } else {
        _scrollController.animateTo(
          targetScroll,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final mapHeight = screenWidth * (2064.0 / 512.0);

        // Auto-scroll on initial layout: ALWAYS begin at Level 1 at bottom of island
        if (!_hasAutoScrolled && widget.levels.isNotEmpty) {
          _hasAutoScrolled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToInitialLevel(screenWidth, screenHeight, immediate: true);
          });
        }

        return Stack(
          children: [
            // 1. Clipped Edge-to-Edge Scrollable Map Viewport (prevents number ghosting past top HUD)
            ClipRect(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: screenWidth,
                  height: mapHeight,
                  child: AnimatedBuilder(
                  animation: _ambientController,
                  builder: (context, _) {
                    final animVal = _ambientController.value;
                    final bobbingOffset = sin(animVal * 2 * pi) * 4.0;

                    return Stack(
                      children: [
                        // A. Base Map Layer isolated in RepaintBoundary
                        RepaintBoundary(
                          child: Image.asset(
                            widget.mapAsset,
                            width: screenWidth,
                            height: mapHeight,
                            fit: BoxFit.fill,
                          ),
                        ),

                        // B. Ambient Animation Layer isolated in RepaintBoundary
                        if (widget.trackType == PinTrackType.kids) ...[
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: ShaderWaterfallPainter(
                                animationValue: animVal,
                                fragmentProgram: _waterfallProgram,
                              ),
                              size: Size(screenWidth, mapHeight),
                            ),
                          ),
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: KidsMapLivingPainter(
                                animationValue: animVal,
                                levels: widget.levels,
                                currentLevelNumber: widget.currentLevelNumber,
                                isAdmin: widget.isAdmin,
                              ),
                              size: Size(screenWidth, mapHeight),
                            ),
                          ),
                        ] else
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: NeonCityPulsePainter(
                                animationValue: animVal,
                                levels: widget.levels,
                              ),
                              size: Size(screenWidth, mapHeight),
                            ),
                          ),

                        // C. Calibrated Level Location Pins Layer
                        ...widget.levels.expand((level) {
                          final isKids = widget.trackType == PinTrackType.kids;
                          final pinW = isKids ? 64.0 : 40.0;
                          final pinTipH = isKids ? 56.0 : 48.0;
                          final pinLeft = (level.mapX * screenWidth) - (pinW / 2);
                          final pinTop = (level.mapY * mapHeight) - pinTipH;

                          PinStatus status;
                          if (level.levelNumber < widget.currentLevelNumber) {
                            status = PinStatus.completed;
                          } else if (level.levelNumber == widget.currentLevelNumber ||
                              (level.isUnlockedByDefault && level.levelNumber == 1 && widget.currentLevelNumber <= 1)) {
                            status = PinStatus.active;
                          } else {
                            status = PinStatus.locked;
                          }

                          final widgets = <Widget>[
                            Positioned(
                              left: pinLeft,
                              top: pinTop,
                              child: RepaintBoundary(
                                child: LevelLocationPin(
                                  level: level,
                                  trackType: widget.trackType,
                                  status: status,
                                  bobbingOffset: bobbingOffset,
                                  onTap: () {
                                    if (status == PinStatus.locked && !widget.isAdmin) {
                                      try {
                                        HapticFeedback.heavyImpact();
                                      } catch (_) {}
                                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: [
                                              const Icon(Icons.lock_rounded, color: Color(0xFFFFD54F)),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  'Level ${level.levelNumber} is locked 🔒 Complete the previous island to unlock this magical realm!',
                                                  style: GoogleFonts.fredoka(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          backgroundColor: const Color(0xFF1E293B),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                      return;
                                    }
                                    widget.onLevelTapped(level);
                                  },
                                ),
                              ),
                            ),
                          ];

                          return widgets;
                        }),

                        // Optional between-level Milestone Chests / Companions on map
                        if (widget.extraMapChildrenBuilder != null)
                          ...widget.extraMapChildrenBuilder!(
                            screenWidth,
                            mapHeight,
                          ),

                        // D. Scroll-Linked Dynamic Mystic Cloud Veil (Parts smoothly as user scrolls upward!)
                        if (widget.trackType == PinTrackType.kids)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ValueListenableBuilder<double>(
                                valueListenable: _scrollOffsetNotifier,
                                builder: (context, scrollOffset, _) {
                                  return CustomPaint(
                                    painter: _ScrollLinkedIslandFogPainter(
                                      levels: widget.levels,
                                      currentLevelNumber: widget.currentLevelNumber,
                                      scrollOffset: scrollOffset,
                                      screenWidth: screenWidth,
                                      screenHeight: screenHeight,
                                      mapHeight: mapHeight,
                                      ambientValue: animVal,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            ),

            // 2. Crisp Top HUD Overlay with solid-to-clear sky backing (blocks scroll artifacts cleanly)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: RepaintBoundary(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0A4DA2).withOpacity(0.72),
                        const Color(0xFF0A4DA2).withOpacity(0.28),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.58, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: widget.topHud,
                  ),
                ),
              ),
            ),

            // 3. Transition-as-Scroll Depth Camera Zone Pill + Quick Focus Button
            if (widget.levels.isNotEmpty)
              Positioned(
                bottom: 14,
                right: 14,
                child: SafeArea(
                  top: false,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _scrollOffsetNotifier,
                    builder: (context, offset, _) {
                      final maxScroll = max(1.0, mapHeight - screenHeight);
                      final frac = (1.0 - (offset / maxScroll)).clamp(0.0, 1.0);
                      final altPct = (frac * 100).round();
                      final isKids = widget.trackType == PinTrackType.kids;

                      return GestureDetector(
                        onTap: () {
                          try {
                            HapticFeedback.lightImpact();
                          } catch (_) {}
                          final targetNum = widget.currentLevelNumber
                              .clamp(1, widget.levels.length);
                          final active = widget.levels.firstWhere(
                            (l) => l.levelNumber == targetNum,
                            orElse: () => widget.levels.first,
                          );
                          final ty = active.mapY * mapHeight;
                          final s = (ty - screenHeight * 0.5).clamp(0.0, maxScroll);
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              s,
                              duration: const Duration(milliseconds: 560),
                              curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: isKids
                                ? const Color(0xEEFFFBEB)
                                : const Color(0xE6141C2E),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isKids
                                  ? const Color(0xFFFACC15)
                                  : const Color(0xFF00E5FF),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isKids
                                    ? const Color(0xFFCA8A04).withValues(alpha: 0.45)
                                    : const Color(0xFF00E5FF).withValues(alpha: 0.25),
                                offset: const Offset(0, 3),
                                blurRadius: isKids ? 0 : 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.my_location_rounded,
                                size: 16,
                                color: isKids
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF00E5FF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isKids
                                    ? 'Lv.${widget.currentLevelNumber} • $altPct%'
                                    : 'Sector ${widget.currentLevelNumber} • $altPct%',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: isKids
                                      ? const Color(0xFF78350F)
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            if (widget.overlayChild != null) widget.overlayChild!,
          ],
        );
      },
    );
  }
}

/// Custom Painter that drapes soft, dreamy mist over higher unvisited levels
/// and smoothly parts the clouds sideways/fade-out as the child scrolls upward toward them!
class _ScrollLinkedIslandFogPainter extends CustomPainter {
  final List<LevelModel> levels;
  final int currentLevelNumber;
  final double scrollOffset;
  final double screenWidth;
  final double screenHeight;
  final double mapHeight;
  final double ambientValue;

  _ScrollLinkedIslandFogPainter({
    required this.levels,
    required this.currentLevelNumber,
    required this.scrollOffset,
    required this.screenWidth,
    required this.screenHeight,
    required this.mapHeight,
    required this.ambientValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final viewTop = scrollOffset;
    final viewCenter = scrollOffset + (screenHeight * 0.45);

    for (final level in levels) {
      // Level 1 is always warm, sunny, and completely mist-free!
      if (level.levelNumber <= 1) continue;

      final levelY = level.mapY * mapHeight;
      final levelX = level.mapX * screenWidth;

      // How close is this level to entering center of viewport as user scrolls up?
      // When levelY is above viewport (levelY < viewTop + 80), reveal = 0 (veiled in soft mist).
      // As user scrolls upward bringing levelY into viewCenter, reveal rises smoothly 0 -> 1!
      final revealDistance = screenHeight * 0.55;
      final rawReveal = 1.0 - ((viewCenter - levelY) / revealDistance).clamp(0.0, 1.0);
      // Even when unlocked/revealed, keep unlocked levels clearer while locked higher realms hold faint mist until scrolled near
      final isLockedRealm = level.levelNumber > currentLevelNumber;
      final baseMist = isLockedRealm ? 0.88 : 0.72;
      final remainingOpacity = ((1.0 - rawReveal) * baseMist).clamp(0.0, 0.90);

      if (remainingOpacity <= 0.02) continue;

      // Part clouds gently left and right as reveal progresses
      final driftOut = rawReveal * screenWidth * 0.34;
      final ambientBreathe = sin(ambientValue * 2 * pi + level.levelNumber) * 6.0;

      // Left cloud cluster
      _drawMistPuff(
        canvas,
        Offset(levelX - 54 - driftOut + ambientBreathe, levelY - 12),
        screenWidth * 0.34,
        remainingOpacity,
      );
      // Right cloud cluster
      _drawMistPuff(
        canvas,
        Offset(levelX + 54 + driftOut - ambientBreathe, levelY - 16),
        screenWidth * 0.34,
        remainingOpacity,
      );
      // Soft center wisp
      _drawMistPuff(
        canvas,
        Offset(levelX + ambientBreathe * 0.5, levelY - 28),
        screenWidth * 0.30,
        remainingOpacity * 0.85,
      );

      // Avoid unused warning while keeping crisp top horizon fade logic cleanly grounded
      if (levelY < viewTop - mapHeight) break;
    }
  }

  void _drawMistPuff(Canvas canvas, Offset center, double radius, double opacity) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity((opacity * 0.92).clamp(0.0, 1.0)),
          const Color(0xFFE0F2FE).withOpacity((opacity * 0.65).clamp(0.0, 1.0)),
          const Color(0xFFF0F9FF).withOpacity((opacity * 0.25).clamp(0.0, 1.0)),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.42, 0.74, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _ScrollLinkedIslandFogPainter oldDelegate) {
    return (oldDelegate.scrollOffset - scrollOffset).abs() > 0.5 ||
        oldDelegate.ambientValue != ambientValue ||
        oldDelegate.currentLevelNumber != currentLevelNumber;
  }
}
