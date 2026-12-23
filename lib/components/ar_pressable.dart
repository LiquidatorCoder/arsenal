import 'package:arsenal/colors.dart';
import 'package:arsenal/motion.dart';
import 'package:flutter/material.dart';

/// Builds the visual of an [ArPressable] from its interaction states.
///
/// The set holds any of [WidgetState.hovered], [WidgetState.focused], [WidgetState.pressed],
/// [WidgetState.disabled] and [WidgetState.selected].
typedef ArPressableBuilder = Widget Function(BuildContext context, Set<WidgetState> states);

/// The Arsenal interaction primitive: tap, keyboard activation, hover, focus ring, press feedback and semantics.
///
/// Give it either a [child] or a [builder]. With no [onPressed] or [onLongPress] it is inert, and only announces
/// itself as a (disabled) button when [isButton] is true.
class ArPressable extends StatefulWidget {
  /// Creates a pressable surface.
  const ArPressable({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.isButton,
    this.excludeChildSemantics,
    this.minTapSize,
    this.pressedScale = 0.98,
    this.focusColor = ArsenalColors.onBackground,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.focusableWhenInactive = false,
  }) : assert((child == null) != (builder == null), 'Provide exactly one of child or builder.');

  /// A static visual.
  final Widget? child;

  /// A visual that reacts to the interaction states.
  final ArPressableBuilder? builder;

  /// Called on tap, Enter and Space.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Accessible name. Replaces the child's semantics unless [excludeChildSemantics] is false.
  final String? semanticLabel;

  /// Selected state announced to assistive technology, or null when not selectable.
  final bool? selected;

  /// Whether this is announced as a button. Null means "when it is interactive".
  final bool? isButton;

  /// Whether to drop the child's semantics. Defaults to true when [semanticLabel] is set.
  final bool? excludeChildSemantics;

  /// Smallest hit area. The visual stays centred at its own size inside it.
  final Size? minTapSize;

  /// Scale of the visual while pressed. Ignored under reduced motion.
  final double pressedScale;

  /// Colour of the keyboard focus ring.
  final Color focusColor;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Cursor on hover. Defaults to a click cursor when interactive.
  final MouseCursor? mouseCursor;

  /// Keeps keyboard focus, and the focus ring, while there is no callback, such as while a button is loading.
  final bool focusableWhenInactive;

  @override
  State<ArPressable> createState() => _ArPressableState();
}

class _ArPressableState extends State<ArPressable> with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  // Cached so that a gesture cancelled while the tree is torn down never reads the context.
  bool _reduceMotion = false;
  // False while deactivated, when setState is not allowed.
  bool _active = true;
  // Invalidates a pending release when a newer gesture starts.
  int _generation = 0;

  bool get _interactive => widget.onPressed != null || widget.onLongPress != null;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void activate() {
    super.activate();
    _active = true;
  }

  @override
  void deactivate() {
    _active = false;
    super.deactivate();
  }

  @override
  void didUpdateWidget(ArPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive) {
      _generation++;
      _pressed = false;
      _press.value = 0;
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  TickerFuture _animatePress(double target) {
    // Under reduced motion the scale stays put; state colours still change.
    if (_reduceMotion) return TickerFuture.complete();
    return _press.animateTo(target, duration: ArsenalMotion.press, curve: ArsenalMotion.easeOut);
  }

  void _down(TapDownDetails details) {
    _generation++;
    setState(() => _pressed = true);
    _animatePress(1);
  }

  // Lets the press-in finish before releasing, so a quick tap is still visible.
  void _up(TapUpDetails details) {
    final generation = _generation;
    _animatePress(1).then((_) {
      if (mounted && generation == _generation) _release();
    });
  }

  void _cancel() {
    _generation++;
    _release();
  }

  void _release() {
    if (!mounted || !_active || !_pressed) return;
    setState(() => _pressed = false);
    _animatePress(0);
  }

  void _setHovered(bool value) {
    if (mounted && _active && value != _hovered) setState(() => _hovered = value);
  }

  void _setFocused(bool value) {
    if (mounted && _active && value != _focused) setState(() => _focused = value);
  }

  Object? _activate(Intent intent) {
    widget.onPressed?.call();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _interactive;
    final focusable = interactive || widget.focusableWhenInactive;
    final states = <WidgetState>{
      if (!interactive) WidgetState.disabled,
      if (interactive && _hovered) WidgetState.hovered,
      if (focusable && _focused) WidgetState.focused,
      if (interactive && _pressed) WidgetState.pressed,
      if (widget.selected ?? false) WidgetState.selected,
    };

    var visual = widget.builder?.call(context, states) ?? widget.child!;
    if (widget.excludeChildSemantics ?? widget.semanticLabel != null) {
      visual = ExcludeSemantics(child: visual);
    }

    if (!interactive && widget.isButton != true) {
      if (widget.semanticLabel == null && widget.selected == null) return visual;
      return Semantics(container: true, label: widget.semanticLabel, selected: widget.selected, child: visual);
    }

    visual = ScaleTransition(
      scale: _press.drive(Tween<double>(begin: 1, end: widget.pressedScale)),
      child: CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused) ? _FocusRingPainter(widget.focusColor) : null,
        child: visual,
      ),
    );

    final minTapSize = widget.minTapSize;
    if (minTapSize != null) {
      visual = ConstrainedBox(
        constraints: BoxConstraints(minWidth: minTapSize.width, minHeight: minTapSize.height),
        child: Center(widthFactor: 1, heightFactor: 1, child: visual),
      );
    }

    return Semantics(
      container: true,
      button: widget.isButton ?? true,
      enabled: interactive,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress,
      child: FocusableActionDetector(
        enabled: focusable,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: widget.mouseCursor ?? (interactive ? SystemMouseCursors.click : SystemMouseCursors.basic),
        onShowHoverHighlight: _setHovered,
        onShowFocusHighlight: _setFocused,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: _activate),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: interactive ? _down : null,
          onTapUp: interactive ? _up : null,
          onTapCancel: interactive ? _cancel : null,
          onTap: widget.onPressed,
          onLongPress: widget.onLongPress,
          child: visual,
        ),
      ),
    );
  }
}

// Painted over the visual so focus never shifts layout; inset so it also reads on an accent fill.
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect((Offset.zero & size).deflate(3), paint);
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) => oldDelegate.color != color;
}
