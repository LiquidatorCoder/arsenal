import 'dart:math' as math;

import 'package:arsenal/colors.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// One labelled figure of an [ExampleStatStrip].
@immutable
class ExampleStat {
  /// Creates a figure.
  const ExampleStat({required this.label, required this.value, required this.color});

  /// Caption of the figure.
  final String label;

  /// The figure.
  final String value;

  /// Colour of the figure.
  final Color color;
}

/// Figures side by side, divided by hairlines. When they do not fit at the current text size they become rows of
/// label and value, so that nothing is scaled unevenly or truncated.
class ExampleStatStrip extends StatelessWidget {
  /// Creates a strip.
  const ExampleStatStrip({super.key, required this.stats});

  /// Figures, in order.
  final List<ExampleStat> stats;

  static const BorderSide _rule = BorderSide(color: ArsenalColors.border);

  static final TextStyle _label = ArsenalTypography.mono.copyWith(color: ArsenalColors.muted);

  double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _cell(ExampleStat stat, {required bool stacked}) {
    final label = Text(stat.label, style: _label);
    final value = Text(stat.value, style: ArsenalTypography.displayMedium.copyWith(color: stat.color));

    return Semantics(
      container: true,
      label: '${stat.label}: ${stat.value}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(ArsenalSpacing.md),
        child: stacked
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: ArsenalSpacing.sm,
                children: [
                  Expanded(child: label),
                  value,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: ArsenalSpacing.xs,
                children: [label, value],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth / stats.length - 2 * ArsenalSpacing.md;
        final widest = stats.fold<double>(
          0,
          (widest, stat) => math.max(
            widest,
            math.max(_width(context, stat.label, _label), _width(context, stat.value, ArsenalTypography.displayMedium)),
          ),
        );
        // One decision for the whole strip, so labels share a line and figures share a size.
        final stacked = widest > room;

        return stacked
            ? Table(
                border: const TableBorder(horizontalInside: _rule),
                children: [
                  for (final stat in stats) TableRow(children: [_cell(stat, stacked: true)]),
                ],
              )
            : Table(
                border: const TableBorder(verticalInside: _rule),
                children: [
                  TableRow(children: [for (final stat in stats) _cell(stat, stacked: false)]),
                ],
              );
      },
    );
  }
}
