import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_tag default accent golden', (tester) async {
    await pumpArsenalWidget(tester, const ArTag(label: 'Arsenal'));
    await expectLater(find.byType(ArTag), matchesGoldenFile('goldens/ar_tag.png'));
  });

  testWidgets('ar_tag custom color golden', (tester) async {
    await pumpArsenalWidget(tester, const ArTag(label: 'Error', color: ArsenalColors.error));
    await expectLater(find.byType(ArTag), matchesGoldenFile('goldens/ar_tag_custom_color.png'));
  });

  testWidgets('a long label with an icon is ellipsised at 320px and 2.0 text scale', (tester) async {
    await pumpArsenalWidget(
      tester,
      const ArTag(label: 'Signal degraded across every relay in the sector', icon: Icons.warning),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.textContaining('SIGNAL')).overflow, TextOverflow.ellipsis);
    expect(tester.getSize(find.byType(ArTag)).width, lessThanOrEqualTo(320));
  });

  testWidgets('follows a rebranded theme and is announced in its original casing', (tester) async {
    final handle = tester.ensureSemantics();
    const accent = Color(0xFF00E5FF);
    await pumpArsenalWidget(
      tester,
      const ArTag(label: 'Verified'),
      theme: arsenalTheme(accent: accent),
    );
    expect(tester.widget<Text>(find.text('VERIFIED')).style!.color, accent);
    expect(find.bySemanticsLabel('Verified'), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
