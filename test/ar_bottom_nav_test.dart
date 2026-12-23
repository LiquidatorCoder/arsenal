import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

final _items = [
  ArNavItem(icon: Icons.archive_outlined, label: 'Archive', onTap: () {}),
  ArNavItem(icon: Icons.hub_outlined, label: 'Network', onTap: () {}),
  ArNavItem(icon: Icons.upload_outlined, label: 'Upload', onTap: () {}),
  ArNavItem(icon: Icons.person_outline, label: 'Profile', onTap: () {}),
];

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_bottom_nav_index_0 golden', (tester) async {
    await pumpArsenalWidget(tester, SizedBox(width: 390, child: ArBottomNav(items: _items, activeIndex: 0)));
    await expectLater(find.byType(ArBottomNav), matchesGoldenFile('goldens/ar_bottom_nav_index_0.png'));
  });

  testWidgets('ar_bottom_nav_index_2 golden', (tester) async {
    await pumpArsenalWidget(tester, SizedBox(width: 390, child: ArBottomNav(items: _items, activeIndex: 2)));
    await expectLater(find.byType(ArBottomNav), matchesGoldenFile('goldens/ar_bottom_nav_index_2.png'));
  });

  List<ArNavItem> labelled(List<String> taps, {List<String> labels = const ['Home', 'Search', 'Me']}) => [
    for (final label in labels) ArNavItem(icon: Icons.circle_outlined, label: label, onTap: () => taps.add(label)),
  ];

  testWidgets('each item is one tab node with selected state and position', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, ArBottomNav(items: labelled([]), activeIndex: 1));
    expect(find.semantics.byAction(SemanticsAction.tap), findsNWidgets(3));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Search'))),
      isSemantics(label: 'Search\nTab 2 of 3', isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Home'))),
      isSemantics(label: 'Home\nTab 1 of 3', isButton: true, isSelected: false, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('keyboard focus traverses items and Enter and Space activate them', (tester) async {
    final taps = <String>[];
    await pumpArsenalWidget(tester, ArBottomNav(items: labelled(taps), activeIndex: 0));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(taps, ['Home', 'Search']);
  });

  testWidgets('activeIcon is shown only for the selected item', (tester) async {
    final items = [
      ArNavItem(icon: Icons.circle_outlined, activeIcon: Icons.circle, label: 'A', onTap: () {}),
      ArNavItem(icon: Icons.square_outlined, activeIcon: Icons.square, label: 'B', onTap: () {}),
    ];
    await pumpArsenalWidget(tester, ArBottomNav(items: items, activeIndex: 0));
    expect(find.byIcon(Icons.circle), findsOneWidget);
    expect(find.byIcon(Icons.square_outlined), findsOneWidget);
    expect(find.byIcon(Icons.square), findsNothing);
  });

  /// The 2px accent indicator.
  final indicator = find.descendant(
    of: find.byType(ArBottomNav),
    matching: find.byWidgetPredicate(
      (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 32, height: 2),
    ),
  );

  testWidgets('the indicator slides to the new item', (tester) async {
    Widget nav(int index) => ArBottomNav(items: labelled([]), activeIndex: index);
    await pumpArsenalWidget(tester, nav(0));
    final from = tester.getCenter(indicator).dx;
    await pumpArsenalWidget(tester, nav(2));
    // pumpArsenalWidget already advanced 100ms of the 220ms slide.
    final mid = tester.getCenter(indicator).dx;
    await tester.pumpAndSettle();
    final to = tester.getCenter(indicator).dx;
    expect(to, greaterThan(from + 200));
    expect(mid, lessThan(to));
  });

  testWidgets('reduced motion moves the indicator in one frame', (tester) async {
    Widget nav(int index) => ArBottomNav(items: labelled([]), activeIndex: index);
    await pumpArsenalWidget(tester, nav(0), reducedMotion: true);
    final from = tester.getCenter(indicator).dx;
    await pumpArsenalWidget(tester, nav(2), reducedMotion: true);
    expect(tester.getCenter(indicator).dx, greaterThan(from + 200));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('an out-of-range index selects nothing, and empty items are tolerated', (tester) async {
    for (final index in [-1, 9]) {
      await pumpArsenalWidget(tester, ArBottomNav(items: labelled([]), activeIndex: index));
      expect(tester.takeException(), isNull);
      expect(indicator, findsNothing);
    }
    await pumpArsenalWidget(tester, const ArBottomNav(items: [], activeIndex: 0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('grows with text but caps the scale so long labels fit at 320px', (tester) async {
    final items = labelled([], labels: ['Communications', 'Infrastructure', 'Surveillance', 'Configuration']);
    await pumpArsenalWidget(tester, ArBottomNav(items: items, activeIndex: 0), surface: const Size(320, 640));
    final normal = tester.getSize(find.byType(ArBottomNav)).height;
    await pumpArsenalWidget(
      tester,
      ArBottomNav(items: items, activeIndex: 0),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final nav = tester.getRect(find.byType(ArBottomNav));
    final label = tester.getRect(find.text('COMMUNICATIONS'));
    expect(nav.height, greaterThanOrEqualTo(normal));
    expect(label.bottom, lessThanOrEqualTo(nav.bottom));
    expect(tester.widget<Text>(find.text('COMMUNICATIONS')).overflow, TextOverflow.ellipsis);
  });
}
