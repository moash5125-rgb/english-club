import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;
import 'animated_fox_mascot.dart';

enum SoboMood {
  motion,
  hello,
  yes,
  talk,
  listen,
  idle,
}

/// Controller that lets parent screens imperatively fire triggers or update
/// numeric/bool/ViewModel inputs on any loaded [RiveMascotWidget].
class RiveMascotController {
  _RiveMascotWidgetState? _state;

  void _attach(_RiveMascotWidgetState state) => _state = state;
  void _detach(_RiveMascotWidgetState state) {
    if (_state == state) _state = null;
  }

  /// Fires common tap/celebration triggers (`Tapped`, `click trigger`, `belly_click`, `hitbox`, `giggle`).
  void fireReaction() => _state?._fireReactionTriggers();

  /// Sets numeric input (e.g. `stars` -> 0..3) when available.
  void setNumber(String name, double value) => _state?._setNumberInput(name, value);

  /// Sets boolean input (e.g. `Open_Pushed`, `open`, `hover`) when available.
  void setBool(String name, bool value) => _state?._setBoolInput(name, value);
}

/// Interactive, Data-Binding-Aware Rive Character & Micro-Interaction Widget
/// powered by `rive` `0.14.11` (`rive_native` C++ Renderer).
/// Full native support for:
/// - `cute_red_monster.riv` (`Artboard` + `State Machine 1` + `ViewModel1` `posesEnum`: `idle`/`giggle` + 17 WebP meshes)
/// - `fox_character.riv` (`fox 3` clean artboard + `State machine`)
/// - `duolingo_chest.riv` / `chest_animation.riv` / `game_stars.riv`
class RiveMascotWidget extends StatefulWidget {
  final String assetPath;
  final String? artboard;
  final List<String> animations;
  final List<String> stateMachines;
  final bool useDataBind;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;
  final RiveMascotController? controller;
  final bool isHappy;
  final bool isThinking;
  final bool isOpen;
  final double? starsValue;
  final bool showStageBackdrop;
  final List<Color>? stageGradientColors;
  final VoidCallback? onTap;
  final bool isTouchScrollEnabled;

  const RiveMascotWidget({
    super.key,
    required this.assetPath,
    this.artboard,
    this.animations = const [],
    this.stateMachines = const [],
    this.useDataBind = false,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallback,
    this.controller,
    this.isHappy = false,
    this.isThinking = false,
    this.isOpen = false,
    this.starsValue,
    this.showStageBackdrop = false,
    this.stageGradientColors,
    this.onTap,
    this.isTouchScrollEnabled = true,
  });

  /// Explorer Fox Mascot (`fox_character.riv`) using clean `'fox 3'` artboard.
  factory RiveMascotWidget.fox({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isHappy = false,
    bool isThinking = false,
    bool showStageBackdrop = false,
    List<Color>? stageGradientColors,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/fox_character.riv',
      artboard: 'fox 3',
      stateMachines: const ['State machine'],
      useDataBind: false,
      width: width,
      height: height,
      fit: fit,
      isHappy: isHappy,
      isThinking: isThinking,
      showStageBackdrop: showStageBackdrop,
      stageGradientColors: stageGradientColors ??
          const [Color(0xFFE0F2FE), Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
      controller: controller,
      onTap: onTap,
      fallback: fallback ??
          AnimatedFoxMascot(
            width: width ?? 140,
            height: height ?? 140,
            isHappy: isHappy,
            isThinking: isThinking,
          ),
    );
  }

  /// Cute Interactive Red/Pink Monster (`cute_red_monster.riv`) running `'State Machine 1'`
  /// with Rive Native C++ Renderer & `ViewModel1` Data Binding (`poses`: `idle`/`giggle`).
  factory RiveMascotWidget.cuteRedMonster({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isHappy = false,
    bool showStageBackdrop = false,
    List<Color>? stageGradientColors,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/cute_red_monster.riv',
      artboard: 'Artboard',
      stateMachines: const ['State Machine 1'],
      useDataBind: true,
      width: width,
      height: height,
      fit: fit,
      isHappy: isHappy,
      showStageBackdrop: showStageBackdrop,
      stageGradientColors: stageGradientColors ??
          const [Color(0xFFFDF2F8), Color(0xFFFCE7F3), Color(0xFFFFEDD5)],
      controller: controller,
      onTap: onTap,
      fallback: fallback ??
          _CuteRedMonsterFallback(
            width: width ?? 180,
            height: height ?? 180,
            isHappy: isHappy,
          ),
    );
  }

  /// Alias for Red/Pink Monster character.
  factory RiveMascotWidget.monster({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isHappy = false,
    bool showStageBackdrop = false,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    return RiveMascotWidget.cuteRedMonster(
      key: key,
      width: width,
      height: height,
      fit: fit,
      fallback: fallback,
      isHappy: isHappy,
      showStageBackdrop: showStageBackdrop,
      controller: controller,
      onTap: onTap,
    );
  }

  /// Duolingo-style Animated Treasure Chest (`duolingo_chest.riv`).
  factory RiveMascotWidget.chest({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isOpen = false,
    bool showStageBackdrop = false,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/duolingo_chest.riv',
      artboard: 'Chest',
      stateMachines: const ['State Machine'],
      useDataBind: false,
      width: width,
      height: height,
      fit: fit,
      isOpen: isOpen,
      showStageBackdrop: showStageBackdrop,
      stageGradientColors: const [
        Color(0xFFFFFBEB),
        Color(0xFFFEF3C7),
        Color(0xFFFDE68A),
      ],
      controller: controller,
      onTap: onTap,
      fallback: fallback ?? _ChestVectorFallback(size: width ?? 72, isOpen: isOpen),
    );
  }

  /// Detailed Animated Chest (`chest_animation.riv`) with `'State Machine 1'` & `'Open_Pushed'`.
  factory RiveMascotWidget.chestRich({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isOpen = false,
    bool showStageBackdrop = false,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/chest_animation.riv',
      artboard: 'Chest',
      stateMachines: const ['State Machine 1'],
      useDataBind: false,
      width: width,
      height: height,
      fit: fit,
      isOpen: isOpen,
      showStageBackdrop: showStageBackdrop,
      stageGradientColors: const [
        Color(0xFFFFFBEB),
        Color(0xFFFEF3C7),
        Color(0xFFFDE68A),
      ],
      controller: controller,
      onTap: onTap,
      fallback: fallback ?? _ChestVectorFallback(size: width ?? 82, isOpen: isOpen),
    );
  }

  /// 3-Star Spark Celebration (`game_stars.riv`) driven by `stars` (0..3).
  factory RiveMascotWidget.stars({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    double stars = 3.0,
    Widget? fallback,
    RiveMascotController? controller,
  }) {
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/game_stars.riv',
      artboard: 'New Artboard',
      stateMachines: const ['State Machine'],
      useDataBind: false,
      starsValue: stars,
      width: width,
      height: height,
      fit: fit,
      controller: controller,
      fallback: fallback ?? _StarsVectorFallback(stars: stars.round()),
    );
  }

  /// Dedicated Treasure Chest & Challenge Guardian (`sobo_guardian.riv`)
  /// using its real animated SOBO artboards (`SOBO-Motion-V02`, `SOBO-Hello`, `SOBO-Yes`, ...)
  /// with `'State Machine'` + DataBind ViewModel (`STATES`, `Tap`, `numState`, `trigState`).
  factory RiveMascotWidget.sobo({
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Widget? fallback,
    bool isHappy = false,
    SoboMood mood = SoboMood.motion,
    bool showStageBackdrop = false,
    RiveMascotController? controller,
    VoidCallback? onTap,
  }) {
    final resolvedMood = isHappy && mood == SoboMood.motion
        ? SoboMood.yes
        : mood;
    final artboardName = switch (resolvedMood) {
      SoboMood.hello => 'SOBO-Hello',
      SoboMood.yes => 'SOBO-Yes',
      SoboMood.talk => 'SOBO-Talk',
      SoboMood.listen => 'SOBO-Listen',
      SoboMood.idle => 'SOBO-Idle',
      SoboMood.motion => 'SOBO-Motion-V02',
    };
    return RiveMascotWidget(
      key: key,
      assetPath: 'assets/rive/sobo_guardian.riv',
      artboard: artboardName,
      stateMachines: const ['State Machine'],
      useDataBind: true,
      width: width,
      height: height,
      fit: fit,
      isHappy: isHappy,
      showStageBackdrop: showStageBackdrop,
      controller: controller,
      onTap: onTap,
      fallback: fallback ?? _SoboGuardianFallback(size: width ?? 116, isHappy: isHappy),
    );
  }

  @override
  State<RiveMascotWidget> createState() => _RiveMascotWidgetState();
}

class _RiveMascotWidgetState extends State<RiveMascotWidget> {
  static final Map<String, rive.FileLoader> _loaderCache = {};

  rive.FileLoader? _fileLoader;
  rive.RiveWidgetController? _riveController;
  rive.ViewModelInstance? _vmi;
  bool _useFallback = false;
  bool _isTapped = false;
  bool _isHovered = false;

  bool get _isWidgetTestEnvironment {
    return WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
  }

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
    _initLoader();
  }

  @override
  void didUpdateWidget(covariant RiveMascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    if (oldWidget.assetPath != widget.assetPath ||
        oldWidget.artboard != widget.artboard) {
      _riveController = null;
      _vmi = null;
      _useFallback = false;
      _initLoader();
    } else {
      if (widget.starsValue != oldWidget.starsValue && widget.starsValue != null) {
        _setNumberInput('stars', widget.starsValue!);
      }
      if (widget.isOpen != oldWidget.isOpen) {
        _syncOpenState(widget.isOpen);
      }
      if (widget.isHappy != oldWidget.isHappy) {
        _syncPoseFromHappy(widget.isHappy);
        if (widget.isHappy) _fireReactionTriggers();
      }
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _riveController = null;
    _vmi = null;
    super.dispose();
  }

  Future<void> _initLoader() async {
    if (_isWidgetTestEnvironment) {
      if (mounted) setState(() => _useFallback = true);
      return;
    }

    try {
      if (!rive.RiveNative.isInitialized) {
        final ok = await rive.RiveNative.init();
        if (!ok) {
          if (mounted) setState(() => _useFallback = true);
          return;
        }
      }

      final factory = rive.Factory.rive.isSupported
          ? rive.Factory.rive
          : rive.Factory.flutter;

      final loader = _loaderCache.putIfAbsent(
        widget.assetPath,
        () => rive.FileLoader.fromAsset(
          widget.assetPath,
          riveFactory: factory,
        ),
      );

      if (mounted) {
        setState(() {
          _fileLoader = loader;
          _useFallback = false;
        });
      }
    } catch (e) {
      debugPrint('[RiveMascotWidget] Native loader init note (${widget.assetPath}): $e');
      if (mounted) setState(() => _useFallback = true);
    }
  }

  void _onRiveLoaded(rive.RiveLoaded state) {
    _riveController = state.controller;
    _vmi = state.viewModelInstance;

    // Initialize default clean centered gaze
    _setNumberInput('character-x', 50.0);
    _setNumberInput('character-y', 50.0);

    if (widget.starsValue != null) {
      _setNumberInput('stars', widget.starsValue!);
    }
    if (widget.isOpen) {
      _syncOpenState(true);
    }
    _syncPoseFromHappy(widget.isHappy);
    if (widget.isHappy) {
      _fireReactionTriggers();
    }
  }

  void _syncPoseFromHappy(bool happy) {
    final vmi = _vmi;
    if (vmi != null) {
      try {
        final poseEnum = vmi.enumerator('poses');
        if (poseEnum != null) {
          poseEnum.value = happy ? 'giggle' : 'idle';
        }
        final numState = vmi.number('numState');
        if (numState != null) {
          numState.value = happy ? 1.0 : 0.0;
        }
        _riveController?.scheduleRepaint();
      } catch (e) {
        debugPrint('[RiveMascotWidget] Pose sync note: $e');
      }
    }
    _setNumberInput('STATES', happy ? 1.0 : 0.0);
  }

  void _setNumberInput(String name, double value) {
    final sm = _riveController?.stateMachine;
    if (sm == null) return;
    for (final candidate in [name, name.toLowerCase()]) {
      try {
        final inp = sm.number(candidate);
        if (inp != null) {
          inp.value = value;
          _riveController?.scheduleRepaint();
          return;
        }
      } catch (_) {}
    }
  }

  void _setBoolInput(String name, bool value) {
    final sm = _riveController?.stateMachine;
    if (sm == null) return;
    for (final candidate in [name, name.toLowerCase()]) {
      try {
        final inp = sm.boolean(candidate);
        if (inp != null) {
          inp.value = value;
          _riveController?.scheduleRepaint();
          return;
        }
      } catch (_) {}
    }
  }

  void _syncOpenState(bool isOpen) {
    final sm = _riveController?.stateMachine;
    if (sm == null) return;
    for (final name in ['Open_Pushed', 'open_pushed', 'open', 'Open']) {
      try {
        final b = sm.boolean(name);
        if (b != null) {
          b.value = isOpen;
          _riveController?.scheduleRepaint();
          return;
        }
      } catch (_) {}
    }
    if (isOpen) {
      for (final name in ['Tapped', 'tapped']) {
        try {
          final t = sm.trigger(name);
          if (t != null) {
            t.fire();
            _riveController?.scheduleRepaint();
            return;
          }
        } catch (_) {}
      }
    }
  }

  void _fireReactionTriggers() {
    _syncPoseFromHappy(true);
    final sm = _riveController?.stateMachine;
    if (sm != null) {
      // Also fire any discovered TriggerInput or toggleable happy state dynamically (e.g. Sobo)
      try {
        for (final inp in sm.inputs) {
          if (inp is rive.TriggerInput) {
            inp.fire();
            _riveController?.scheduleRepaint();
          } else if (inp is rive.BooleanInput) {
            final lower = inp.name.toLowerCase();
            if (lower.contains('happy') ||
                lower.contains('jump') ||
                lower.contains('celebrate') ||
                lower.contains('tap') ||
                lower.contains('hover') ||
                lower.contains('open')) {
              inp.value = !inp.value;
              _riveController?.scheduleRepaint();
            }
          }
        }
      } catch (_) {}

      for (final name in [
        'Tap',
        'tap',
        'Tapped',
        'tapped',
        'click trigger',
        'belly_click',
        'hitbox',
        'giggle',
        'Open_Pushed',
        'open',
      ]) {
        try {
          final t = sm.trigger(name);
          if (t != null) {
            t.fire();
            _riveController?.scheduleRepaint();
          }
          final b = sm.boolean(name);
          if (b != null) {
            b.value = !b.value;
            _riveController?.scheduleRepaint();
          }
        } catch (_) {}
      }
    }
    if (!_isWidgetTestEnvironment) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted && !widget.isHappy) {
          _syncPoseFromHappy(false);
        }
      });
    }
  }

  void _updatePointerTracking(Offset localPos, Size boxSize) {
    if (boxSize.width <= 0 || boxSize.height <= 0) return;
    final nx = ((localPos.dx / boxSize.width) * 100).clamp(0.0, 100.0);
    final ny = ((localPos.dy / boxSize.height) * 100).clamp(0.0, 100.0);
    _setNumberInput('character-x', nx);
    _setNumberInput('character-y', ny);
  }

  void _handlePointerDown(Offset localPos, Size boxSize) {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    _updatePointerTracking(localPos, boxSize);
    _fireReactionTriggers();
    if (mounted) {
      setState(() => _isTapped = true);
      if (!_isWidgetTestEnvironment) {
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted) setState(() => _isTapped = false);
        });
      }
    }
    widget.onTap?.call();
  }

  rive.Fit _toRiveFit(BoxFit fit) {
    return switch (fit) {
      BoxFit.fill => rive.Fit.fill,
      BoxFit.cover => rive.Fit.cover,
      BoxFit.fitWidth => rive.Fit.fitWidth,
      BoxFit.fitHeight => rive.Fit.fitHeight,
      BoxFit.none => rive.Fit.none,
      BoxFit.scaleDown => rive.Fit.scaleDown,
      _ => rive.Fit.contain,
    };
  }

  @override
  Widget build(BuildContext context) {
    final effectiveFallback = widget.fallback ??
        AnimatedFoxMascot(
          width: widget.width ?? 140,
          height: widget.height ?? 140,
          isHappy: widget.isHappy || _isTapped,
          isThinking: widget.isThinking,
        );

    final Widget content;
    if (_useFallback || _fileLoader == null) {
      content = effectiveFallback;
    } else {
      content = rive.RiveWidgetBuilder(
        fileLoader: _fileLoader!,
        artboardSelector: widget.artboard != null
            ? rive.ArtboardSelector.byName(widget.artboard!)
            : const rive.ArtboardDefault(),
        stateMachineSelector: widget.stateMachines.isNotEmpty
            ? rive.StateMachineSelector.byName(widget.stateMachines.first)
            : const rive.StateMachineDefault(),
        dataBind: widget.useDataBind ? rive.DataBind.auto() : null,
        onLoaded: _onRiveLoaded,
        onFailed: (err, st) {
          debugPrint('[RiveMascotWidget] Failed loading ${widget.assetPath}: $err');
          if (mounted) setState(() => _useFallback = true);
        },
        builder: (context, state) => switch (state) {
          rive.RiveLoading() => effectiveFallback,
          rive.RiveFailed() => effectiveFallback,
          rive.RiveLoaded() => rive.RiveWidget(
              controller: state.controller,
              fit: _toRiveFit(widget.fit),
              hitTestBehavior: rive.RiveHitTestBehavior.translucent,
            ),
        },
      );
    }

    final wrapped = LayoutBuilder(
      builder: (context, constraints) {
        final w = widget.width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 160.0);
        final h = widget.height ??
            (constraints.hasBoundedHeight ? constraints.maxHeight : 160.0);
        final stageColors = widget.stageGradientColors ??
            const [Color(0xFFE0F2FE), Color(0xFFBAE6FD), Color(0xFFF0FDF4)];

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerMove: (e) => _updatePointerTracking(e.localPosition, Size(w, h)),
          onPointerDown: (e) => _handlePointerDown(e.localPosition, Size(w, h)),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) => _updatePointerTracking(e.localPosition, Size(w, h)),
            onEnter: (_) {
              if (mounted) {
                setState(() => _isHovered = true);
                _setBoolInput('hover', true);
              }
            },
            onExit: (_) {
              if (mounted) {
                setState(() => _isHovered = false);
                _setBoolInput('hover', false);
                _setNumberInput('character-x', 50.0);
                _setNumberInput('character-y', 50.0);
              }
            },
            child: AnimatedScale(
              scale: _isTapped ? 1.07 : (_isHovered ? 1.03 : 1.0),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: widget.showStageBackdrop
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(-0.2, -0.25),
                          radius: 0.95,
                          colors: stageColors,
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.9),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: stageColors.last.withOpacity(0.4),
                            blurRadius: 18,
                            spreadRadius: 2,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      )
                    : null,
                padding: widget.showStageBackdrop ? const EdgeInsets.all(6) : EdgeInsets.zero,
                child: content,
              ),
            ),
          ),
        );
      },
    );

    if (widget.width != null || widget.height != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: wrapped,
      );
    }
    return wrapped;
  }
}

/// Vector fallback for `cute_red_monster.riv` (used cleanly in headless tests)
class _CuteRedMonsterFallback extends StatefulWidget {
  final double width;
  final double height;
  final bool isHappy;

  const _CuteRedMonsterFallback({
    required this.width,
    required this.height,
    required this.isHappy,
  });

  @override
  State<_CuteRedMonsterFallback> createState() => _CuteRedMonsterFallbackState();
}

class _CuteRedMonsterFallbackState extends State<_CuteRedMonsterFallback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    final isTest = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
    if (isTest) {
      _ctrl.value = 0.4;
    } else {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final bob = math.sin(_ctrl.value * math.pi) * 4.0;
        return Transform.translate(
          offset: Offset(0, -bob),
          child: CustomPaint(
            size: Size(widget.width, widget.height),
            painter: _MonsterPainter(
              t: _ctrl.value,
              isHappy: widget.isHappy,
            ),
          ),
        );
      },
    );
  }
}

class _MonsterPainter extends CustomPainter {
  final double t;
  final bool isHappy;

  _MonsterPainter({required this.t, required this.isHappy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.54;

    for (final sign in [-1.0, 1.0]) {
      final horn = Path()
        ..moveTo(cx + sign * w * 0.14, cy - h * 0.27)
        ..quadraticBezierTo(cx + sign * w * 0.22, cy - h * 0.44, cx + sign * w * 0.08, cy - h * 0.43)
        ..quadraticBezierTo(cx + sign * w * 0.06, cy - h * 0.34, cx + sign * w * 0.05, cy - h * 0.28)
        ..close();
      canvas.drawPath(horn, Paint()..color = const Color(0xFFFFF3CD));
    }

    final bodyRect = Rect.fromCenter(center: Offset(cx, cy), width: w * 0.72, height: h * 0.66);
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.9,
          colors: [Color(0xFFFF7A8A), Color(0xFFF43F5E), Color(0xFFBE123C)],
        ).createShader(bodyRect),
    );

    final eyeR = w * 0.09;
    final gazeShift = (t - 0.5) * 3.0;
    for (final sign in [-1.0, 1.0]) {
      final ex = cx + sign * w * 0.14;
      final ey = cy - h * 0.09;
      canvas.drawCircle(Offset(ex, ey), eyeR, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(ex + gazeShift, ey),
        eyeR * 0.52,
        Paint()..color = const Color(0xFF1E293B),
      );
      canvas.drawCircle(
        Offset(ex - eyeR * 0.2 + gazeShift, ey - eyeR * 0.25),
        eyeR * 0.22,
        Paint()..color = Colors.white,
      );
    }

    final mouthPath = Path()
      ..moveTo(cx - w * 0.16, cy + h * 0.05)
      ..quadraticBezierTo(cx, cy + h * (isHappy ? 0.24 : 0.18), cx + w * 0.16, cy + h * 0.05)
      ..close();
    canvas.drawPath(mouthPath, Paint()..color = const Color(0xFF7F1D1D));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.04, cy + h * 0.055, w * 0.055, h * 0.055),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _MonsterPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.isHappy != isHappy;
}

class _ChestVectorFallback extends StatelessWidget {
  final double size;
  final bool isOpen;

  const _ChestVectorFallback({required this.size, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: isOpen
                  ? const [Color(0xFFFEF08A), Color(0xFFF59E0B)]
                  : const [Color(0xFFFFF8EC), Color(0xFFFDE68A)],
            ),
            border: Border.all(color: const Color(0xFFF59E0B), width: 2.5),
          ),
          child: Icon(
            isOpen ? Icons.auto_awesome_rounded : Icons.card_giftcard_rounded,
            size: size * 0.45,
            color: const Color(0xFF92400E),
          ),
        ),
      ),
    );
  }
}

class _StarsVectorFallback extends StatelessWidget {
  final int stars;

  const _StarsVectorFallback({required this.stars});

  @override
  Widget build(BuildContext context) {
    final filled = stars.clamp(0, 3);
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final on = i < filled;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Icon(
            Icons.star_rounded,
            size: i == 1 ? 34 : 26,
            color: on ? const Color(0xFFFFB300) : const Color(0xFFCBD5E1),
          ),
        );
      }),
    );
  }
}

class _SoboGuardianFallback extends StatelessWidget {
  final double size;
  final bool isHappy;

  const _SoboGuardianFallback({
    required this.size,
    required this.isHappy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFC4B5FD), Color(0xFF7C3AED), Color(0xFF4C1D95)],
        ),
        border: Border.all(color: const Color(0xFFFDE047), width: 2.5),
      ),
      child: Center(
        child: Text(
          isHappy ? '🧞‍♂️✨' : '🧞‍♂️',
          style: TextStyle(fontSize: size * 0.42),
        ),
      ),
    );
  }
}
