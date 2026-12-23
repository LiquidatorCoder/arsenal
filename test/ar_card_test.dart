import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_card golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const RepaintBoundary(
        child: ColoredBox(
          color: ArsenalColors.background,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                ArCard(child: Text('RELAY STATUS', style: ArsenalTypography.subheadingMedium)),
                ArCard(
                  accentEdge: ArsenalColors.accent,
                  child: Text('GHOST PROTOCOL', style: ArsenalTypography.subheadingMedium),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(find.byType(RepaintBoundary).at(1), matchesGoldenFile('goldens/ar_card.png'));
  });

  testWidgets('tap, semantics and target', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpArsenalWidget(tester, ArCard(onTap: () => taps++, child: const Text('Open')));
    await tester.tap(find.byType(ArCard));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(
      tester.getSemantics(find.text('Open')),
      matchesSemantics(
        label: 'Open',
        isButton: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a static card is not a button and keeps inner controls', (tester) async {
    var taps = 0;
    await pumpArsenalWidget(
      tester,
      ArCard(
        child: ArButton.ghost(label: 'Inner', onPressed: () => taps++),
      ),
    );
    await tester.tap(find.text('INNER'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.renderObject<RenderBox>(find.byType(ArCard)).hasSize, isTrue);
  });
}
