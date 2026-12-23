import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_app_bar_title_only golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(width: 390, height: 120, child: ArAppBar(title: 'Arsenal', showBackButton: false)),
    );
    await expectLater(find.byType(ArAppBar), matchesGoldenFile('goldens/ar_app_bar_title_only.png'));
  });

  testWidgets('ar_app_bar_with_action golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(
        width: 390,
        height: 120,
        child: ArAppBar(
          title: 'Arsenal',
          showBackButton: false,
          action: ArTag(label: 'SIGNAL: STABLE'),
        ),
      ),
    );
    await expectLater(find.byType(ArAppBar), matchesGoldenFile('goldens/ar_app_bar_with_action.png'));
  });

  testWidgets('ar_app_bar_with_bottom golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(
        width: 390,
        height: 160,
        child: ArAppBar(
          title: 'Arsenal',
          showBackButton: false,
          action: ArTag(label: 'SIGNAL: STABLE'),
          bottom: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ArChip(label: 'All'),
                SizedBox(width: 8),
                ArChip(label: 'Wallpapers'),
                SizedBox(width: 8),
                ArChip(label: 'Setups'),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(find.byType(ArAppBar), matchesGoldenFile('goldens/ar_app_bar_with_bottom.png'));
  });

  testWidgets('ar_app_bar back button and action golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(
        width: 390,
        height: 120,
        child: ArAppBar(
          title: 'Arsenal',
          showBackButton: true,
          action: ArTag(label: 'LIVE'),
        ),
      ),
    );
    await expectLater(find.byType(ArAppBar), matchesGoldenFile('goldens/ar_app_bar_back_and_action.png'));
  });

  group('layout', () {
    testWidgets('action sits flush against the right padding', (tester) async {
      await pumpArsenalWidget(
        tester,
        const ArAppBar(
          title: 'A',
          showBackButton: false,
          action: SizedBox(key: Key('action'), width: 40, height: 20),
        ),
      );
      final bar = tester.getRect(find.byType(ArAppBar));
      expect(tester.getRect(find.byKey(const Key('action'))).right, moreOrLessEquals(bar.right - 16, epsilon: 0.5));
    });

    testWidgets('asymmetric padding honours left and right separately', (tester) async {
      await pumpArsenalWidget(
        tester,
        const ArAppBar(
          title: 'A',
          showBackButton: false,
          padding: EdgeInsets.only(left: 40, right: 8),
          action: SizedBox(key: Key('action'), width: 40, height: 20),
        ),
      );
      final bar = tester.getRect(find.byType(ArAppBar));
      expect(tester.getRect(find.text('A')).left, moreOrLessEquals(bar.left + 40, epsilon: 0.5));
      expect(tester.getRect(find.byKey(const Key('action'))).right, moreOrLessEquals(bar.right - 8, epsilon: 0.5));
    });

    testWidgets('grows with the text scale instead of clipping the title', (tester) async {
      await pumpArsenalWidget(tester, const ArAppBar(title: 'Arsenal', showBackButton: false), textScale: 2);
      final bar = tester.getRect(find.byType(ArAppBar));
      final title = tester.getRect(find.text('ARSENAL'));
      expect(bar.height, greaterThan(53));
      expect(title.top, greaterThanOrEqualTo(bar.top));
      expect(title.bottom, lessThanOrEqualTo(bar.bottom));
    });

    testWidgets('a long title and wide action fit at 320px and 2.0 text scale', (tester) async {
      await pumpArsenalWidget(
        tester,
        const ArAppBar(
          title: 'A very long operator profile title',
          showBackButton: true,
          action: ArTag(label: 'SIGNAL: EXTREMELY STABLE'),
        ),
        surface: const Size(320, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('back button', () {
    Future<void> pushSecond(WidgetTester tester, Widget page) async {
      await pumpArsenalApp(tester, const Scaffold(body: Text('HOME')));
      tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute<void>(builder: (_) => page));
      await tester.pumpAndSettle();
    }

    testWidgets('has a 44x44 target and a localized label', (tester) async {
      final handle = tester.ensureSemantics();
      await pushSecond(tester, const Scaffold(body: ArAppBar(title: 'Second')));
      final target = find.byType(ArPressable);
      expect(tester.getSize(target).width, greaterThanOrEqualTo(44));
      expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Back')),
        isSemantics(label: 'Back', isButton: true, isEnabled: true, hasTapAction: true),
      );
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('a tap at the corner of the target goes back', (tester) async {
      await pushSecond(tester, const Scaffold(body: ArAppBar(title: 'Second')));
      await tester.tapAt(tester.getRect(find.byType(ArPressable)).bottomRight - const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('SECOND'), findsNothing);
    });

    testWidgets('respects PopScope', (tester) async {
      var blocked = 0;
      await pushSecond(
        tester,
        PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) blocked++;
          },
          child: const Scaffold(body: ArAppBar(title: 'Second')),
        ),
      );
      await tester.tap(find.byType(ArPressable));
      await tester.pumpAndSettle();
      expect(find.text('SECOND'), findsOneWidget);
      expect(blocked, 1);
    });

    testWidgets('does not pop the last route', (tester) async {
      await pumpArsenalApp(tester, const Scaffold(body: ArAppBar(title: 'Root', showBackButton: true)));
      await tester.tap(find.byType(ArPressable));
      await tester.pumpAndSettle();
      expect(find.text('ROOT'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('onBack replaces the default behaviour', (tester) async {
      var calls = 0;
      await pushSecond(
        tester,
        Scaffold(
          body: ArAppBar(title: 'Second', onBack: () => calls++),
        ),
      );
      await tester.tap(find.byType(ArPressable));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('SECOND'), findsOneWidget);
    });
  });

  testWidgets('title is announced as a header with its original casing', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArAppBar(title: 'Arsenal', showBackButton: false));
    expect(tester.getSemantics(find.bySemanticsLabel('Arsenal')), isSemantics(label: 'Arsenal', isHeader: true));
    handle.dispose();
  });

  testWidgets('a button action keeps its own width and the row height, not half the bar', (tester) async {
    await pumpArsenalWidget(
      tester,
      ArAppBar(
        title: 'A',
        showBackButton: false,
        action: ArButton.ghost(label: 'Go', onPressed: () {}),
      ),
    );
    expect(tester.getSize(find.byType(ArButton)).width, lessThan(120));
  });

  testWidgets('the action is not capped in width and is at most one bar high', (tester) async {
    await pumpArsenalWidget(
      tester,
      const ArAppBar(
        title: 'A long title',
        showBackButton: false,
        action: SizedBox(key: Key('action'), width: 280, height: double.infinity),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('action'))), const Size(280, 52));
  });
}
