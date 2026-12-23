import 'package:arsenal/colors.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// The section heading of the example screens: a muted mono label over a hairline rule.
class ExampleSectionHeading extends StatelessWidget {
  /// Creates a heading.
  const ExampleSectionHeading(this.title, {super.key});

  /// Heading text.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ArsenalSpacing.sm,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: ArsenalTypography.monoHighlight.copyWith(color: ArsenalColors.muted)),
        ),
        Container(height: 1, color: ArsenalColors.border),
      ],
    );
  }
}
