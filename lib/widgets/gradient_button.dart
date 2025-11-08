import 'package:flutter/material.dart';

/// A reusable button widget with animated gradient overlay.
///
/// Features a black background with a subtle gradient that fades in,
/// and automatic disabled state styling. Used for primary action buttons
/// like "Next" throughout the app.
class GradientButton extends StatefulWidget {
  /// The text label to display on the button
  final String text;

  /// Callback function when button is tapped
  final VoidCallback? onTap;

  /// Whether the button is enabled (affects styling and tap behavior)
  final bool enabled;

  const GradientButton({
    super.key,
    required this.text,
    this.onTap,
    this.enabled = true,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize fade animation controller for gradient effect
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.enabled ? widget.onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 56,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.black, // Base black background
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withOpacity(0.08), // Subtle border
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                // Animated gradient overlay that appears when enabled
                Positioned.fill(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: widget.enabled
                          ? LinearGradient(
                              colors: [
                                Colors.grey.withOpacity(0.15),
                                Colors.grey.withOpacity(0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null, // No gradient when disabled
                    ),
                  ),
                ),
                // Button text centered
                Center(
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      // White when enabled, faded when disabled
                      color: widget.enabled
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
