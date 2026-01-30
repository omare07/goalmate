/// GoalMate App Spacing
///
/// Consistent spacing scale for the GoalMate application.
import 'package:flutter/material.dart';

/// Spacing constants
class AppSpacing {
  AppSpacing._();

  // Base spacing unit (4px)
  static const double unit = 4.0;

  // Spacing scale
  static const double xxs = 2.0;   // 0.5 unit
  static const double xs = 4.0;    // 1 unit
  static const double sm = 8.0;    // 2 units
  static const double md = 12.0;   // 3 units
  static const double lg = 16.0;   // 4 units
  static const double xl = 20.0;   // 5 units
  static const double xxl = 24.0;  // 6 units
  static const double xxxl = 32.0; // 8 units

  // Semantic spacing
  static const double pagePadding = 16.0;
  static const double cardPadding = 16.0;
  static const double listItemPadding = 12.0;
  static const double inputPadding = 12.0;

  // Gap between elements
  static const double gapXs = 4.0;
  static const double gapSm = 8.0;
  static const double gapMd = 12.0;
  static const double gapLg = 16.0;
  static const double gapXl = 24.0;

  // Section spacing
  static const double sectionSpacing = 24.0;
  static const double contentSpacing = 16.0;

  // EdgeInsets helpers
  static const EdgeInsets pagePaddingAll = EdgeInsets.all(16.0);
  static const EdgeInsets pagePaddingH = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets pagePaddingV = EdgeInsets.symmetric(vertical: 16.0);

  static const EdgeInsets cardPaddingAll = EdgeInsets.all(16.0);
  static const EdgeInsets cardPaddingH = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets cardPaddingV = EdgeInsets.symmetric(vertical: 12.0);

  static const EdgeInsets inputPaddingAll = EdgeInsets.all(12.0);
  static const EdgeInsets inputPaddingH = EdgeInsets.symmetric(horizontal: 12.0);

  static const EdgeInsets listItemPaddingAll = EdgeInsets.all(12.0);
  static const EdgeInsets listItemPaddingH = EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
}

/// Border radius constants
class AppRadius {
  AppRadius._();

  static const double none = 0.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double full = 9999.0;

  // BorderRadius helpers
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(full));
}

/// Shadow constants
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 15,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 25,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 25,
      offset: Offset(0, 10),
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 50,
      offset: Offset(0, 25),
    ),
  ];
}
