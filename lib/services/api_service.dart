import 'package:dio/dio.dart';
import '../models/experience.dart';

/// Service class for handling API communication.
///
/// Uses Dio HTTP client to make requests to the backend API.
/// Handles experience data fetching and error management.
class ApiService {
  /// Dio instance configured with base URL and default options
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://staging.chamberofsecrets.8club.co/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  /// Fetches the list of active experiences from the API.
  ///
  /// Returns a list of Experience objects parsed from the API response.
  /// Throws an exception if the request fails or returns an error status.
  Future<List<Experience>> getExperiences() async {
    try {
      // Request only active experiences
      final response = await _dio.get('/experiences', queryParameters: {
        'active': 'true',
      });

      if (response.statusCode == 200) {
        // Parse nested JSON structure
        final data = response.data['data'] as Map<String, dynamic>;
        final experiences = data['experiences'] as List<dynamic>;

        // Convert JSON array to Experience objects
        return experiences
            .map((json) => Experience.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load experiences');
      }
    } catch (e) {
      // Re-throw to allow caller to handle errors
      rethrow;
    }
  }
}
