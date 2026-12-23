import 'package:arsenal/colors.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:flutter/material.dart';

/// A step indicator: completed steps are tinted, the current one is wide and the rest are hollow.
class ArProgressSteps extends StatelessWidget {
  /// Creates an indicator. [current] is zero-based: below zero nothing is started, and from [total] on every
  /// step is completed.
  const ArProgressSteps({super.key, required this.total, required this.current, this.semanticLabel, this.color});

  /// Colour of the active and completed steps. Defaults to the theme accent.
  final Color? color;

  /// Number of steps. Nothing is drawn when it is not positive.
  final int total;

  /// Zero-based index of the active step.
  final int current;

  /// Accessible description. Defaults to "Step x of y".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (total <= 0) return const SizedBox.shrink();
    final accent = color ?? ArsenalTheme.of(context).accent;
    final duration = ArsenalMotion.resolve(context, ArsenalMotion.standard);

    return Semantics(
      container: true,
      label: semanticLabel ?? 'Step ${(current + 1).clamp(0, total)} of $total',
      // Shrinks long sequences instead of overflowing.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ArsenalSpacing.xs,
          children: List.generate(total, (index) {
            final fill = index == current
                ? accent
                : index < current
                ? accent.withValues(alpha: 0.7)
                : null;
            return AnimatedContainer(
              duration: duration,
              curve: ArsenalMotion.easeInOut,
              width: index == current ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: fill ?? Colors.transparent,
                border: Border.all(color: ArsenalColors.muted.withValues(alpha: fill == null ? 1 : 0)),
              ),
            );
          }),
        ),
      ),
    );
  }
}
