import 'package:flutter/material.dart';
import 'colors.dart';

/// Typography configuration for AXIOM - Swiss Editorial Design System.
/// As per §4.2, uses strong typographic scale, high contrast, and
/// tabular figures for dynamic metrics (speed, ping, jitter) to prevent layout shifts.
class AxiomTypography {
  AxiomTypography._();

  static const List<FontFeature> _tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  /// Hero metric display (e.g., speed test primary speed number)
  static const TextStyle heroMetric = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.w900,
    height: 0.85,
    letterSpacing: -4.0,
    color: AxiomColors.ink,
    fontFeatures: _tabularFeatures,
  );

  /// Secondary large metrics (e.g., Ping, Jitter, or detail speed values)
  static const TextStyle secondaryMetric = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.5,
    color: AxiomColors.ink,
    fontFeatures: _tabularFeatures,
  );

  /// Number indicators (e.g., "01 / 04") used for section indices
  static const TextStyle indexIndicator = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w300,
    letterSpacing: -1.0,
    color: AxiomColors.ink,
  );

  /// Primary sections or large titles
  static const TextStyle sectionHeading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AxiomColors.ink,
  );

  /// Sub-headings or block headers
  static const TextStyle subHeading = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AxiomColors.editorialGray,
  );

  /// Body text
  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AxiomColors.editorialGray,
  );

  /// Bold body text
  static const TextStyle bodyBold = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AxiomColors.editorialGray,
  );

  /// Data labels, titles of fields
  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AxiomColors.editorialGrayMedium,
  );

  /// Smallest metadata, units, and timestamps
  static const TextStyle metadata = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AxiomColors.editorialGrayLight,
  );
}
