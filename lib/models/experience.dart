/// Data model representing a hotspot experience type.
///
/// Contains all information about an experience option that users
/// can select during the onboarding process.
class Experience {
  /// Unique identifier for the experience
  final int id;

  /// Display name of the experience type
  final String name;

  /// Short tagline describing the experience
  final String tagline;

  /// Detailed description of the experience
  final String description;

  /// URL to the experience's background image
  final String imageUrl;

  /// URL to the experience's icon image
  final String iconUrl;

  Experience({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.imageUrl,
    required this.iconUrl,
  });

  /// Creates an Experience instance from JSON data.
  ///
  /// Provides default empty strings for optional fields.
  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      id: json['id'] as int,
      name: json['name'] as String,
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String,
      iconUrl: json['icon_url'] as String? ?? '',
    );
  }

  /// Converts this Experience instance to JSON format.
  ///
  /// Used for serialization when sending data to the API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'image_url': imageUrl,
      'icon_url': iconUrl,
    };
  }
}
