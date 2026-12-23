import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// The Arsenal modal bottom sheet.
class ArBottomSheet {
  ArBottomSheet._();

  /// Shows [child] in a modal sheet, at most 90% of the screen high and kept above the keyboard.
  ///
  /// With [scrollable] the child is placed in a vertical scroll view; turn it off for a child that scrolls itself
  /// or needs a bounded height. The close button appears only with a [title] and when [isDismissible].
  /// When [isDismissible] is false the sheet cannot be dragged away either, whatever [enableDrag] says.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    bool isDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
    bool scrollable = true,
    bool showCloseButton = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: ArsenalColors.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      showDragHandle: false,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag && isDismissible,
      useRootNavigator: useRootNavigator,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(duration: ArsenalMotion.slow, reverseDuration: ArsenalMotion.standard),
      builder: (sheetContext) {
        final content = _ArBottomSheetContent(
          title: title,
          scrollable: scrollable,
          showCloseButton: showCloseButton && isDismissible,
          child: child,
        );
        if (ArsenalTheme.maybeOf(sheetContext) != null) return content;
        return Theme(data: arsenalDarkTheme, child: content);
      },
    );
  }
}

class _ArBottomSheetContent extends StatelessWidget {
  const _ArBottomSheetContent({
    required this.child,
    required this.scrollable,
    required this.showCloseButton,
    this.title,
  });

  final Widget child;
  final String? title;
  final bool scrollable;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
        child: Material(
          color: ArsenalColors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: ArsenalSpacing.md, bottom: ArsenalSpacing.sm),
                  child: Container(width: 40, height: 4, color: ArsenalColors.inactive),
                ),
              ),
              if (title != null) ...[
                _Header(title: title!, showCloseButton: showCloseButton),
                Container(height: 1, color: ArsenalColors.border),
              ],
              Flexible(child: scrollable ? SingleChildScrollView(primary: false, child: child) : child),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.showCloseButton});

  final String title;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    final closeLabel = MaterialLocalizations.of(context).closeButtonTooltip;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: ArsenalSpacing.md,
        end: showCloseButton ? ArsenalSpacing.xs : ArsenalSpacing.md,
        bottom: ArsenalSpacing.xs,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ArsenalSpacing.minTapTarget),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                header: true,
                label: title,
                excludeSemantics: true,
                // Capped like the app bar title, so a short screen keeps room for the content.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.34,
                  child: Text(
                    title.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ArsenalTypography.displayMedium.copyWith(fontSize: 28),
                  ),
                ),
              ),
            ),
            if (showCloseButton)
              Tooltip(
                message: closeLabel,
                excludeFromSemantics: true,
                child: ArPressable(
                  semanticLabel: closeLabel,
                  onPressed: () => Navigator.maybePop(context),
                  child: const SizedBox.square(
                    dimension: ArsenalSpacing.minTapTarget,
                    child: Icon(Icons.close, size: 20, color: ArsenalColors.muted),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
