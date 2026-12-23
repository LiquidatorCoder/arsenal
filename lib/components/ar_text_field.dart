import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A text field with a label above it, styled by the Arsenal input theme.
class ArTextField extends StatefulWidget {
  /// Creates a text field.
  const ArTextField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.showPasswordLabel = 'Show password',
    this.hidePasswordLabel = 'Hide password',
  });

  /// Name of the field, displayed uppercase above it.
  final String label;

  /// Placeholder shown while empty.
  final String? hint;

  /// Supporting text below the field.
  final String? helper;

  /// Error below the field; replaces [helper] and is announced when it appears.
  final String? errorText;

  /// Hides the text and adds a show/hide toggle.
  final bool obscureText;

  /// Icon inside the start of the field.
  final IconData? prefixIcon;

  /// Widget inside the end of the field.
  final Widget? suffix;

  /// Controls the text.
  final TextEditingController? controller;

  /// Controls focus.
  final FocusNode? focusNode;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not edited.
  final bool readOnly;

  /// Visible lines; null grows without limit. Ignored when [obscureText] is set.
  final int? maxLines;

  /// Maximum number of characters.
  final int? maxLength;

  /// Keyboard layout.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Automatic capitalisation.
  final TextCapitalization textCapitalization;

  /// Autofill categories.
  final Iterable<String>? autofillHints;

  /// Input restrictions.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Accessible name of the toggle while the text is hidden.
  final String showPasswordLabel;

  /// Accessible name of the toggle while the text is visible.
  final String hidePasswordLabel;

  @override
  State<ArTextField> createState() => _ArTextFieldState();
}

class _ArTextFieldState extends State<ArTextField> {
  bool _hidden = true;

  Widget? _suffix() {
    if (!widget.obscureText) return widget.suffix;
    final label = _hidden ? widget.showPasswordLabel : widget.hidePasswordLabel;
    final toggle = Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: ArPressable(
        semanticLabel: label,
        onPressed: widget.enabled ? () => setState(() => _hidden = !_hidden) : null,
        isButton: true,
        child: SizedBox.square(
          dimension: ArsenalSpacing.minTapTarget,
          child: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: ArsenalColors.muted,
          ),
        ),
      ),
    );
    if (widget.suffix == null) return toggle;
    return Row(mainAxisSize: MainAxisSize.min, children: [widget.suffix!, toggle]);
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.errorText;
    final labelColor = error != null
        ? ArsenalColors.error
        : widget.enabled
        ? ArsenalColors.onSurface
        : ArsenalColors.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The field itself carries the name.
        ExcludeSemantics(
          child: Text(
            widget.label.toUpperCase(),
            style: ArsenalTypography.label.copyWith(color: labelColor, letterSpacing: 1),
          ),
        ),
        const SizedBox(height: ArsenalSpacing.xs),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            obscureText: widget.obscureText && _hidden,
            autocorrect: !widget.obscureText,
            enableSuggestions: !widget.obscureText,
            // A secret must arrive as typed, also while it is revealed.
            smartDashesType: widget.obscureText ? SmartDashesType.disabled : null,
            smartQuotesType: widget.obscureText ? SmartQuotesType.disabled : null,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            maxLength: widget.maxLength,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.enabled ? widget.autofillHints : null,
            inputFormatters: widget.inputFormatters,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            autofocus: widget.autofocus,
            style: ArsenalTypography.body.copyWith(color: widget.enabled ? null : ArsenalColors.muted),
            decoration: InputDecoration(
              hintText: widget.hint,
              helperText: widget.helper,
              helperMaxLines: 3,
              error: error == null
                  ? null
                  : Semantics(
                      liveRegion: true,
                      child: Text(error, style: ArsenalTypography.label.copyWith(color: ArsenalColors.error)),
                    ),
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Icon(widget.prefixIcon, size: 20, color: ArsenalColors.muted),
              suffixIcon: _suffix(),
            ),
          ),
        ),
      ],
    );
  }
}
