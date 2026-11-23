import 'dart:math';
import 'package:flutter/material.dart';

/// A delightful, tactile sponge-like cascade entrance animation.
/// Drops in from sky with a soft floaty elastic bounce,
/// giving cards a tactile foam/sponge feel as they settle on top of each other.
class SpongeStaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final Duration duration;
  final AxisDirection direction;
  final double offsetDistance;

  const SpongeStaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = const Duration(milliseconds: 240),
    this.duration = const Duration(milliseconds: 950),
    this.direction = AxisDirection.down, // Drops from sky by default
    this.offsetDistance = 110.0,
  });

  @override
  State<SpongeStaggeredEntrance> createState() => _SpongeStaggeredEntranceState();
}

class _SpongeStaggeredEntranceState extends State<SpongeStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // Fluffy elastic spring curve for the soft sponge drop
    final springCurve = CurvedAnimation(
      parent: _controller,
      curve: const _SpongeSpringCurve(),
    );

    _slideAnimation = Tween<double>(
      begin: widget.offsetDistance,
      end: 0.0,
    ).animate(springCurve);

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(springCurve);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    ));

    final totalDelay = widget.delay * widget.index;
    Future.delayed(totalDelay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double dx = 0;
        double dy = 0;

        switch (widget.direction) {
          case AxisDirection.up:
            dy = _slideAnimation.value;
            break;
          case AxisDirection.down:
            dy = -_slideAnimation.value;
            break;
          case AxisDirection.left:
            dx = _slideAnimation.value;
            break;
          case AxisDirection.right:
            dx = -_slideAnimation.value;
            break;
        }

        return Opacity(
          opacity: _fadeAnimation.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Custom bouncy spring curve that feels soft and elastic like foam/sponge falling from the sky
class _SpongeSpringCurve extends Curve {
  const _SpongeSpringCurve();

  @override
  double transformInternal(double t) {
    const damping = 0.62;
    const frequency = 3.2;
    return 1.0 - exp(-damping * t * 6.0) * cos(frequency * t * pi);
  }
}
