import 'dart:ui' as ui;
import 'package:flutter/material.dart';

bool get _isTouchableTest => WidgetsBinding.instance.runtimeType
    .toString()
    .contains('TestWidgetsFlutterBinding');

/// Interactive "Touchable Surface" refractive GLSL lens overlay inspired by
/// tactile spatial web demos and Figma shader effects. Zero overhead when idle;
/// projects a glowing chromatic micro-grid spotlight tracking finger touch/drag
/// cleanly through [Listener] without stealing taps or swipes from children.
class TouchableSurfaceLens extends StatefulWidget {
  final Widget child;
  final double lensRadius;
  final bool enabled;

  const TouchableSurfaceLens({
    super.key,
    required this.child,
    this.lensRadius = 74.0,
    this.enabled = true,
  });

  @override
  State<TouchableSurfaceLens> createState() => _TouchableSurfaceLensState();
}

class _TouchableSurfaceLensState extends State<TouchableSurfaceLens>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram?>? _programFuture;

  late final AnimationController _fadeCtrl;
  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  Offset _pointer = Offset.zero;
  bool _isTouching = false;
  double _phase = 0.0;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _loadProgram();
  }

  Future<void> _loadProgram() async {
    if (_isTouchableTest) return;
    try {
      _programFuture ??= ui.FragmentProgram.fromAsset('shaders/touchable_reveal.frag')
          .then<ui.FragmentProgram?>((p) => p)
          .catchError((_) => null);
      final program = await _programFuture;
      if (program != null && mounted) {
        setState(() {
          _program = program;
          _shader = program.fragmentShader();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _shader?.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _onPointerActive(Offset localPosition) {
    if (!widget.enabled) return;
    _pointer = localPosition;
    _phase = (_phase + 0.035) % 100.0;
    if (!_isTouching) {
      _isTouching = true;
      _fadeCtrl.forward();
    } else if (mounted) {
      setState(() {});
    }
  }

  void _onPointerEnd() {
    if (!_isTouching) return;
    _isTouching = false;
    _fadeCtrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _onPointerActive(e.localPosition),
      onPointerMove: (e) => _onPointerActive(e.localPosition),
      onPointerUp: (_) => _onPointerEnd(),
      onPointerCancel: (_) => _onPointerEnd(),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _fadeCtrl,
                  builder: (context, _) {
                    if (_fadeCtrl.value <= 0.01) return const SizedBox.shrink();
                    return CustomPaint(
                      painter: _TouchableLensPainter(
                        shader: _shader,
                        hasProgram: _program != null,
                        pointer: _pointer,
                        radius: widget.lensRadius,
                        intensity: Curves.easeOutCubic.transform(_fadeCtrl.value),
                        time: _phase,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TouchableLensPainter extends CustomPainter {
  final ui.FragmentShader? shader;
  final bool hasProgram;
  final Offset pointer;
  final double radius;
  final double intensity;
  final double time;

  const _TouchableLensPainter({
    required this.shader,
    required this.hasProgram,
    required this.pointer,
    required this.radius,
    required this.intensity,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0.01) return;
    if (hasProgram && shader != null) {
      final s = shader!;
      s.setFloat(0, size.width);
      s.setFloat(1, size.height);
      s.setFloat(2, pointer.dx);
      s.setFloat(3, pointer.dy);
      s.setFloat(4, radius);
      s.setFloat(5, intensity);
      s.setFloat(6, time);
      canvas.drawRect(Offset.zero & size, Paint()..shader = s);
      return;
    }

    // Crisp fallback spotlight gradient (used in tests or software renderers)
    final rect = Rect.fromCircle(center: pointer, radius: radius);
    canvas.drawCircle(
      pointer,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFFFF).withValues(alpha: 0.22 * intensity),
            const Color(0xFF38BDF8).withValues(alpha: 0.28 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.72, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _TouchableLensPainter oldDelegate) =>
      oldDelegate.pointer != pointer ||
      oldDelegate.intensity != intensity ||
      oldDelegate.time != time ||
      oldDelegate.shader != shader;
}
