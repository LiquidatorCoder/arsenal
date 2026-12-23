import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

enum _ArButtonVariant { primary, secondary, ghost }

/// The Arsenal button, in primary (filled), secondary (outlined) and ghost (text only) variants.
///
/// It fills a bounded width, hugs its label in an unbounded one and is at least
/// [ArsenalSpacing.buttonHeight] tall. A null [onPressed] renders it disabled.
class ArButton extends StatelessWidget {
  /// A filled accent button.
  const ArButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.icon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.loadingLabel = 'loading',
  }) : _variant = _ArButtonVariant.primary;

  /// An outlined accent button.
  const ArButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.icon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.loadingLabel = 'loading',
  }) : _variant = _ArButtonVariant.secondary;

  /// A borderless accent button.
  const ArButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.icon,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.loadingLabel = 'loading',
  }) : _variant = _ArButtonVariant.ghost;

  /// Button text, displayed uppercase.
  final String label;

  final _ArButtonVariant _variant;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Shows a spinner in place of the label and ignores taps.
  final bool isLoading;

  /// Forces the disabled state.
  final bool isDisabled;

  /// Fixed width, or null to size from the parent.
  final double? width;

  /// Optional leading icon.
  final IconData? icon;

  /// Accessible name. Defaults to [label].
  final String? semanticLabel;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Word announced after the label while loading; pass a translation to localise it.
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ArsenalTheme.of(context);
    final primary = _variant == _ArButtonVariant.primary;
    final disabled = isDisabled || (onPressed == null && !isLoading);
    final duration = ArsenalMotion.resolve(context, ArsenalMotion.fast);
    final release = ArsenalMotion.resolve(context, ArsenalMotion.press);
    final name = semanticLabel ?? label;

    var foreground = primary ? theme.onAccent : theme.accent;
    // Disabled controls are neutral: no accent anywhere.
    if (disabled) foreground = ArsenalColors.muted.withValues(alpha: 0.85);

    final button = ArPressable(
      onPressed: disabled || isLoading ? null : onPressed,
      isButton: true,
      semanticLabel: isLoading ? '$name, $loadingLabel' : name,
      focusColor: primary ? theme.onAccent : ArsenalColors.onBackground,
      focusNode: focusNode,
      autofocus: autofocus,
      focusableWhenInactive: isLoading && !isDisabled,
      // The fill carries the press; a scaling button reads as a card.
      pressedScale: 1,
      builder: (context, states) {
        final Color fill;
        if (primary) {
          if (disabled) {
            fill = ArsenalColors.surfaceVariant;
          } else if (states.contains(WidgetState.pressed)) {
            fill = Color.alphaBlend(Colors.black.withValues(alpha: 0.24), theme.accentStrong);
          } else if (states.contains(WidgetState.hovered)) {
            fill = Color.alphaBlend(Colors.white.withValues(alpha: 0.08), theme.accentStrong);
          } else {
            fill = theme.accentStrong;
          }
        } else {
          final double alpha = states.contains(WidgetState.pressed)
              ? 0.2
              : states.contains(WidgetState.hovered)
              ? 0.1
              : 0;
          fill = theme.accent.withValues(alpha: alpha);
        }

        final Border? border = switch (_variant) {
          _ArButtonVariant.primary => disabled ? Border.all(color: ArsenalColors.border) : null,
          _ArButtonVariant.secondary =>
            disabled ? Border.all(color: ArsenalColors.inactive) : Border.all(color: theme.accent, width: 1.5),
          _ArButtonVariant.ghost => null,
        };

        return AnimatedContainer(
          // Instant on the way down, eased on the way back.
          duration: states.contains(WidgetState.pressed) ? Duration.zero : release,
          curve: ArsenalMotion.easeOut,
          constraints: const BoxConstraints(minHeight: ArsenalSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.lg, vertical: ArsenalSpacing.sm),
          decoration: BoxDecoration(color: fill, border: border),
          child: Center(
            heightFactor: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Stays in the layout while loading so the button does not resize.
                AnimatedOpacity(opacity: isLoading ? 0 : 1, duration: duration, child: _content(foreground)),
                AnimatedSwitcher(
                  duration: duration,
                  child: isLoading
                      // Keeps the spinner's repaints to itself.
                      ? RepaintBoundary(
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(foreground),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );

    return width == null ? button : SizedBox(width: width, child: button);
  }

  Widget _content(Color foreground) {
    final text = Text(
      label.toUpperCase(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: ArsenalTypography.buttonLabel.copyWith(color: foreground),
    );
    if (icon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: ArsenalSpacing.iconSm, color: foreground),
        const SizedBox(width: ArsenalSpacing.sm),
        Flexible(child: text),
      ],
    );
  }
}
