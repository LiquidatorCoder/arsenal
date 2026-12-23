import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// A sharp-cornered filter or selection chip that hugs its label.
class ArChip extends StatelessWidget {
  /// Creates a chip. It is interactive when [onTap] is set.
  const ArChip({
    super.key,
    required this.label,
    this.onTap,
    this.selected = false,
    this.icon,
    this.semanticLabel,
    this.tapTargetSize,
    this.focusNode,
    this.autofocus = false,
  });

  /// Chip text.
  final String label;

  /// Called when activated.
  final VoidCallback? onTap;

  /// Whether the chip is filled with the accent.
  final bool selected;

  /// Optional leading icon.
  final IconData? icon;

  /// Accessible name. Defaults to [label].
  final String? semanticLabel;

  /// [MaterialTapTargetSize.padded] (the default) makes an interactive chip's hit area
  /// [ArsenalSpacing.minTapTarget] high; [MaterialTapTargetSize.shrinkWrap] keeps it at the visible size.
  final MaterialTapTargetSize? tapTargetSize;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = ArsenalTheme.of(context);
    final foreground = selected ? theme.onAccent : ArsenalColors.onSurface;

    // Align with size factors keeps the chip at label width under tight parents.
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: ArPressable(
        onPressed: onTap,
        selected: selected,
        semanticLabel: semanticLabel ?? label,
        minTapSize: tapTargetSize == MaterialTapTargetSize.shrinkWrap
            ? null
            : const Size.square(ArsenalSpacing.minTapTarget),
        focusColor: selected ? theme.onAccent : ArsenalColors.onBackground,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, states) {
          var fill = selected ? theme.accentStrong : ArsenalColors.surface;
          if (states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed)) {
            fill = selected
                ? Color.alphaBlend(Colors.white.withValues(alpha: 0.08), theme.accentStrong)
                : ArsenalColors.surfaceVariant;
          }
          return AnimatedContainer(
            duration: ArsenalMotion.resolve(context, ArsenalMotion.fast),
            curve: ArsenalMotion.easeOut,
            constraints: const BoxConstraints(minHeight: ArsenalSpacing.chipHeight),
            padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.md, vertical: ArsenalSpacing.xs),
            // The border is kept when selected so the width does not jump.
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: selected ? theme.accentStrong : ArsenalColors.border),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 14, color: foreground),
                    const SizedBox(width: ArsenalSpacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ArsenalTypography.label.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
