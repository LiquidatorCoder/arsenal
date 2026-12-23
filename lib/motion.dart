import 'package:flutter/widgets.dart';

// ignore: avoid_classes_with_only_static_members
/// The Arsenal motion tokens.
abstract final class ArsenalMotion {
  /// Press feedback.
  static const Duration press = Duration(milliseconds: 120);

  /// Colour and state changes.
  static const Duration fast = Duration(milliseconds: 150);

  /// Movement within a component.
  static const Duration standard = Duration(milliseconds: 220);

  /// Large surfaces entering.
  static const Duration slow = Duration(milliseconds: 360);

  /// Default curve for things entering or responding.
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);

  /// Curve for things moving across the screen.
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);

  /// Curve for drawers and sheets.
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);

  /// Returns [duration], or [Duration.zero] when the platform asks for reduced motion.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
