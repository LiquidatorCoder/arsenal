import 'package:arsenal/colors.dart';
import 'package:arsenal/spacing.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/material.dart';

/// The brand colours Arsenal components read from the ambient [Theme].
@immutable
class ArsenalTheme extends ThemeExtension<ArsenalTheme> {
  /// Creates an Arsenal theme extension. The defaults are the stock tokens.
  const ArsenalTheme({
    this.accent = ArsenalColors.accent,
    this.accentStrong = ArsenalColors.accentStrong,
    this.onAccent = ArsenalColors.onAccent,
    this.glow = ArsenalColors.gradientCenter,
  });

  /// Active states, highlights and accent text.
  final Color accent;

  /// Accent fill under [onAccent] content.
  final Color accentStrong;

  /// Text and icons drawn on [accentStrong].
  final Color onAccent;

  /// Top of the scaffold background glow.
  final Color glow;

  /// The ambient Arsenal theme, or the stock one when none is installed.
  // ignore: prefer_constructors_over_static_methods
  static ArsenalTheme of(BuildContext context) => maybeOf(context) ?? const ArsenalTheme();

  /// The ambient Arsenal theme, or null when none is installed.
  static ArsenalTheme? maybeOf(BuildContext context) => Theme.of(context).extension<ArsenalTheme>();

  @override
  ArsenalTheme copyWith({Color? accent, Color? accentStrong, Color? onAccent, Color? glow}) {
    return ArsenalTheme(
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      onAccent: onAccent ?? this.onAccent,
      glow: glow ?? this.glow,
    );
  }

  @override
  ArsenalTheme lerp(ThemeExtension<ArsenalTheme>? other, double t) {
    if (other is! ArsenalTheme) return this;
    return ArsenalTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ArsenalTheme &&
        other.accent == accent &&
        other.accentStrong == accentStrong &&
        other.onAccent == onAccent &&
        other.glow == glow;
  }

  @override
  int get hashCode => Object.hash(accent, accentStrong, onAccent, glow);
}

/// The stock Arsenal theme.
final ThemeData arsenalDarkTheme = arsenalTheme();

Color _bestContrast(Color fill) {
  final luminance = fill.computeLuminance();
  final withWhite = 1.05 / (luminance + 0.05);
  final withBlack = (luminance + 0.05) / 0.05;
  return withWhite >= withBlack ? Colors.white : Colors.black;
}

/// Builds the Arsenal [ThemeData], optionally rebranded.
///
/// A custom [accent] is also used as the accent fill, with black or white [onAccent] picked by contrast and the
/// background [glow] derived from it.
ThemeData arsenalTheme({Color? accent, Color? onAccent, Color? glow}) {
  final custom = accent != null && accent != ArsenalColors.accent;
  final brand = ArsenalTheme(
    accent: accent ?? ArsenalColors.accent,
    accentStrong: custom ? accent : ArsenalColors.accentStrong,
    onAccent: onAccent ?? (custom ? _bestContrast(accent) : ArsenalColors.onAccent),
    glow: glow ?? (custom ? Color.lerp(Colors.black, accent, 0.17)! : ArsenalColors.gradientCenter),
  );

  final scheme = ColorScheme.dark(
    primary: brand.accent,
    onPrimary: brand.onAccent,
    primaryContainer: brand.accentStrong,
    onPrimaryContainer: brand.onAccent,
    secondary: brand.accent,
    onSecondary: brand.onAccent,
    secondaryContainer: ArsenalColors.surfaceVariant,
    onSecondaryContainer: ArsenalColors.onBackground,
    surface: ArsenalColors.surface,
    onSurface: ArsenalColors.onSurface,
    onSurfaceVariant: ArsenalColors.muted,
    surfaceContainerLowest: ArsenalColors.background,
    surfaceContainerLow: ArsenalColors.surface,
    surfaceContainer: ArsenalColors.surface,
    surfaceContainerHigh: ArsenalColors.surfaceVariant,
    surfaceContainerHighest: ArsenalColors.surfaceVariant,
    surfaceTint: Colors.transparent,
    outline: ArsenalColors.muted,
    outlineVariant: ArsenalColors.border,
    inverseSurface: ArsenalColors.onBackground,
    onInverseSurface: ArsenalColors.background,
    error: ArsenalColors.error,
    scrim: ArsenalColors.scrim,
  );

  // A zero-radius shape: Material's defaults are rounded.
  const sharp = RoundedRectangleBorder();
  const outlined = RoundedRectangleBorder(side: BorderSide(color: ArsenalColors.border));
  const buttonSize = Size(64, ArsenalSpacing.minTapTarget);
  const buttonText = ArsenalTypography.buttonLabel;

  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: color, width: width),
  );

  // Maps rather than closures, so that equal inputs build equal themes.
  WidgetStateProperty<Color?> whenSelected(Color selected, [Color? other, Color disabled = ArsenalColors.inactive]) =>
      WidgetStateProperty<Color?>.fromMap(<WidgetStatesConstraint, Color?>{
        WidgetState.disabled: disabled,
        WidgetState.selected: selected,
        WidgetState.any: other,
      });

  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ArsenalColors.background,
    canvasColor: ArsenalColors.surface,
    colorScheme: scheme,
    fontFamily: ArsenalTypography.body.fontFamily,
    textTheme: TextTheme(
      displayLarge: ArsenalTypography.hero,
      displayMedium: ArsenalTypography.displayLarge,
      displaySmall: ArsenalTypography.displayMedium,
      headlineLarge: ArsenalTypography.displayMedium,
      headlineMedium: ArsenalTypography.displayMedium.copyWith(fontSize: 28),
      headlineSmall: ArsenalTypography.subheadingLarge,
      titleLarge: ArsenalTypography.subheadingLarge,
      titleMedium: ArsenalTypography.subheadingMedium,
      titleSmall: ArsenalTypography.labelEmphasis.copyWith(fontSize: 14),
      bodyLarge: ArsenalTypography.body,
      bodyMedium: ArsenalTypography.bodySmall,
      bodySmall: ArsenalTypography.label,
      labelLarge: ArsenalTypography.buttonLabel,
      labelMedium: ArsenalTypography.label,
      labelSmall: ArsenalTypography.label.copyWith(fontSize: 11),
    ),
    splashFactory: NoSplash.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brand.accentStrong,
        foregroundColor: brand.onAccent,
        minimumSize: buttonSize,
        shape: sharp,
        textStyle: buttonText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ArsenalColors.surfaceVariant,
        foregroundColor: ArsenalColors.onBackground,
        minimumSize: buttonSize,
        elevation: 0,
        shape: sharp,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            foregroundColor: brand.accent,
            minimumSize: buttonSize,
            shape: sharp,
            textStyle: buttonText,
          ).copyWith(
            side: WidgetStateBorderSide.fromMap(<WidgetStatesConstraint, BorderSide?>{
              WidgetState.disabled: const BorderSide(color: ArsenalColors.inactive, width: 1.5),
              WidgetState.any: BorderSide(color: brand.accent, width: 1.5),
            }),
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: brand.accent,
        minimumSize: buttonSize,
        shape: sharp,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(shape: sharp)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ArsenalColors.surfaceVariant,
      border: inputBorder(ArsenalColors.border),
      enabledBorder: inputBorder(ArsenalColors.border),
      disabledBorder: inputBorder(ArsenalColors.border),
      focusedBorder: inputBorder(brand.accent, 1.5),
      errorBorder: inputBorder(ArsenalColors.error),
      focusedErrorBorder: inputBorder(ArsenalColors.error, 1.5),
      labelStyle: ArsenalTypography.body.copyWith(color: ArsenalColors.muted),
      hintStyle: ArsenalTypography.body.copyWith(color: ArsenalColors.muted),
      helperStyle: ArsenalTypography.label.copyWith(color: ArsenalColors.muted),
      errorStyle: ArsenalTypography.label.copyWith(color: ArsenalColors.error),
    ),
    cardTheme: const CardThemeData(color: ArsenalColors.surface, elevation: 0, shape: outlined),
    dialogTheme: DialogThemeData(
      backgroundColor: ArsenalColors.surface,
      elevation: 0,
      shape: outlined,
      barrierColor: ArsenalColors.scrim,
      titleTextStyle: ArsenalTypography.displayMedium.copyWith(fontSize: 24),
      contentTextStyle: ArsenalTypography.body.copyWith(color: ArsenalColors.onSurface),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ArsenalColors.surface,
      contentTextStyle: ArsenalTypography.bodySmall,
      actionTextColor: brand.accent,
      elevation: 0,
      shape: outlined,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: ArsenalColors.surface,
      modalBackgroundColor: ArsenalColors.surface,
      modalBarrierColor: ArsenalColors.scrim,
      elevation: 0,
      modalElevation: 0,
      shape: sharp,
    ),
    switchTheme: SwitchThemeData(
      // Disabled keeps a visible thumb, so on and off can still be told apart.
      thumbColor: whenSelected(brand.onAccent, ArsenalColors.muted, ArsenalColors.muted),
      trackColor: whenSelected(brand.accentStrong, ArsenalColors.surfaceVariant),
      trackOutlineColor: whenSelected(Colors.transparent, ArsenalColors.muted),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: whenSelected(brand.accentStrong, Colors.transparent),
      checkColor: WidgetStatePropertyAll(brand.onAccent),
      shape: sharp,
    ),
    radioTheme: RadioThemeData(fillColor: whenSelected(brand.accent, ArsenalColors.muted)),
    sliderTheme: SliderThemeData(
      activeTrackColor: brand.accent,
      inactiveTrackColor: ArsenalColors.border,
      thumbColor: brand.accent,
      overlayColor: brand.accent.withValues(alpha: 0.2),
      trackShape: const RectangularSliderTrackShape(),
      valueIndicatorColor: ArsenalColors.surfaceVariant,
      valueIndicatorTextStyle: ArsenalTypography.mono,
    ),
    scrollbarTheme: const ScrollbarThemeData(
      radius: Radius.zero,
      thickness: WidgetStatePropertyAll(4),
      thumbColor: WidgetStatePropertyAll(ArsenalColors.inactive),
    ),
    dividerTheme: const DividerThemeData(color: ArsenalColors.border, thickness: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: brand.accent, linearTrackColor: ArsenalColors.border),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ArsenalColors.surfaceVariant,
        border: Border.all(color: ArsenalColors.border),
      ),
      textStyle: ArsenalTypography.label,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: ArsenalColors.onSurface,
      textColor: ArsenalColors.onBackground,
      selectedColor: brand.accent,
      shape: sharp,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: ArsenalColors.surfaceVariant,
      elevation: 0,
      shape: outlined,
      textStyle: ArsenalTypography.bodySmall,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: brand.accent,
      unselectedLabelColor: ArsenalColors.muted,
      labelStyle: ArsenalTypography.buttonLabel,
      unselectedLabelStyle: ArsenalTypography.buttonLabel,
      dividerColor: ArsenalColors.border,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        border: Border(bottom: BorderSide(color: brand.accent, width: 2)),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: brand.accent,
      selectionColor: brand.accent.withValues(alpha: 0.35),
      selectionHandleColor: brand.accent,
    ),
    extensions: [brand],
  );
}
