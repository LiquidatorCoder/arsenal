import 'package:arsenal/colors.dart';
import 'package:arsenal/components/ar_pressable.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// One destination of an [ArBottomNav].
@immutable
class ArNavItem {
  /// Creates a destination.
  const ArNavItem({required this.icon, required this.label, required this.onTap, this.activeIcon, this.semanticLabel});

  /// Icon shown above the label.
  final IconData icon;

  /// Destination name, displayed uppercase.
  final String label;

  /// Called when the destination is activated.
  final VoidCallback onTap;

  /// Icon shown while this destination is selected. Defaults to [icon].
  final IconData? activeIcon;

  /// Accessible name. Defaults to [label].
  final String? semanticLabel;
}

/// The Arsenal bottom navigation bar, with an accent indicator that slides to the active destination.
class ArBottomNav extends StatelessWidget {
  /// Creates a navigation bar. An [activeIndex] outside [items] selects nothing.
  const ArBottomNav({super.key, required this.items, required this.activeIndex});

  /// Destinations, in order.
  final List<ArNavItem> items;

  /// Index of the selected destination.
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final count = items.length;
    final hasActive = activeIndex >= 0 && activeIndex < count;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: ArsenalColors.border),
        ColoredBox(
          color: ArsenalColors.background,
          child: SafeArea(
            top: false,
            // Same cap as platform tab bars: labels share a fixed width.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ArsenalSpacing.navHeight),
                child: Stack(
                  children: [
                    Row(
                      children: [
                        for (int i = 0; i < count; i++)
                          Expanded(
                            child: _ArNavItemWidget(item: items[i], index: i, count: count, isActive: i == activeIndex),
                          ),
                      ],
                    ),
                    if (hasActive)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedAlign(
                            duration: ArsenalMotion.resolve(context, ArsenalMotion.standard),
                            curve: ArsenalMotion.easeInOut,
                            alignment: AlignmentDirectional(count == 1 ? 0 : -1 + 2 * activeIndex / (count - 1), -1),
                            child: FractionallySizedBox(
                              widthFactor: 1 / count,
                              child: Center(
                                heightFactor: 1,
                                child: Container(width: 32, height: 2, color: ArsenalTheme.of(context).accent),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArNavItemWidget extends StatelessWidget {
  const _ArNavItemWidget({required this.item, required this.index, required this.count, required this.isActive});

  final ArNavItem item;
  final int index;
  final int count;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final accent = ArsenalTheme.of(context).accent;
    final position = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    )?.tabLabel(tabIndex: index + 1, tabCount: count);

    return ArPressable(
      onPressed: item.onTap,
      selected: isActive,
      semanticLabel: [item.semanticLabel ?? item.label, ?position].join('\n'),
      builder: (context, states) {
        final color = isActive
            ? accent
            : states.contains(WidgetState.hovered)
            ? ArsenalColors.onSurface
            : ArsenalColors.muted;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ArsenalSpacing.navHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ArsenalSpacing.xs, vertical: ArsenalSpacing.sm),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: color),
              duration: ArsenalMotion.resolve(context, ArsenalMotion.fast),
              builder: (context, value, _) => Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isActive ? item.activeIcon ?? item.icon : item.icon, size: ArsenalSpacing.iconMd, color: value),
                  const SizedBox(height: ArsenalSpacing.xs),
                  Text(
                    item.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ArsenalTypography.label.copyWith(color: value),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
