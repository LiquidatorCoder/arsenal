import 'dart:io';

import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

Future<void> _loadIcons() async {
  final path = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final bytes = File(path).readAsBytesSync();
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

void main() {
  setUpAll(() async {
    await loadArsenalFonts();
    await _loadIcons();
  });

  testWidgets('ar_text_field golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const RepaintBoundary(
        child: Material(
          color: ArsenalColors.background,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ArTextField(label: 'Callsign', hint: 'VECTOR_K', helper: 'Visible to your squad'),
                ArTextField(label: 'Passkey', hint: 'Required', obscureText: true),
                ArTextField(label: 'Sector', errorText: 'Sector does not exist'),
                ArTextField(label: 'Locked', hint: 'Read only', enabled: false),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(RepaintBoundary).at(1), matchesGoldenFile('goldens/ar_text_field.png'));
  });

  testWidgets('the label names the field exactly once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArTextField(label: 'Callsign'));
    final node = tester.getSemantics(find.byType(EditableText));
    expect('Callsign'.allMatches(node.label).length, 1);
    expect(find.bySemanticsLabel(RegExp('callsign', caseSensitive: false)), findsOneWidget);
    handle.dispose();
  });

  testWidgets('password toggle reveals the text', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArTextField(label: 'Passkey', obscureText: true));
    var field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    await tester.tap(find.bySemanticsLabel('Show password'));
    await tester.pumpAndSettle();
    field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isFalse);
    expect(field.autocorrect, isFalse);
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('error is announced and input is reported', (tester) async {
    final handle = tester.ensureSemantics();
    var value = '';
    await pumpArsenalWidget(tester, ArTextField(label: 'Sector', errorText: 'Bad sector', onChanged: (v) => value = v));
    await tester.enterText(find.byType(TextField), '9-A');
    await tester.pumpAndSettle();
    expect(value, '9-A');
    expect(tester.getSemantics(find.text('Bad sector')), isSemantics(isLiveRegion: true));
    handle.dispose();
  });

  testWidgets('a secret field never rewrites dashes or quotes, even while revealed', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArTextField(label: 'Passkey', obscureText: true));
    await tester.tap(find.bySemanticsLabel('Show password'));
    await tester.pumpAndSettle();
    var field = tester.widget<TextField>(find.byType(TextField));
    expect(field.smartDashesType, SmartDashesType.disabled);
    expect(field.smartQuotesType, SmartQuotesType.disabled);

    await pumpArsenalWidget(tester, const ArTextField(label: 'Callsign'));
    field = tester.widget<TextField>(find.byType(TextField));
    expect(field.smartDashesType, SmartDashesType.enabled);
    expect(field.smartQuotesType, SmartQuotesType.enabled);
    handle.dispose();
  });
}
