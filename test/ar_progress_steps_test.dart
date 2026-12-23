import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_progress_steps golden', (tester) async {
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 4, current: 0));
    await expectLater(find.byType(ArProgressSteps), matchesGoldenFile('goldens/ar_progress_steps.png'));
  });

  Finder steps() => find.descendant(of: find.byType(ArProgressSteps), matching: find.byType(AnimatedContainer));

  List<double> widths(WidgetTester tester) => [for (final e in steps().evaluate()) e.size!.width];

  Color colorOf(WidgetTester tester, int index) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: steps().at(index), matching: find.byType(DecoratedBox)),
    );
    return (box.decoration as BoxDecoration).color!;
  }

  testWidgets('has no trailing gap after the last step', (tester) async {
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 4, current: 0));
    // One 24px step, three 8px steps and three 4px gaps.
    expect(tester.getSize(find.byType(ArProgressSteps)).width, 60);
  });

  testWidgets('completed, current and upcoming steps look different', (tester) async {
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 3, current: 1));
    expect(widths(tester), [8, 24, 8]);
    expect({colorOf(tester, 0), colorOf(tester, 1), colorOf(tester, 2)}, hasLength(3));
    expect(colorOf(tester, 0), ArsenalColors.accent.withValues(alpha: 0.7));
    expect(colorOf(tester, 2), Colors.transparent);
  });

  testWidgets('draws nothing for a total of zero or less', (tester) async {
    for (final total in [0, -2]) {
      await pumpArsenalWidget(tester, ArProgressSteps(total: total, current: 0));
      expect(tester.takeException(), isNull);
      expect(steps(), findsNothing);
      expect(tester.getSize(find.byType(ArProgressSteps)), Size.zero);
    }
  });

  testWidgets('40 steps fit at 320px without overflow', (tester) async {
    await pumpArsenalWidget(
      tester,
      const ArProgressSteps(total: 40, current: 20),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ArProgressSteps)).width, lessThanOrEqualTo(320));
    expect(tester.getRect(steps().last).right, lessThanOrEqualTo(320));
  });

  testWidgets('announces the position', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 4, current: 1));
    expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 4, current: 1, semanticLabel: 'Signup'));
    expect(find.bySemanticsLabel('Signup'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('animates a step change, and not under reduced motion', (tester) async {
    await pumpArsenalWidget(tester, const ArProgressSteps(total: 3, current: 0));
    await tester.pumpWidget(const SizedBox());
    for (final reduced in [false, true]) {
      await pumpArsenalWidget(tester, const ArProgressSteps(total: 3, current: 0), reducedMotion: reduced);
      await pumpArsenalWidget(tester, const ArProgressSteps(total: 3, current: 2), reducedMotion: reduced);
      expect(tester.binding.hasScheduledFrame, isNot(reduced));
      if (reduced) expect(widths(tester), [8, 8, 24]);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('out of range is shown as not started or all done, never as a step', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (current, label) in [(-3, 'Step 0 of 3'), (99, 'Step 3 of 3'), (3, 'Step 3 of 3')]) {
      await pumpArsenalWidget(tester, ArProgressSteps(key: ValueKey(current), total: 3, current: current));
      expect(widths(tester), [8, 8, 8]);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    handle.dispose();
  });
}
