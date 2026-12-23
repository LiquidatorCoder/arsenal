import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  /// Pumps a page with an "open" button that shows the sheet.
  Future<void> open(
    WidgetTester tester, {
    Widget child = const SizedBox(height: 120, child: Text('CONTENT')),
    String? title = 'Filters',
    bool isDismissible = true,
    bool showCloseButton = true,
    ThemeData? theme,
    Size surface = const Size(390, 844),
    double textScale = 1,
    bool reducedMotion = false,
    bool settle = true,
  }) async {
    await pumpArsenalWidget(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => ArBottomSheet.show<void>(
            context,
            title: title,
            isDismissible: isDismissible,
            showCloseButton: showCloseButton,
            child: child,
          ),
          child: const Text('open'),
        ),
      ),
      theme: theme,
      surface: surface,
      textScale: textScale,
      reducedMotion: reducedMotion,
    );
    await tester.tap(find.text('open'));
    if (settle) await tester.pumpAndSettle();
  }

  Finder close() => find.bySemanticsLabel('Close');

  testWidgets('ar_bottom_sheet open golden', (tester) async {
    await open(
      tester,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Choose what the feed shows.'),
            const SizedBox(height: 16),
            ArButton.primary(label: 'Apply', onPressed: () {}),
          ],
        ),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ar_bottom_sheet_open.png'));
  });

  testWidgets('content stays above the keyboard', (tester) async {
    await open(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('CONTENT')).bottom, lessThanOrEqualTo(844 - 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tall content scrolls within 90% of the screen', (tester) async {
    await open(
      tester,
      child: Column(children: [for (var i = 0; i < 60; i++) SizedBox(height: 40, child: Text('row $i'))]),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('FILTERS')).top, greaterThanOrEqualTo(844 * 0.1));
    expect(find.text('row 59').hitTestable(), findsNothing);
    await tester.scrollUntilVisible(find.text('row 59'), 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(find.text('row 59').hitTestable(), findsOneWidget);
  });

  testWidgets('the close button has a 44px target and closes the sheet', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSemantics(close()), isSemantics(label: 'Close', isButton: true, hasTapAction: true));
    final size = tester.getSize(find.byType(ArPressable));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(close());
    await tester.pumpAndSettle();
    expect(find.text('CONTENT'), findsNothing);
    handle.dispose();
  });

  testWidgets('no close button without a title or when turned off', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, title: null);
    expect(close(), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, showCloseButton: false);
    expect(close(), findsNothing);
    handle.dispose();
  });

  testWidgets('a barrier tap closes only a dismissible sheet', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('CONTENT'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    final handle = tester.ensureSemantics();
    await open(tester, isDismissible: false);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('CONTENT'), findsOneWidget);
    expect(close(), findsNothing);
    handle.dispose();
  });

  testWidgets('the title is a header and the barrier uses the scrim token', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSemantics(find.bySemanticsLabel('Filters')), isSemantics(label: 'Filters', isHeader: true));
    expect(
      tester.widgetList<ModalBarrier>(find.byType(ModalBarrier)).map((b) => b.color),
      contains(ArsenalColors.scrim),
    );
    handle.dispose();
  });

  Widget themeProbe(void Function(ThemeData) report) => Builder(
    builder: (context) {
      report(Theme.of(context));
      return const SizedBox(height: 40);
    },
  );

  testWidgets('keeps a rebranded Arsenal theme', (tester) async {
    const accent = Color(0xFF00E5FF);
    late ThemeData seen;
    await open(
      tester,
      theme: arsenalTheme(accent: accent),
      child: themeProbe((t) => seen = t),
    );
    expect(seen.extension<ArsenalTheme>()!.accent, accent);
  });

  testWidgets('uses the stock theme inside a plain Material app', (tester) async {
    late ThemeData seen;
    await open(tester, theme: ThemeData.light(), child: themeProbe((t) => seen = t));
    expect(seen.extension<ArsenalTheme>(), const ArsenalTheme());
    expect(seen.brightness, Brightness.dark);
  });

  testWidgets('slides in, or appears at once under reduced motion', (tester) async {
    Future<double> firstFrameTravel({required bool reducedMotion}) async {
      await tester.pumpWidget(const SizedBox());
      await open(tester, reducedMotion: reducedMotion, settle: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final early = tester.getTopLeft(find.text('CONTENT')).dy;
      await tester.pumpAndSettle();
      return early - tester.getTopLeft(find.text('CONTENT')).dy;
    }

    expect(await firstFrameTravel(reducedMotion: false), greaterThan(20));
    expect(await firstFrameTravel(reducedMotion: true), 0);
  });

  testWidgets('a long title and content fit at 320px and 2.0 text scale', (tester) async {
    await open(
      tester,
      title: 'An extremely long sheet title about relay filters',
      surface: const Size(320, 568),
      textScale: 2,
      child: const Text('Long body copy that has to wrap across several lines in a narrow sheet.'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long title fits a landscape phone with large text and a keyboard', (tester) async {
    await open(
      tester,
      title: 'An extremely long sheet title about relay filters and every sector they cover ' * 2,
      surface: const Size(667, 375),
      textScale: 2,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sheet that is not dismissible cannot be dragged away', (tester) async {
    await open(tester, isDismissible: false);
    await tester.fling(find.text('CONTENT'), const Offset(0, 500), 2000);
    await tester.pumpAndSettle();
    expect(find.text('CONTENT'), findsOneWidget);
  });
}
