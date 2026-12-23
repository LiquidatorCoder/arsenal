import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:flutter/material.dart';

/// A sharp-cornered surface panel with a hairline border and an optional accent edge.
class ArCard extends StatelessWidget {
  /// Creates a panel. It is interactive when [onTap] is set.
  const ArCard({
    super.key,
    required this.child,
    this.accentEdge,
    this.padding = const EdgeInsets.all(ArsenalSpacing.md),
    this.onTap,
    this.semanticLabel,
  });

  /// Panel content.
  final Widget child;

  /// Colour of a thicker edge on the start side, or null for none.
  final Color? accentEdge;

  /// Space between the border and [child].
  final EdgeInsetsGeometry padding;

  /// Called when the card is activated.
  final VoidCallback? onTap;

  /// Accessible name. When set it replaces the semantics of [child], so leave it null if the card holds its own
  /// controls.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    const hairline = BorderSide(color: ArsenalColors.border);
    final edge = accentEdge;

    return ArPressable(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      pressedScale: 0.99,
      builder: (context, states) {
        final raised = states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed);
        return AnimatedContainer(
          duration: ArsenalMotion.resolve(context, ArsenalMotion.fast),
          curve: ArsenalMotion.easeOut,
          padding: padding,
          decoration: BoxDecoration(
            color: raised ? ArsenalColors.surfaceVariant : ArsenalColors.surface,
            border: const Border.fromBorderSide(hairline),
          ),
          // Painted over the panel, so an edge never shifts the content.
          foregroundDecoration: edge == null
              ? null
              : BoxDecoration(
                  border: BorderDirectional(start: BorderSide(color: edge, width: 3)),
                ),
          child: child,
        );
      },
    );
  }
}
