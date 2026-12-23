import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';

import 'demos.dart';
import 'section.dart';

const List<(String, Color)> _accents = [
  ('Crimson', ArsenalColors.accent),
  ('Cyan', ArsenalColors.info),
  ('Amber', ArsenalColors.warning),
  ('Green', ArsenalColors.success),
];

/// Every component and its states.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key, required this.navBar, required this.accent, required this.onAccentChanged});

  final ArBottomNav navBar;
  final Color accent;
  final ValueChanged<Color> onAccentChanged;

  @override
  Widget build(BuildContext context) {
    return ArScaffold(
      padding: EdgeInsets.zero,
      appBar: const ArAppBar(
        title: 'Arsenal',
        showBackButton: false,
        action: ArTag(label: 'v0.2.0'),
      ),
      navBar: navBar,
      // Not a lazy list: demo state must survive scrolling.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ArsenalSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Section(
              title: 'ACCENT',
              children: [
                Wrap(
                  spacing: ArsenalSpacing.sm,
                  children: [
                    for (final (name, color) in _accents)
                      ArChip(label: name, selected: accent == color, onTap: () => onAccentChanged(color)),
                  ],
                ),
              ],
            ),
            const Section(
              title: 'TYPE',
              children: [
                Text('HERO 48', style: ArsenalTypography.hero),
                Text('DISPLAY 32', style: ArsenalTypography.displayMedium),
                Text('Body: sharp, technical, dense.', style: ArsenalTypography.body),
                Text('STATUS 02:14:33', style: ArsenalTypography.monoHighlight),
              ],
            ),
            Section(
              title: 'BUTTONS',
              children: [
                ArButton.primary(label: 'Primary', onPressed: () {}),
                ArButton.secondary(label: 'Secondary', onPressed: () {}),
                ArButton.ghost(label: 'Ghost', onPressed: () {}),
                const ArButton.primary(label: 'Disabled'),
                const LoadingDemo(),
              ],
            ),
            const Section(title: 'CHIPS', children: [ChipDemo()]),
            const Section(
              title: 'TAGS',
              children: [
                Wrap(
                  spacing: ArsenalSpacing.sm,
                  runSpacing: ArsenalSpacing.sm,
                  children: [
                    ArTag(label: 'Live'),
                    ArTag(label: 'Online', color: ArsenalColors.success),
                    ArTag(label: 'Standby', color: ArsenalColors.warning),
                    ArTag(label: 'Critical', color: ArsenalColors.error, icon: Icons.bolt),
                  ],
                ),
              ],
            ),
            const Section(
              title: 'AVATARS',
              children: [
                Wrap(
                  spacing: ArsenalSpacing.md,
                  runSpacing: ArsenalSpacing.md,
                  children: [
                    ArAvatar(initials: 'VK', size: ArsenalSpacing.avatarLg),
                    ArAvatar(size: ArsenalSpacing.avatarLg),
                    ArAvatar(
                      imageUrl: 'https://picsum.photos/seed/arsenal/256',
                      initials: 'NX',
                      size: ArsenalSpacing.avatarLg,
                      semanticLabel: 'Network photo',
                    ),
                    ArAvatar(imageUrl: 'https://picsum.photos/missing', initials: 'RZ', size: ArsenalSpacing.avatarLg),
                  ],
                ),
              ],
            ),
            Section(
              title: 'CARDS',
              children: [
                const ArCard(child: Text('Static panel', style: ArsenalTypography.body)),
                ArCard(
                  accentEdge: ArsenalTheme.of(context).accent,
                  onTap: () => ArBottomSheet.show<void>(
                    context,
                    title: 'BRIEFING',
                    child: const Padding(
                      padding: EdgeInsets.all(ArsenalSpacing.md),
                      child: Text('Relay 9-Alpha is holding. Next window at 02:14.', style: ArsenalTypography.body),
                    ),
                  ),
                  child: const Text('Tap for the bottom sheet', style: ArsenalTypography.body),
                ),
              ],
            ),
            const Section(title: 'TEXT FIELDS', children: [FieldDemo()]),
            const Section(title: 'PROGRESS', children: [ProgressDemo()]),
            const Section(title: 'MOTION', children: [MotionDemo()]),
            const Section(title: 'MATERIAL WIDGETS', children: [MaterialDemo()]),
          ],
        ),
      ),
    );
  }
}
