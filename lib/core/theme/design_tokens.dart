import 'package:flutter/material.dart';

/// Central spacing scale. Use these instead of ad-hoc pixel values so the
/// app keeps a calm, consistent rhythm (4pt base grid).
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Horizontal page margin for phone screens.
  static const double screen = 20;

  /// Vertical gap between sibling cards.
  static const double cardGap = 12;

  /// Vertical gap between logical sections.
  static const double sectionGap = 24;

  /// Inner padding of a standard card / section.
  static const double cardPadding = 20;
}

/// Corner radius scale. Flat earthy surfaces, gently rounded — never pill-heavy.
class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  static const BorderRadius card = BorderRadius.all(Radius.circular(14));
  static const BorderRadius field = BorderRadius.all(Radius.circular(12));
  static const BorderRadius badge = BorderRadius.all(Radius.circular(6));
}

/// Minimum interactive touch target (Material / accessibility guidance).
const double kMinTouchTarget = 44;
