import 'package:arsenal/arsenal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_scaffold golden', (tester) async {
    await pumpArsenalWidget(
      tester,
      const SizedBox(
        width: 390,
        height: 844,
        child: ArScaffold(
          child: Center(
            child: Text('ARSENAL', style: TextStyle(color: ArsenalColors.onBackground, fontSize: 24, letterSpacing: 4)),
          ),
        ),
      ),
    );
    await expectLater(find.byType(ArScaffold), matchesGoldenFile('goldens/ar_scaffold.png'));
  });

  testWidgets('ar_scaffold_with_app_bar_and_nav golden', (tester) async {
    final navItems = [
      ArNavItem(icon: Icons.archive_outlined, label: 'Archive', onTap: () {}),
      ArNavItem(icon: Icons.hub_outlined, label: 'Network', onTap: () {}),
      ArNavItem(icon: Icons.upload_outlined, label: 'Upload', onTap: () {}),
      ArNavItem(icon: Icons.person_outline, label: 'Profile', onTap: () {}),
    ];
    await pumpArsenalWidget(
      tester,
      SizedBox(
        width: 390,
        height: 844,
        child: ArScaffold(
          appBar: const ArAppBar(title: 'Arsenal', showBackButton: false),
          navBar: ArBottomNav(items: navItems, activeIndex: 0),
          child: const Center(
            child: Text('BODY', style: TextStyle(color: ArsenalColors.onBackground, fontSize: 24, letterSpacing: 4)),
          ),
        ),
      ),
    );
    await expectLater(find.byType(ArScaffold), matchesGoldenFile('goldens/ar_scaffold_with_app_bar_and_nav.png'));
  });

  final navItems = [
    ArNavItem(icon: Icons.home_outlined, label: 'Home', onTap: () {}),
    ArNavItem(icon: Icons.person_outline, label: 'Profile', onTap: () {}),
  ];

  final brackets = find.descendant(
    of: find.byType(ArScaffold),
    matching: find.byWidgetPredicate((w) => w is CustomPaint && '${w.painter.runtimeType}' == '_BracketPainter'),
  );

  /// The theme visible to the scaffold's child.
  Future<ThemeData> themeInside(WidgetTester tester, ThemeData appTheme) async {
    late ThemeData seen;
    await pumpArsenalApp(
      tester,
      ArScaffold(
        child: Builder(
          builder: (context) {
            seen = Theme.of(context);
            return const SizedBox();
          },
        ),
      ),
      theme: appTheme,
    );
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets('keeps a rebranded Arsenal theme', (tester) async {
    const accent = Color(0xFF00E5FF);
    final seen = await themeInside(tester, arsenalTheme(accent: accent));
    expect(seen.extension<ArsenalTheme>()!.accent, accent);
    expect(seen.colorScheme.primary, accent);
  });

  testWidgets('applies the stock theme inside a plain Material app', (tester) async {
    final seen = await themeInside(tester, ThemeData.light());
    expect(seen.extension<ArsenalTheme>(), const ArsenalTheme());
    expect(seen.brightness, Brightness.dark);
  });

  testWidgets('asks for light status bar icons', (tester) async {
    await pumpArsenalApp(tester, const ArScaffold(child: SizedBox()), theme: ThemeData.light());
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);
    expect(SystemChrome.latestStyle!.statusBarColor, Colors.transparent);
  });

  testWidgets('brackets frame the body, clear of the notch, app bar and nav', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 141, bottom: 102);
    tester.view.viewPadding = const FakeViewPadding(top: 141, bottom: 102);
    await pumpArsenalApp(
      tester,
      ArScaffold(
        appBar: const ArAppBar(title: 'T', showBackButton: false),
        navBar: ArBottomNav(items: navItems, activeIndex: 0),
        child: const SizedBox.expand(),
      ),
    );
    final frame = tester.getRect(brackets);
    expect(frame.top, greaterThanOrEqualTo(tester.getRect(find.byType(ArAppBar)).bottom));
    expect(frame.bottom, lessThanOrEqualTo(tester.getRect(find.byType(ArBottomNav)).top));

    await pumpArsenalApp(tester, const ArScaffold(showCornerBrackets: false, child: SizedBox.expand()));
    expect(brackets, findsNothing);
  });

  testWidgets('the body and bottom bar stay above the keyboard', (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await pumpArsenalApp(tester, const ArScaffold(bottomBar: Text('PINNED'), child: SizedBox.expand()));
    expect(tester.getRect(find.text('PINNED')).bottom, lessThanOrEqualTo(844 - 300));
  });

  testWidgets('a full screen fits at 320px and 2.0 text scale with accessible targets', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalApp(
      tester,
      ArScaffold(
        appBar: const ArAppBar(
          title: 'Operator profile',
          showBackButton: true,
          action: ArTag(label: 'ONLINE'),
        ),
        navBar: ArBottomNav(items: navItems, activeIndex: 0),
        bottomBar: ArButton.primary(label: 'Confirm', onPressed: () {}),
        child: ListView(
          children: [
            const ArAvatar(initials: 'AB'),
            const ArProgressSteps(total: 12, current: 3),
            Wrap(
              children: [
                ArChip(label: 'Cyberpunk', onTap: () {}),
                const ArTag(label: 'Verified'),
              ],
            ),
          ],
        ),
      ),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
