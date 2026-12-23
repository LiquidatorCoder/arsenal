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

Future<void> _pump(WidgetTester tester, {double width = 390, double scale = 1, bool reduceMotion = false}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: arsenalDarkTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reduceMotion),
        child: child!,
      ),
      home: const ArExampleOperatorProfile(),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadArsenalFonts();
    await _loadIcons();
  });

  testWidgets('ar_example_operator_profile golden', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ArExampleOperatorProfile),
      matchesGoldenFile('goldens/ar_example_operator_profile.png'),
    );
  });

  testWidgets('recruit loads, then confirms', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('RECRUIT'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('RECRUITED'), findsOneWidget);
  });

  testWidgets('leaving while recruiting leaves no timer', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('RECRUIT'));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('specialisations toggle', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    bool selected() => tester.widget<ArChip>(find.widgetWithText(ArChip, 'Firmware')).selected;
    expect(selected(), isFalse);
    await tester.tap(find.text('Firmware'));
    await tester.pumpAndSettle();
    expect(selected(), isTrue);
  });

  testWidgets('message sheet sends once there is text', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('MESSAGE'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Meet at dock 7');
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ar_example_operator_profile_message.png'));
    await tester.tap(find.text('SEND'));
    await tester.pumpAndSettle();
    expect(find.text('Message sent to VECTOR_K'), findsOneWidget);
  });

  testWidgets('fits 320 wide at double text scale', (tester) async {
    await _pump(tester, width: 320, scale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1,247'), findsOneWidget);
    await expectLater(
      find.byType(ArExampleOperatorProfile),
      matchesGoldenFile('goldens/ar_example_operator_profile_large_text.png'),
    );
  });

  testWidgets('reduced motion needs no animation frames', (tester) async {
    await _pump(tester, reduceMotion: true);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
