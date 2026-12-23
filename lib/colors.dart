import 'package:flutter/material.dart';

/// The Arsenal colour tokens.
abstract final class ArsenalColors {
  /// Page background (AMOLED black).
  static const Color background = Color(0xFF000000);

  /// Cards and containers.
  static const Color surface = Color(0xFF111111);

  /// Elevated surfaces and input fields.
  static const Color surfaceVariant = Color(0xFF1C1C1C);

  /// Brand red: active states and highlights.
  static const Color accent = Color(0xFFFC0053);

  /// Accent at 20% opacity, for selection overlays and glows.
  static const Color accentDim = Color(0x33FC0053);

  /// Darker accent used as a fill under white text.
  static const Color accentStrong = Color(0xFFE6004C);

  /// Text and icons drawn on an accent fill.
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Primary text.
  static const Color onBackground = Color(0xFFF0F0F0);

  /// Secondary text on surfaces.
  static const Color onSurface = Color(0xFFCCCCCC);

  /// Captions, placeholders and inactive items. Meets WCAG AA on background and surface.
  static const Color muted = Color(0xFF8C8C8C);

  /// Non-text marks for steps or items not yet reached.
  static const Color inactive = Color(0xFF4A4A4A);

  /// Dividers and card outlines.
  static const Color border = Color(0xFF2A2A2A);

  /// Error states.
  static const Color error = Color(0xFFFF4444);

  /// Success states.
  static const Color success = Color(0xFF00E676);

  /// Warning states.
  static const Color warning = Color(0xFFFF9800);

  /// Informational states.
  static const Color info = Color(0xFF00BCD4);

  /// Image overlays and modal barriers (60% black).
  static const Color scrim = Color(0x99000000);

  /// Top of the radial background glow.
  static const Color gradientCenter = Color(0xFF2B0017);
}
