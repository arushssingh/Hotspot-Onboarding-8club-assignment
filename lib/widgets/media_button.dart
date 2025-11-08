import 'package:flutter/material.dart';

/// A reusable button widget for media recording controls.
///
/// Displays an icon with a dark background and optional active state
/// indicated by color change. Used for audio and video recording buttons.
class MediaButton extends StatelessWidget {
  /// The icon to display in the button
  final IconData icon;

  /// Callback function when button is tapped
  final VoidCallback onTap;

  /// Whether the button is in active state (changes icon color to purple)
  final bool isActive;

  const MediaButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D), // Dark button background
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withOpacity(0.08), // Subtle white border
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          // Purple when active, white when inactive
          color: isActive ? const Color(0xFF8B8FFF) : Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
