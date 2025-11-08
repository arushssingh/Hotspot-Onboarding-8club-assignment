import 'package:flutter/material.dart';

/// A reusable text input field with dark theme styling.
///
/// Features a dark gray background, white text, and customizable
/// height, padding, and line limits. Supports tap-to-focus behavior
/// and character count display.
class DarkTextField extends StatelessWidget {
  /// Controller for managing the text input value
  final TextEditingController controller;

  /// Placeholder text to display when field is empty
  final String placeholder;

  /// Maximum number of lines for the text field
  final int maxLines;

  /// Maximum character length (displays counter if set)
  final int? maxLength;

  /// Minimum height constraint for the text field container
  final double? minHeight;

  /// Vertical padding inside the text field
  final double verticalPadding;

  /// Callback when text value changes
  final ValueChanged<String>? onChanged;

  /// Callback when field is tapped (useful for custom focus behavior)
  final VoidCallback? onTap;

  const DarkTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.maxLines = 1,
    this.maxLength,
    this.minHeight,
    this.verticalPadding = 16,
    this.onChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints:
            minHeight != null ? BoxConstraints(minHeight: minHeight!) : null,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A), // Dark gray background
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withOpacity(0.08), // Subtle border
            width: 1,
          ),
        ),
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          onChanged: onChanged,
          style: const TextStyle(
            color: Colors.white, // White text
            fontSize: 16,
            height: 1.5, // Line height for better readability
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.3), // Faded placeholder
              fontSize: 16,
            ),
            border: InputBorder.none, // Remove default border
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: verticalPadding,
            ),
            counterStyle: TextStyle(
              color: Colors.white.withOpacity(0.4), // Character counter style
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
