import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  group('stock tokens meet WCAG AA (4.5:1)', () {
    for (final (name, fg, bg) in [
      ('muted on background', ArsenalColors.muted, ArsenalColors.background),
      ('muted on surface', ArsenalColors.muted, ArsenalColors.surface),
      ('onAccent on accentStrong', ArsenalColors.onAccent, ArsenalColors.accentStrong),
      ('accent on surface', ArsenalColors.accent, ArsenalColors.surface),
      ('accent on background', ArsenalColors.accent, ArsenalColors.background),
      ('accent on the glow', ArsenalColors.accent, ArsenalColors.gradientCenter),
      (
        'accent on its own tag fill',
        ArsenalColors.accent,
        Color.alphaBlend(ArsenalColors.accent.withValues(alpha: 0.12), ArsenalColors.background),
      ),
    ]) {
      test(name, () => expect(contrastRatio(fg, bg), greaterThanOrEqualTo(4.5)));
    }
  });

  for (final (name, accent) in [
    ('yellow', const Color(0xFFFFE500)),
    ('cyan', const Color(0xFF00E5FF)),
    ('mint', const Color(0xFFB9FBC0)),
    ('navy', const Color(0xFF1A237E)),
    ('violet', const Color(0xFF6200EA)),
    ('mid grey', const Color(0xFF777777)),
  ]) {
    test('a $name accent gets a readable onAccent', () {
      final theme = arsenalTheme(accent: accent).extension<ArsenalTheme>()!;
      expect(theme.accent, accent);
      expect(theme.accentStrong, accent);
      expect(contrastRatio(theme.onAccent, theme.accentStrong), greaterThanOrEqualTo(4.5));
      expect(theme.glow, isNot(ArsenalColors.gradientCenter));
      expect(theme.glow.computeLuminance(), lessThan(accent.computeLuminance()));
    });
  }

  test('explicit onAccent and glow win', () {
    final theme = arsenalTheme(
      accent: const Color(0xFF00E5FF),
      onAccent: Colors.white,
      glow: Colors.black,
    ).extension<ArsenalTheme>()!;
    expect(theme.onAccent, Colors.white);
    expect(theme.glow, Colors.black);
  });

  test('arsenalDarkTheme carries the stock extension', () {
    expect(arsenalDarkTheme.extension<ArsenalTheme>(), const ArsenalTheme());
    expect(arsenalTheme().extension<ArsenalTheme>(), const ArsenalTheme());
  });

  test('Material widgets are sharp-cornered', () {
    final theme = arsenalTheme();
    for (final style in [
      theme.filledButtonTheme.style,
      theme.outlinedButtonTheme.style,
      theme.textButtonTheme.style,
      theme.elevatedButtonTheme.style,
    ]) {
      expect(style!.shape!.resolve({}), const RoundedRectangleBorder());
    }
    expect((theme.inputDecorationTheme.border! as OutlineInputBorder).borderRadius, BorderRadius.zero);
  });

  const other = ArsenalTheme(
    accent: Color(0xFF000000),
    accentStrong: Color(0xFF111111),
    onAccent: Color(0xFF222222),
    glow: Color(0xFF333333),
  );

  test('copyWith replaces only the given fields', () {
    const stock = ArsenalTheme();
    expect(stock.copyWith(), stock);
    final changed = stock.copyWith(accent: other.accent);
    expect(changed.accent, other.accent);
    expect(changed.accentStrong, stock.accentStrong);
    expect(changed.onAccent, stock.onAccent);
    expect(changed.glow, stock.glow);
    expect(
      stock.copyWith(accentStrong: other.accentStrong, onAccent: other.onAccent, glow: other.glow).glow,
      other.glow,
    );
  });

  test('lerp interpolates every field', () {
    const stock = ArsenalTheme();
    expect(stock.lerp(other, 0), stock);
    expect(stock.lerp(other, 1), other);
    final mid = stock.lerp(other, 0.5);
    expect(mid.accent, Color.lerp(stock.accent, other.accent, 0.5));
    expect(mid.accentStrong, Color.lerp(stock.accentStrong, other.accentStrong, 0.5));
    expect(mid.onAccent, Color.lerp(stock.onAccent, other.onAccent, 0.5));
    expect(mid.glow, Color.lerp(stock.glow, other.glow, 0.5));
    expect(stock.lerp(null, 0.5), stock);
  });

  test('equality covers every field', () {
    const stock = ArsenalTheme();
    expect(stock.copyWith(), stock);
    expect(stock.copyWith().hashCode, stock.hashCode);
    for (final changed in [
      stock.copyWith(accent: other.accent),
      stock.copyWith(accentStrong: other.accentStrong),
      stock.copyWith(onAccent: other.onAccent),
      stock.copyWith(glow: other.glow),
    ]) {
      expect(changed, isNot(stock));
    }
  });

  testWidgets('of falls back to the stock theme without the extension', (tester) async {
    late ArsenalTheme of;
    late ArsenalTheme? maybe;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            of = ArsenalTheme.of(context);
            maybe = ArsenalTheme.maybeOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(of, const ArsenalTheme());
    expect(maybe, isNull);
  });

  testWidgets('motion resolves to zero under reduced motion', (tester) async {
    for (final reduced in [false, true]) {
      late Duration resolved;
      await pumpArsenalWidget(
        tester,
        Builder(
          builder: (context) {
            resolved = ArsenalMotion.resolve(context, ArsenalMotion.standard);
            return const SizedBox();
          },
        ),
        reducedMotion: reduced,
      );
      expect(resolved, reduced ? Duration.zero : ArsenalMotion.standard);
    }
  });

  test('a disabled switch still shows whether it is on or off', () {
    final theme = arsenalTheme().switchTheme;
    for (final states in [
      <WidgetState>{WidgetState.disabled},
      <WidgetState>{WidgetState.disabled, WidgetState.selected},
    ]) {
      expect(theme.thumbColor!.resolve(states), ArsenalColors.muted);
      expect(theme.trackColor!.resolve(states), ArsenalColors.inactive);
    }
  });

  test('equal inputs build equal themes', () {
    expect(arsenalTheme(), arsenalTheme());
    const accent = Color(0xFF00E5FF);
    expect(arsenalTheme(accent: accent), arsenalTheme(accent: accent));
    expect(arsenalTheme(accent: accent), isNot(arsenalTheme()));
  });
}
