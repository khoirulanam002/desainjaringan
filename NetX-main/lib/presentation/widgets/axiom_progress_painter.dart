import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// A custom geometric progress painter representing Swiss Editorial layout grids.
/// Fulfills §5.2 (CustomPainter progress) and §7 (efficient shouldRepaint check).
class AxiomProgressPainter extends CustomPainter {
  final double progress;

  AxiomProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paintInactive = Paint()
      ..color = AxiomColors.hairline
      ..strokeWidth = 1.0;

    final paintActive = Paint()
      ..color = AxiomColors.ink
      ..strokeWidth = 2.5;

    // Draw a grid of 40 lines across the container width
    const int totalLines = 40;
    final double step = size.width / (totalLines - 1);

    for (int i = 0; i < totalLines; i++) {
      final double x = i * step;
      final double linePosRatio = i / (totalLines - 1);

      if (linePosRatio <= progress) {
        // Active progress line (full height, thicker)
        canvas.drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          paintActive,
        );
      } else {
        // Inactive layout grid line (hairline, centered, shorter)
        canvas.drawLine(
          Offset(x, size.height * 0.15),
          Offset(x, size.height * 0.85),
          paintInactive,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant AxiomProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
