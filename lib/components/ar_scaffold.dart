import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_app_bar.dart';
import 'package:arsenal/components/ar_bottom_nav.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The root of an Arsenal screen: background glow, corner brackets, app bar, body and bottom areas.
///
/// Keeps the app's theme when it is an Arsenal theme, and applies [arsenalDarkTheme] otherwise.
class ArScaffold extends StatelessWidget {
  /// Creates an Arsenal screen.
  const ArScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.navBar,
    this.bottomBar,
    this.padding = const EdgeInsets.all(ArsenalSpacing.md),
    this.gradient = true,
    this.showCornerBrackets = true,
    this.resizeToAvoidBottomInset,
  });

  /// Main scrollable / flexible body content.
  final Widget child;

  /// Optional transparent app bar rendered above [child].
  final ArAppBar? appBar;

  /// Optional bottom navigation bar, placed in [Scaffold.bottomNavigationBar].
  final ArBottomNav? navBar;

  /// Pinned above the bottom safe-area edge. Receives the same horizontal
  /// padding as [child]. Typical use: primary + ghost buttons.
  final Widget? bottomBar;

  /// Padding applied around [child] and [bottomBar].
  /// Defaults to [ArsenalSpacing.md] (16 px) on all sides.
  final EdgeInsets padding;

  /// Show the radial background glow.
  /// Set to false for full-screen media or custom backgrounds.
  final bool gradient;

  /// Show the ⌐ bracket top-left and ¬ bracket bottom-right around the body.
  final bool showCornerBrackets;

  /// Passed to [Scaffold.resizeToAvoidBottomInset].
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final ambient = Theme.of(context);
    final theme = ambient.extension<ArsenalTheme>() == null ? arsenalDarkTheme : ambient;

    Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(padding: padding, child: child),
        ),
        if (bottomBar != null)
          Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right, bottom: padding.bottom),
            child: bottomBar,
          ),
      ],
    );
    // Behind the content, so a bracket never crosses it.
    body = CustomPaint(painter: showCornerBrackets ? const _BracketPainter() : null, child: body);

    return Theme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: ArsenalColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: ArsenalColors.background,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          // In the Scaffold slot the keyboard covers the bar, and the body does not see its safe area.
          bottomNavigationBar: navBar,
          body: Stack(
            children: [
              // ── Background ───────────────────────────────────────────────
              if (gradient) _ArGradientBackground(glow: theme.extension<ArsenalTheme>()!.glow),

              // ── Content + bottom bar ─────────────────────────────────────
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (appBar != null) appBar!,
                    Expanded(child: body),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Background gradient ──────────────────────────────────────────────────────

class _ArGradientBackground extends StatelessWidget {
  const _ArGradientBackground({required this.glow});

  final Color glow;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  // The radius is a fraction of the shortest side; this reaches black at 55% of the height.
                  radius: side > 0 ? 0.55 * constraints.maxHeight / side : 0.55,
                  colors: [glow, ArsenalColors.background],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Corner brackets ──────────────────────────────────────────────────────────

class _BracketPainter extends CustomPainter {
  const _BracketPainter();

  static const double _arm = 12;
  static const double _margin = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ArsenalColors.inactive
      ..isAntiAlias = false;

    // Filled 1px bars rather than strokes, so the lines land on whole pixels.
    const near = _margin;
    final right = size.width - _margin;
    final bottom = size.height - _margin;

    // Top-left ⌐
    canvas
      ..drawRect(const Rect.fromLTWH(near, near, _arm, 1), paint)
      ..drawRect(const Rect.fromLTWH(near, near, 1, _arm), paint)
      // Bottom-right ¬
      ..drawRect(Rect.fromLTWH(right - _arm, bottom - 1, _arm, 1), paint)
      ..drawRect(Rect.fromLTWH(right - 1, bottom - _arm, 1, _arm), paint);
  }

  @override
  bool shouldRepaint(_BracketPainter oldDelegate) => false;
}
