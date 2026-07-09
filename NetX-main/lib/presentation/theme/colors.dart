import 'package:flutter/material.dart';

/// Design tokens for AXIOM - Swiss Editorial Design System.
/// As per §4.1, color is used structurally, ink represents content, and
/// positive/warning accents are used sparingly.
class AxiomColors {
  AxiomColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF000000);
  
  // Editorial grays
  static const Color editorialGray = Color(0xFF1A1A1A);
  static const Color editorialGrayMedium = Color(0xFF2E2E2E);
  static const Color editorialGrayLight = Color(0xFF888888);
  
  // Thin borders and grid lines
  static const Color hairline = Color(0xFFD8D8D8);
  
  // Sparingly used status indicators
  static const Color accentPositive = Color(0xFF1F7A4D);
  static const Color accentWarning = Color(0xFFB3261E);
}
