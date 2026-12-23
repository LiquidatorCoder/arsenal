import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _target = Text('READY');

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(find.descendant(of: find.byType(ArReveal), matching: find.byType(FadeTransition)))
    .opacity
    .value;

void main() {
  testWidgets('waits for the delay, then finishes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ArReveal(delay: Duration(milliseconds: 100), child: _target),
      ),
    );
    expect(_opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 80));
    expect(_opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('can be tapped while still revealing', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ArReveal(
          delay: const Duration(seconds: 1),
          child: GestureDetector(onTap: () => taps++, child: _target),
        ),
      ),
    );
    await tester.tap(find.text('READY'));
    expect(taps, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion shows the child at once', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ArReveal(delay: Duration(seconds: 1), child: _target),
        ),
      ),
    );
    expect(_opacity(tester), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('disposing mid-delay leaves nothing pending', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ArReveal(delay: Duration(seconds: 5), child: _target),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
