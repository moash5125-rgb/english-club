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
  final PinTrackType trackType;
  final ValueChanged<LevelModel> onLevelTapped;
  final Widget topHud;
  final bool isAdmin;

  const FullScreenScrollableMap({
    super.key,
    required this.mapAsset,
    required this.levels,
    required this.currentLevelNumber,
    required this.trackType,
    required this.onLevelTapped,
    required this.topHud,
    this.isAdmin = false,
  });

  @override
  State<FullScreenScrollableMap> createState() =>
      _FullScreenScrollableMapState();
}

class _FullScreenScrollableMapState extends State<FullScreenScrollableMap>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _ambientController;
  bool _hasAutoScrolled = false;
  ui.FragmentProgram? _waterfallProgram;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
    _initShader();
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
    _scrollController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _scrollToActiveLevel(double screenWidth, double screenHeight) {
    if (widget.levels.isEmpty) return;

    final mapHeight = screenWidth * (2064.0 / 512.0);
    final activeLevel = widget.levels.firstWhere(
      (l) => l.levelNumber == widget.currentLevelNumber,
      orElse: () => widget.levels.first,
    );

    final targetY = activeLevel.mapY * mapHeight;
    final maxScroll = max(0.0, mapHeight - screenHeight);
    final targetScroll = (targetY - (screenHeight / 2)).clamp(0.0, maxScroll);

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetScroll,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final mapHeight = screenWidth * (2064.0 / 512.0);

        // Auto-scroll on initial layout
        if (!_hasAutoScrolled && widget.levels.isNotEmpty) {
          _hasAutoScrolled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToActiveLevel(screenWidth, screenHeight);
          });
        }

        return Stack(
          children: [
            // 1. Edge-to-Edge Scrollable Map Viewport
            SingleChildScrollView(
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
                        // A. Base Map Layer (Zero Stretching/Distortion)
                        Image.asset(
                          widget.mapAsset,
                          width: screenWidth,
                          height: mapHeight,
                          fit: BoxFit.fill,
                        ),

                        // B. Ambient Animation Layer
                        if (widget.trackType == PinTrackType.kids) ...[
                          CustomPaint(
                            painter: ShaderWaterfallPainter(
                              animationValue: animVal,
                              fragmentProgram: _waterfallProgram,
                            ),
                            size: Size(screenWidth, mapHeight),
                          ),
                          CustomPaint(
                            painter: KidsMapLivingPainter(
                              animationValue: animVal,
                              levels: widget.levels,
                              currentLevelNumber: widget.currentLevelNumber,
                              isAdmin: widget.isAdmin,
                            ),
                            size: Size(screenWidth, mapHeight),
                          ),
                        ] else
                          CustomPaint(
                            painter: NeonCityPulsePainter(
                              animationValue: animVal,
                              levels: widget.levels,
                            ),
                            size: Size(screenWidth, mapHeight),
                          ),

                        // C. Calibrated Level Location Pins Layer
                        ...widget.levels.expand((level) {
                          final isKids = widget.trackType == PinTrackType.kids;
                          final pinW = isKids ? 64.0 : 40.0;
                          final pinTipH = isKids ? 56.0 : 48.0;
                          final pinLeft = (level.mapX * screenWidth) - (pinW / 2);
                          final pinTop = (level.mapY * mapHeight) - pinTipH;

                          PinStatus status;
                          if (widget.isAdmin) {
                            status = PinStatus.active;
                          } else {
                            if (level.levelNumber < widget.currentLevelNumber) {
                              status = PinStatus.completed;
                            } else if (level.levelNumber == widget.currentLevelNumber ||
                                (level.isUnlockedByDefault && level.levelNumber == 1)) {
                              status = PinStatus.active;
                            } else {
                              status = PinStatus.locked;
                            }
                          }

                          final widgets = <Widget>[
                            Positioned(
                              left: pinLeft,
                              top: pinTop,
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
                          ];

                          // Active Leo Mascot Companion standing beside the active level node
                          if (status == PinStatus.active && isKids) {
                            widgets.add(
                              Positioned(
                                left: (pinLeft + 48).clamp(0.0, screenWidth - 54),
                                top: pinTop + 4 + bobbingOffset,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.25),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/avatars/avatar_lion.png',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Center(
                                        child: Text('🦁', style: TextStyle(fontSize: 22)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }

                          return widgets;
                        }),
                      ],
                    );
                  },
                ),
              ),
            ),

            // 2. Floating Top HUD Overlay (Inside SafeArea)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: widget.topHud,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
