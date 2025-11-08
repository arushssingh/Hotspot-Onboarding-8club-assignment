import 'package:flutter/material.dart';

/// Custom painter that draws diagonal wavy lines across the canvas
/// with a gradient fade effect from top-left to bottom-right.
///
/// This painter creates a subtle background pattern used across
/// the application screens for visual consistency.
class DiagonalLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Configure paint style for stroke-based drawing
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Visual configuration constants
    const spacing = 40.0; // Distance between parallel diagonal lines
    const waveHeight = 8.0; // Amplitude of the wave curves
    const waveLength = 50.0; // Length of each wave segment

    // Create gradient shader for fade effect from visible to transparent
    final fadeGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.06), // More visible at top-left
        Colors.white.withOpacity(0.01), // Nearly transparent at bottom-right
      ],
    );

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final shader = fadeGradient.createShader(rect);

    // Draw multiple diagonal wavy lines across the canvas
    // Start from negative height to ensure full coverage
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      final path = Path();
      var x = i;
      var y = 0.0;

      // Start the path at the top edge
      path.moveTo(x, y);

      // Draw wavy line using quadratic bezier curves
      // Continue until we reach beyond the bottom of the canvas
      while (y < size.height + 100) {
        path.quadraticBezierTo(
          x + waveLength / 2, // Control point X
          y + waveHeight, // Control point Y (creates wave peak)
          x + waveLength, // End point X
          y, // End point Y (returns to baseline)
        );
        // Move diagonally down-right for next wave segment
        x += waveLength;
        y += waveLength;
      }

      // Apply gradient shader and draw the path
      paint.shader = shader;
      canvas.drawPath(path, paint);
    }
  }

  /// No need to repaint as the pattern is static
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
