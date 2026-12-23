import 'package:arsenal/colors.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// A small status or category badge.
class ArTag extends StatelessWidget {
  /// Creates a tag.
  const ArTag({super.key, required this.label, this.color, this.icon});

  /// Tag text, displayed uppercase.
  final String label;

  /// Text, border and tint colour. Defaults to the theme accent.
  final Color? color;

  /// Optional leading icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? ArsenalTheme.of(context).accent;
    final text = Text(
      label.toUpperCase(),
      semanticsLabel: label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ArsenalTypography.monoHighlight.copyWith(color: effectiveColor, fontSize: 11),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.sm, vertical: ArsenalSpacing.xs),
      decoration: BoxDecoration(
        // Opaque, so the text contrast does not depend on what is behind the tag.
        color: Color.alphaBlend(effectiveColor.withValues(alpha: 0.12), ArsenalColors.background),
        border: Border.all(color: effectiveColor.withValues(alpha: 0.5)),
      ),
      child: icon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 12, color: effectiveColor),
                const SizedBox(width: ArsenalSpacing.xs),
                Flexible(child: text),
              ],
            ),
    );
  }
}
