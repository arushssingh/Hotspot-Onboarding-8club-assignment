import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A custom progress indicator widget with animated wavy lines.
///
/// Displays progress as a wavy line that fills from left to right,
/// with a continuous "snake" animation flowing through the active portion.
/// Used to show onboarding step progress (e.g., "1 of 6 steps").
class ProgressIndicatorWidget extends StatefulWidget {
  /// Current step number in the progress sequence
  final int currentStep;

  /// Total number of steps in the sequence
  final int totalSteps;

  const ProgressIndicatorWidget({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  State<ProgressIndicatorWidget> createState() =>
      _ProgressIndicatorWidgetState();
}

class _ProgressIndicatorWidgetState extends State<ProgressIndicatorWidget>
    with TickerProviderStateMixin {
  AnimationController? _snakeController;

  @override
  void initState() {
    super.initState();

    // Initialize continuous snake animation that flows through the progress bar
    // Duration of 2000ms provides smooth, visible wave motion
    _snakeController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(); // Repeat infinitely for continuous animation
  }

  @override
  void dispose() {
    _snakeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Safety check for null controller
    if (_snakeController == null) {
      return const SizedBox(width: 200, height: 20);
    }

    // Calculate progress as a fraction (0.0 to 1.0)
    final currentProgress = widget.currentStep / widget.totalSteps;

    return SizedBox(
      width: 200,
      height: 20,
      child: AnimatedBuilder(
        // Only rebuild when snake animation updates (not on progress changes)
        animation: _snakeController!,
        builder: (context, child) {
          return CustomPaint(
            painter: WavyProgressPainter(
              progress: currentProgress,
              animationProgress: _snakeController!.value,
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter that draws the wavy progress indicator.
///
/// Creates two wavy lines: a gray inactive line and a purple active line
/// that fills based on progress. The active line has a flowing gradient
/// animation for visual interest.
class WavyProgressPainter extends CustomPainter {
  /// Progress value from 0.0 to 1.0 indicating completion percentage
  final double progress;

  /// Animation value from 0.0 to 1.0 for the flowing gradient effect
  final double animationProgress;

  WavyProgressPainter({
    required this.progress,
    required this.animationProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate width of the active (filled) portion
    final activeWidth = size.width * progress;

    // Visual wave parameters
    final amplitude = 3.5; // Wave height in pixels
    final frequency = 6.0; // Number of complete wave cycles
    final centerY = size.height / 2; // Vertical center of the wave

    // Draw complete background wave (inactive portion - gray)
    final backgroundPath = Path();
    backgroundPath.moveTo(0, centerY);

    // Create smooth wave using sine function
    for (double x = 0; x <= size.width; x += 0.5) {
      final normalizedX = x / size.width; // Normalize to 0.0-1.0 range
      final y =
          centerY + math.sin(normalizedX * math.pi * 2 * frequency) * amplitude;
      backgroundPath.lineTo(x, y);
    }

    // Style for inactive (gray) portion of progress bar
    final backgroundPaint = Paint()
      ..color = Colors.grey.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(backgroundPath, backgroundPaint);

    // Draw active (filled) wave with flowing gradient animation
    if (activeWidth > 0) {
      final activePath = Path();
      activePath.moveTo(0, centerY);

      // Create wave path for active portion only
      for (double x = 0; x <= activeWidth; x += 0.5) {
        final normalizedX = x / size.width;
        final y = centerY +
            math.sin(normalizedX * math.pi * 2 * frequency) * amplitude;
        activePath.lineTo(x, y);
      }

      // Paint configuration for active portion
      final Paint activePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      // Create flowing gradient that moves based on animationProgress
      // This creates the "snake" effect flowing through the progress bar
      final gradient = LinearGradient(
        begin: Alignment(-1.0 + animationProgress, 0),
        end: Alignment(1.0 + animationProgress, 0),
        colors: [
          const Color(0xFF8B8FFF).withOpacity(0.4), // Faded purple
          const Color(0xFF8B8FFF), // Full purple
          const Color(0xFF8B8FFF).withOpacity(0.4), // Faded purple
        ],
        stops: const [0.0, 0.5, 1.0], // Color transition points
        tileMode: TileMode.repeated, // Repeat pattern for continuous flow
      );

      // Apply gradient shader to the paint
      activePaint.shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

      // Draw the active wave path with gradient
      canvas.drawPath(activePath, activePaint);
    }
  }

  /// Repaint when progress or animation values change
  @override
  bool shouldRepaint(WavyProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animationProgress != animationProgress;
  }
}
