import 'package:flutter/material.dart';

/// Centralized spacing, corner radius, and elevation tokens
/// matching Figma `03. Spacing, Radius & Elevation`.
class AppSpacing {
  AppSpacing._();

  // Spacing scale
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Layout padding
  static const double screenHorizontal = 24.0;

  // Corner radii
  static const double radiusSm = 14.0; // nav pill, small cards
  static const double radiusMd = 20.0; // standard cards, floating nav container
  static const double radiusPill = 32.0; // pill buttons, hero cards

  // Elevations / Shadows
  static List<BoxShadow> get cardSoft => const [
        BoxShadow(
          color: Color(0x0A000000), // #0000000A (4% black)
          blurRadius: 12,
          offset: Offset(0, 2),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get floatingNav => const [
        BoxShadow(
          color: Color(0x0F000000), // #0000000F (6% black)
          blurRadius: 24,
          offset: Offset(0, 6),
          spreadRadius: 0,
        ),
      ];
}
