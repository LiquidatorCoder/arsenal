import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_chip unselected golden', (tester) async {
    await pumpArsenalWidget(tester, const ArChip(label: 'Cyberpunk'));
    await expectLater(find.byType(ArChip), matchesGoldenFile('goldens/ar_chip_unselected.png'));
  });

  testWidgets('ar_chip selected golden', (tester) async {
    await pumpArsenalWidget(tester, const ArChip(label: 'Cyberpunk', selected: true));
    await expectLater(find.byType(ArChip), matchesGoldenFile('goldens/ar_chip_selected.png'));
  });

  testWidgets('ar_chip row in a Wrap golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      RepaintBoundary(
        key: const Key('wrap'),
        child: SizedBox(
          width: 320,
          child: Wrap(
            spacing: 8,
            children: [
              ArChip(label: 'All', selected: true, onTap: () {}),
              ArChip(label: 'Wallpapers', onTap: () {}),
              ArChip(label: 'Setups', onTap: () {}),
              ArChip(label: 'Icon packs', onTap: () {}),
              const ArChip(label: 'Cyberpunk'),
              const ArChip(label: 'Noir'),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byKey(const Key('wrap')), matchesGoldenFile('goldens/ar_chip_wrap.png'));
  });

  /// The painted chip, as opposed to the space its parent gives it.
  Finder visual(String label) => find.ancestor(of: find.text(label), matching: find.byType(AnimatedContainer));

  testWidgets('hugs its label in a Wrap and a stretching Column', (tester) async {
    await pumpArsenalWidget(
      tester,
      const Wrap(
        children: [
          ArChip(label: 'One'),
          ArChip(label: 'Two'),
        ],
      ),
    );
    expect(tester.getSize(visual('One')).width, lessThan(100));
    expect(tester.getTopLeft(visual('One')).dy, tester.getTopLeft(visual('Two')).dy);

    await pumpArsenalWidget(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [ArChip(label: 'One', onTap: () {})],
      ),
    );
    expect(tester.getSize(visual('One')).width, lessThan(100));
  });

  testWidgets('keeps the same width when selected', (tester) async {
    await pumpArsenalWidget(tester, ArChip(label: 'Cyberpunk', onTap: () {}));
    final off = tester.getSize(visual('Cyberpunk'));
    await pumpArsenalWidget(tester, ArChip(label: 'Cyberpunk', selected: true, onTap: () {}));
    await tester.pumpAndSettle();
    expect(tester.getSize(visual('Cyberpunk')), off);
  });

  testWidgets('is one node with button and selected flags', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, ArChip(label: 'Noir', selected: true, onTap: () {}));
    expect(find.semantics.byAction(SemanticsAction.tap), findsOne);
    expect(find.bySemanticsLabel('Noir'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Noir')),
      isSemantics(label: 'Noir', isButton: true, isEnabled: true, isSelected: true, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('a chip without onTap is not a button', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArChip(label: 'Noir', selected: true));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Noir')),
      isSemantics(label: 'Noir', isButton: false, isSelected: true, hasTapAction: false),
    );
    handle.dispose();
  });

  testWidgets('the tap target is 44 high unless shrinkWrap is asked for', (tester) async {
    var taps = 0;
    await pumpArsenalWidget(tester, ArChip(label: 'Noir', onTap: () => taps++));
    final shown = tester.getRect(visual('Noir'));
    expect(shown.height, lessThan(44));
    await tester.tapAt(shown.topCenter - const Offset(0, 4));
    await tester.tapAt(shown.bottomCenter + const Offset(0, 4));
    expect(taps, 2);

    await pumpArsenalWidget(
      tester,
      ArChip(label: 'Noir', tapTargetSize: MaterialTapTargetSize.shrinkWrap, onTap: () {}),
    );
    expect(tester.getSize(find.byType(ArChip)).height, tester.getSize(visual('Noir')).height);
  });

  testWidgets('Enter and Space activate a focused chip', (tester) async {
    var taps = 0;
    await pumpArsenalWidget(tester, ArChip(label: 'Noir', autofocus: true, onTap: () => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('reduced motion changes colour in one frame', (tester) async {
    await pumpArsenalWidget(tester, ArChip(label: 'Noir', onTap: () {}), reducedMotion: true);
    await pumpArsenalWidget(tester, ArChip(label: 'Noir', selected: true, onTap: () {}), reducedMotion: true);
    expect(tester.binding.hasScheduledFrame, isFalse);
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: visual('Noir'), matching: find.byType(DecoratedBox)).first,
    );
    expect((box.decoration as BoxDecoration).color, ArsenalColors.accentStrong);
  });

  testWidgets('a long label is ellipsised at 320px and 2.0 text scale', (tester) async {
    await pumpArsenalWidget(
      tester,
      ArChip(label: 'An unreasonably long filter name that cannot possibly fit', icon: Icons.tag, onTap: () {}),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final text = find.textContaining('unreasonably');
    expect(tester.widget<Text>(text).overflow, TextOverflow.ellipsis);
    final chip = tester.getRect(find.byType(ArChip));
    expect(chip.width, lessThanOrEqualTo(320));
    expect(tester.getRect(text).bottom, lessThanOrEqualTo(chip.bottom));
  });
}
