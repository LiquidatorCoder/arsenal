import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

/// A titled group of demos.
class Section extends StatelessWidget {
  const Section({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ArsenalSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ArsenalSpacing.sm,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: ArsenalTypography.monoHighlight.copyWith(color: ArsenalColors.muted)),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}
