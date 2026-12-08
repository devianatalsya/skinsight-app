import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand & Surfaces (Figma 01. Color Palette)
  static const Color background = Color(0xFFFDFCF8); // bg/canvas
  static const Color white = Color(0xFFFFFFFF); // bg/surface
  static const Color stone100 = Color(0xFFF5F5F4); // bg/subtle
  static const Color coral = Color(0xFFFFB7B2); // brand/primary
  static const Color lavender = Color(0xFFEFEDF4); // brand/secondary
  static const Color sage = Color(0xFFE8EFE8); // accent/sage
  static const Color peach = Color(0xFFFFD5C2); // accent/peach

  // Text & Borders
  static const Color darkText = Color(0xFF292524); // text/primary
  static const Color mutedText = Color(0xFF78716C); // text/muted
  static const Color stone200 = Color(0xFFE7E5E4); // border/default

  // Status Colors
  static const Color statusGood = Color(0xFF4CAF50); // status/good
  static const Color statusWarning = Color(0xFFFF8A65); // status/warning
  static const Color statusCaution = Color(0xFFFFC107); // status/caution

  // Semantic Status Surfaces & Text
  static const Color statusGoodBg = sage;
  static const Color statusGoodText = Color(0xFF2D6A4F);
  static const Color statusWarningBg = Color(0xFFFFECE8);
  static const Color statusWarningText = Color(0xFFB94040);
  static const Color statusCautionBg = Color(0xFFFFF8E6);
  static const Color statusCautionText = Color(0xFF7A5C00);

  // Skin Type Accent
  static const Color sensitiveBlush = Color(0xFFF8E8F0);
}
