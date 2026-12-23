import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_button primary golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        child: ArButton.primary(label: 'CONFIRM', onPressed: () {}),
      ),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_primary.png'));
  });

  testWidgets('ar_button secondary golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        child: ArButton.secondary(label: 'CONFIRM', onPressed: () {}),
      ),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_secondary.png'));
  });

  testWidgets('ar_button ghost golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        child: ArButton.ghost(label: 'CONFIRM', onPressed: () {}),
      ),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_ghost.png'));
  });

  testWidgets('ar_button loading golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(width: 390, child: ArButton.primary(label: 'CONFIRM', isLoading: true)),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_loading.png'));
  });

  testWidgets('ar_button disabled golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(width: 390, child: ArButton.primary(label: 'CONFIRM', isDisabled: true)),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_disabled.png'));
  });

  testWidgets('ar_button focused golden', (tester) async {
    useKeyboardHighlight();
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        child: ArButton.primary(label: 'CONFIRM', focusNode: node, onPressed: () {}),
      ),
    );
    node.requestFocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_focused.png'));
  });

  testWidgets('ar_button with icon golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        child: ArButton.secondary(label: 'UPLOAD', icon: Icons.upload, onPressed: () {}),
      ),
    );
    await expectLater(find.byType(ArButton), matchesGoldenFile('goldens/ar_button_icon.png'));
  });

  /// The opacity with which the label is painted, including ancestors.
  double opacityOf(WidgetTester tester, Finder finder) {
    var opacity = 1.0;
    for (var node = tester.renderObject(finder).parent; node != null; node = node.parent) {
      if (node is RenderOpacity) opacity *= node.opacity;
      if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
    }
    return opacity;
  }

  for (final (name, button) in [
    ('primary', const ArButton.primary(label: 'Go')),
    ('secondary', const ArButton.secondary(label: 'Go')),
    ('ghost', const ArButton.ghost(label: 'Go')),
  ]) {
    testWidgets('$name with a null onPressed is disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpArsenalWidget(tester, button);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Go')),
        isSemantics(label: 'Go', isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false),
      );
      // Neutral in every variant: no accent in a disabled control.
      expect(tester.widget<Text>(find.text('GO')).style!.color, ArsenalColors.muted.withValues(alpha: 0.85));
      handle.dispose();
    });
  }

  testWidgets('an enabled button is one enabled button node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, ArButton.primary(label: 'Go', onPressed: () {}));
    expect(find.semantics.byAction(SemanticsAction.tap), findsOne);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Go')),
      isSemantics(label: 'Go', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('GO'), findsNothing);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('loading ignores taps, keeps its size, stays visible and announces itself', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    Widget build({required bool loading}) =>
        ArButton.primary(label: 'Deploy mission', isLoading: loading, onPressed: () => taps++);

    await pumpArsenalWidget(tester, build(loading: false));
    final idle = tester.getSize(find.byType(ArButton));
    await pumpArsenalWidget(tester, build(loading: true));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.getSize(find.byType(ArButton)), idle);
    await tester.tap(find.byType(ArButton));
    expect(taps, 0);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Deploy mission'))),
      isSemantics(label: 'Deploy mission, loading', isButton: true, isEnabled: false, hasTapAction: false),
    );

    final spinner = find.byType(CircularProgressIndicator);
    expect(opacityOf(tester, spinner), 1);
    expect(tester.widget<CircularProgressIndicator>(spinner).valueColor!.value!.a, 1);
    final fill = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
    expect(fill.color!.a, 1);
    expect(opacityOf(tester, find.text('DEPLOY MISSION')), 0);
    handle.dispose();
  });

  testWidgets('the label cross-fades to the spinner, or switches at once under reduced motion', (tester) async {
    Widget build({required bool loading}) => ArButton.primary(label: 'Go', isLoading: loading, onPressed: () {});
    await pumpArsenalWidget(tester, build(loading: false));
    await pumpArsenalWidget(tester, build(loading: true));
    await tester.pumpWidget(const SizedBox());

    await pumpArsenalWidget(tester, build(loading: false), reducedMotion: true);
    await pumpArsenalWidget(tester, build(loading: true), reducedMotion: true);
    expect(opacityOf(tester, find.text('GO')), 0);
    expect(opacityOf(tester, find.byType(CircularProgressIndicator)), 1);
  });

  testWidgets('Enter and Space activate, and Tab skips a disabled button', (tester) async {
    final taps = <String>[];
    final nodes = [FocusNode(), FocusNode(), FocusNode()];
    for (final node in nodes) {
      addTearDown(node.dispose);
    }
    await pumpArsenalWidget(
      tester,
      Column(
        children: [
          ArButton.primary(label: 'A', focusNode: nodes[0], onPressed: () => taps.add('A')),
          ArButton.secondary(label: 'B', focusNode: nodes[1]),
          ArButton.ghost(label: 'C', focusNode: nodes[2], onPressed: () => taps.add('C')),
        ],
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes[0].hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes[1].hasFocus, isFalse);
    expect(nodes[2].hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, ['A', 'A', 'C']);
  });

  testWidgets('a long label wraps and the button grows at 320px and 2.0 text scale', (tester) async {
    await pumpArsenalWidget(
      tester,
      ArButton.primary(label: 'Initialise the orbital relay uplink sequence now', icon: Icons.bolt, onPressed: () {}),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    final button = tester.getRect(find.byType(ArButton));
    final text = find.text('INITIALISE THE ORBITAL RELAY UPLINK SEQUENCE NOW');
    expect(button.height, greaterThan(52));
    expect(tester.getRect(text).top, greaterThanOrEqualTo(button.top));
    expect(tester.getRect(text).bottom, lessThanOrEqualTo(button.bottom));
    expect(tester.widget<Text>(text).overflow, TextOverflow.ellipsis);
  });

  testWidgets('hugs its label in an unbounded row', (tester) async {
    await pumpArsenalWidget(
      tester,
      Row(
        children: [ArButton.ghost(label: 'Go', onPressed: () {})],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ArButton)).width, lessThan(150));
  });

  testWidgets('keeps keyboard focus while loading', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    var loading = false;
    var taps = 0;
    await pumpArsenalWidget(
      tester,
      StatefulBuilder(
        builder: (context, setState) => ArButton.primary(
          label: 'Go',
          focusNode: node,
          isLoading: loading,
          onPressed: () => setState(() {
            taps++;
            loading = true;
          }),
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(node.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);
  });
}
