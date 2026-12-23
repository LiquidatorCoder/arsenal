import 'dart:math' as math;

import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// The transparent Arsenal app bar: back button, uppercase title, action and an optional row below.
class ArAppBar extends StatelessWidget {
  /// Creates an app bar.
  const ArAppBar({
    super.key,
    this.title,
    this.action,
    this.bottom,
    this.showBackButton,
    this.padding = const EdgeInsets.symmetric(horizontal: ArsenalSpacing.md),
    this.onBack,
  });

  /// Page title — displayed UPPERCASE in displayMedium style.
  final String? title;

  /// Optional widget anchored to the right of the title row.
  final Widget? action;

  /// Optional slot below the title row (search bar, chip row, tabs).
  /// Rendered at full width; caller controls its own padding.
  final Widget? bottom;

  /// `true` = force show, `false` = force hide, `null` = auto (Navigator.canPop).
  final bool? showBackButton;

  /// Horizontal padding for the title row. Defaults to [ArsenalSpacing.md].
  final EdgeInsets padding;

  /// Replaces the default back behaviour, [Navigator.maybePop].
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final showBack = showBackButton ?? Navigator.canPop(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final startPadding = rtl ? padding.right : padding.left;
    final endPadding = rtl ? padding.left : padding.right;
    // Room inside the 44px back target, taken from the padding so the icon stays on the content edge.
    final backInset = showBack
        ? math.min((ArsenalSpacing.minTapTarget - ArsenalSpacing.iconSm) / 2, startPadding)
        : 0.0;

    // As much height as the row has at this text size, and no width limit for the action to stretch into.
    final actionHeight = math.max(
      ArsenalSpacing.appBarHeight,
      MediaQuery.textScalerOf(context).scale(ArsenalSpacing.appBarHeight),
    );
    final actionRoom = math.max(
      0.0,
      MediaQuery.sizeOf(context).width -
          (startPadding - backInset) -
          endPadding -
          (showBack ? ArsenalSpacing.minTapTarget : 0) -
          ArsenalSpacing.sm,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: startPadding - backInset, end: endPadding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: ArsenalSpacing.appBarHeight),
            child: Row(
              children: [
                if (showBack) _BackButton(inset: backInset, onBack: onBack),
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          container: true,
                          header: true,
                          label: title,
                          excludeSemantics: true,
                          // Already a display size, so it is capped like a platform app bar title.
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.34,
                            child: Text(
                              title!.toUpperCase(),
                              style: ArsenalTypography.displayMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                ),
                if (action != null) ...[
                  const SizedBox(width: ArsenalSpacing.sm),
                  // The action is laid out at its own width; only one wider than the bar is scaled to fit.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: actionRoom),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: actionHeight),
                        child: action,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (bottom != null) bottom!,
        Container(height: 1, color: ArsenalColors.border),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.inset, this.onBack});

  final double inset;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final label = Localizations.of<MaterialLocalizations>(context, MaterialLocalizations)?.backButtonTooltip ?? 'Back';

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: ArPressable(
        semanticLabel: label,
        onPressed: onBack ?? () => Navigator.maybePop(context),
        child: SizedBox.square(
          dimension: ArsenalSpacing.minTapTarget,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: inset),
            child: const Align(
              alignment: AlignmentDirectional.centerStart,
              child: Icon(Icons.arrow_back_ios_new, size: ArsenalSpacing.iconSm, color: ArsenalColors.onBackground),
            ),
          ),
        ),
      ),
    );
  }
}
