import 'package:arsenal/arsenal.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  var states = <WidgetState>{};

  Widget pressable({VoidCallback? onPressed, VoidCallback? onLongPress, bool? isButton, bool autofocus = false}) =>
      ArPressable(
        onPressed: onPressed,
        onLongPress: onLongPress,
        isButton: isButton,
        autofocus: autofocus,
        semanticLabel: 'Go',
        builder: (context, current) {
          states = current;
          return const SizedBox(width: 100, height: 50);
        },
      );

  double scale(WidgetTester tester) => tester
      .widget<ScaleTransition>(find.descendant(of: find.byType(ArPressable), matching: find.byType(ScaleTransition)))
      .scale
      .value;

  testWidgets('shows press feedback while held and releases after', (tester) async {
    var taps = 0;
    await pumpArsenalWidget(tester, pressable(onPressed: () => taps++));
    final gesture = await tester.press(find.byType(ArPressable));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    expect(states, contains(WidgetState.pressed));
    expect(scale(tester), lessThan(1));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(states, isNot(contains(WidgetState.pressed)));
    expect(scale(tester), 1);
    expect(taps, 1);
  });

  testWidgets('drops the press state when a scroll starts', (tester) async {
    var taps = 0;
    await pumpArsenalWidget(
      tester,
      ListView(
        children: [
          const SizedBox(height: 300),
          Center(child: pressable(onPressed: () => taps++)),
          const SizedBox(height: 2000),
        ],
      ),
    );
    final gesture = await tester.startGesture(tester.getCenter(find.byType(ArPressable)));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    expect(states, contains(WidgetState.pressed));
    await gesture.moveBy(const Offset(0, -60));
    await gesture.moveBy(const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(states, isNot(contains(WidgetState.pressed)));
    expect(scale(tester), 1);
    await gesture.up();
    expect(taps, 0);
  });

  testWidgets('reduced motion changes state without scaling', (tester) async {
    await pumpArsenalWidget(tester, pressable(onPressed: () {}), reducedMotion: true);
    final gesture = await tester.press(find.byType(ArPressable));
    await tester.pump(const Duration(milliseconds: 150));
    expect(states, contains(WidgetState.pressed));
    expect(scale(tester), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await gesture.up();
  });

  testWidgets('hover is reported', (tester) async {
    useKeyboardHighlight();
    await pumpArsenalWidget(tester, pressable(onPressed: () {}));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(ArPressable)));
    await tester.pump();
    expect(states, contains(WidgetState.hovered));
  });

  testWidgets('keyboard focus is reported and Enter and Space activate', (tester) async {
    useKeyboardHighlight();
    var taps = 0;
    await pumpArsenalWidget(tester, pressable(onPressed: () => taps++, autofocus: true));
    await tester.pumpAndSettle();
    expect(states, contains(WidgetState.focused));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('long press works on its own', (tester) async {
    var presses = 0;
    await pumpArsenalWidget(tester, pressable(onLongPress: () => presses++));
    await tester.longPress(find.byType(ArPressable));
    expect(presses, 1);
  });

  testWidgets('a disabled button is announced as such and cannot take focus', (tester) async {
    final handle = tester.ensureSemantics();
    useKeyboardHighlight();
    await pumpArsenalWidget(tester, pressable(isButton: true, autofocus: true));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(states, contains(WidgetState.disabled));
    expect(states, isNot(contains(WidgetState.focused)));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Go')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false, isFocusable: false),
    );
    handle.dispose();
  });

  testWidgets('without callbacks it is inert, not a button', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, pressable());
    expect(tester.getSemantics(find.bySemanticsLabel('Go')), isSemantics(isButton: false, hasTapAction: false));
    expect(find.descendant(of: find.byType(ArPressable), matching: find.byType(GestureDetector)), findsNothing);
    handle.dispose();
  });

  testWidgets('removing it while held does not touch the dead tree', (tester) async {
    await pumpArsenalWidget(tester, pressable(onPressed: () {}));
    await tester.press(find.byType(ArPressable));
    await tester.pump(const Duration(milliseconds: 150));
    expect(states, contains(WidgetState.pressed));
    await pumpArsenalWidget(tester, const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
