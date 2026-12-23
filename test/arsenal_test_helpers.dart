import 'dart:io';

import 'package:arsenal/colors.dart';
import 'package:arsenal/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads a .ttf file from disk as [ByteData] for [FontLoader.addFont].
Future<ByteData> _fontFile(String path) async {
  final bytes = File(path).readAsBytesSync();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

/// Loads all Arsenal design-system fonts so golden screenshots render
/// actual glyphs instead of Ahem blocks.
///
/// Call once in [setUpAll] of each test file.
Future<void> loadArsenalFonts() async {
  final bigShoulders = FontLoader('packages/arsenal/BigShouldersDisplay');
  for (final v in ['Thin', 'ExtraLight', 'Light', 'Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black']) {
    bigShoulders.addFont(_fontFile('lib/fonts/BigShouldersDisplay-$v.ttf'));
  }
  await bigShoulders.load();

  final rajdhani = FontLoader('packages/arsenal/Rajdhani');
  for (final v in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    rajdhani.addFont(_fontFile('lib/fonts/Rajdhani-$v.ttf'));
  }
  await rajdhani.load();

  final jetBrains = FontLoader('packages/arsenal/JetBrainsMono');
  for (final v in ['Thin', 'ExtraLight', 'Light', 'Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    jetBrains.addFont(_fontFile('lib/fonts/JetBrainsMono-$v.ttf'));
  }
  for (final v in [
    'ThinItalic',
    'ExtraLightItalic',
    'LightItalic',
    'Italic',
    'MediumItalic',
    'SemiBoldItalic',
    'BoldItalic',
    'ExtraBoldItalic',
  ]) {
    jetBrains.addFont(_fontFile('lib/fonts/JetBrainsMono-$v.ttf'));
  }
  await jetBrains.load();

  // The package itself does not bundle Material Icons, so take them from the SDK running the tests.
  final icons = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  await (FontLoader('MaterialIcons')..addFont(_fontFile(icons))).load();
}

/// Pumps [widget] inside a fixed 390×844 logical-pixel surface with
/// the Arsenal dark theme applied. Matches the iPhone 14 logical resolution.
///
/// [surface], [textScale], [reducedMotion] and [theme] override the defaults for
/// layout and accessibility tests.
Future<void> pumpArsenalWidget(
  WidgetTester tester,
  Widget widget, {
  Size surface = const Size(390, 844),
  double textScale = 1,
  bool reducedMotion = false,
  ThemeData? theme,
}) async {
  await pumpArsenalApp(
    tester,
    Scaffold(
      backgroundColor: ArsenalColors.background,
      body: Center(child: widget),
    ),
    surface: surface,
    textScale: textScale,
    reducedMotion: reducedMotion,
    theme: theme,
  );
}

/// Like [pumpArsenalWidget] but [home] is used as the app's home route as is.
Future<void> pumpArsenalApp(
  WidgetTester tester,
  Widget home, {
  Size surface = const Size(390, 844),
  double textScale = 1,
  bool reducedMotion = false,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = surface * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? arsenalDarkTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reducedMotion),
        child: child!,
      ),
      home: home,
    ),
  );
  // Use pump instead of pumpAndSettle to avoid timing out on infinite
  // animations (e.g. CircularProgressIndicator in loading states).
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Shows the keyboard focus highlight, as a hardware keyboard would.
void useKeyboardHighlight() {
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
}
