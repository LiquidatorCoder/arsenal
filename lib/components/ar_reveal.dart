import 'package:arsenal/motion.dart';
import 'package:flutter/material.dart';

/// Fades and lifts [child] into place once, when first built.
///
/// Under reduced motion the child is shown immediately. Hit testing and semantics work from the first frame.
class ArReveal extends StatefulWidget {
  /// Creates a one-shot entrance.
  const ArReveal({super.key, required this.child, this.delay = Duration.zero, this.duration = ArsenalMotion.slow});

  /// The content to reveal.
  final Widget child;

  /// Wait before the entrance starts; use small steps to stagger a list.
  final Duration delay;

  /// Length of the entrance itself.
  final Duration duration;

  @override
  State<ArReveal> createState() => _ArRevealState();
}

class _ArRevealState extends State<ArReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // The delay is part of the controller so there is no timer to cancel.
    final total = widget.delay + widget.duration;
    final start = total == Duration.zero ? 0.0 : widget.delay.inMicroseconds / total.inMicroseconds;
    _controller = AnimationController(vsync: this, duration: total);
    _progress = _controller.drive(CurveTween(curve: Interval(start, 1, curve: ArsenalMotion.easeOut)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _progress,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, child) => Transform.translate(offset: Offset(0, 8 * (1 - _progress.value)), child: child),
        child: widget.child,
      ),
    );
  }
}
