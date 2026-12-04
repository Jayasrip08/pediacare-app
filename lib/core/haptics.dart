import 'package:flutter/services.dart';

/// Centralized, zero-overhead haptic feedback helpers.
///
/// All methods are safe no-ops on platforms without a haptic engine.
class Haptics {
  const Haptics._();

  /// Crisp tick for tab switches, chip/filter selection, toggles, and swipes.
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Subtle tap for cards, list items, and secondary buttons.
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Clear confirmation tap for primary CTAs, saves, and bookings.
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Stronger tap for destructive or emergency actions.
  static void heavy() {
    HapticFeedback.heavyImpact();
  }
}
