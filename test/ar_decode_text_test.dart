import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

const _decode = ArDecodeText(text: 'VECTOR_K', style: ArsenalTypography.displayLarge, seed: 7);

bool _decoding(WidgetTester tester) =>
    tester.widget<Opacity>(find.descendant(of: find.byType(ArDecodeText), matching: find.byType(Opacity))).opacity == 0;

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_decode_text mid-decode golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const RepaintBoundary(
        child: ColoredBox(
          color: ArsenalColors.background,
          child: Padding(padding: EdgeInsets.all(16), child: _decode),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(_decoding(tester), isTrue);
    await expectLater(find.byType(RepaintBoundary).at(1), matchesGoldenFile('goldens/ar_decode_text.png'));
    await tester.pumpAndSettle();
  });

  testWidgets('reserves its size, keeps semantics and finishes', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Center(child: _decode)));
    final size = tester.getSize(find.byType(ArDecodeText));
    expect(_decoding(tester), isTrue);
    expect(find.bySemanticsLabel('VECTOR_K'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(_decoding(tester), isFalse);
    expect(tester.getSize(find.byType(ArDecodeText)), size);
    handle.dispose();
  });

  testWidgets('replays only when the text changes', (tester) async {
    Widget build(String text, Color color) => MaterialApp(
      home: ArDecodeText(
        text: text,
        style: TextStyle(color: color),
      ),
    );
    await tester.pumpWidget(build('ALPHA', Colors.white));
    await tester.pumpAndSettle();
    await tester.pumpWidget(build('ALPHA', Colors.red));
    expect(_decoding(tester), isFalse);
    await tester.pumpWidget(build('BRAVO 👩‍👩‍👧', Colors.red));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_decoding(tester), isTrue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion shows the final text', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(textDirection: TextDirection.ltr, child: _decode),
      ),
    );
    expect(_decoding(tester), isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
