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
      home: const ArExampleMissionControl(),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadArsenalFonts();
    await _loadIcons();
  });

  testWidgets('ar_example_mission_control golden', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ArExampleMissionControl),
      matchesGoldenFile('goldens/ar_example_mission_control.png'),
    );
  });

  testWidgets('filters, shows the empty state and clears it', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').first);
    await tester.pumpAndSettle();
    expect(find.text('COLD RELAY'), findsOneWidget);
    expect(find.text('GHOST PROTOCOL'), findsNothing);
    await tester.tap(find.text('Failed'));
    await tester.pumpAndSettle();
    expect(find.text('NO FAILED MISSIONS'), findsOneWidget);
    await expectLater(
      find.byType(ArExampleMissionControl),
      matchesGoldenFile('goldens/ar_example_mission_control_empty.png'),
    );
    await tester.tap(find.text('CLEAR FILTER'));
    await tester.pumpAndSettle();
    expect(find.text('GHOST PROTOCOL'), findsOneWidget);
  });

  testWidgets('briefing sheet acts on the mission', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('GHOST PROTOCOL'));
    await tester.pumpAndSettle();
    expect(find.text('LEAD NX'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ar_example_mission_control_briefing.png'));
    await tester.tap(find.text('MARK COMPLETE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').first);
    await tester.pumpAndSettle();
    expect(find.text('GHOST PROTOCOL'), findsOneWidget);
  });

  testWidgets('navigation switches section', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('NETWORK'));
    await tester.pumpAndSettle();
    expect(find.text('CHANNEL OFFLINE'), findsOneWidget);
    await tester.tap(find.text('BACK TO OPERATIONS'));
    await tester.pumpAndSettle();
    expect(find.text('MISSION LOG'), findsOneWidget);
  });

  testWidgets('fits 320 wide at double text scale', (tester) async {
    await _pump(tester, width: 320, scale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(find.text('MISSION LOG'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion needs no animation frames', (tester) async {
    await _pump(tester, reduceMotion: true);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
