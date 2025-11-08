import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience.dart';
import '../services/api_service.dart';

/// Provider for the API service singleton.
/// Makes the API service available throughout the app via dependency injection.
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// Provider that fetches the list of available experiences from the API.
/// Automatically caches the result and handles loading/error states.
final experiencesProvider = FutureProvider<List<Experience>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getExperiences();
});

/// State class for managing selected experiences and description.
///
/// Holds the set of selected experience IDs and the user's description text.
/// Immutable state object following Riverpod best practices.
class SelectedExperiencesState {
  /// Set of IDs for experiences that the user has selected
  final Set<int> selectedIds;

  /// User's description text for their experience preferences
  final String description;

  SelectedExperiencesState({
    this.selectedIds = const {},
    this.description = '',
  });

  /// Creates a copy of this state with optional field replacements.
  /// Used for immutable state updates.
  SelectedExperiencesState copyWith({
    Set<int>? selectedIds,
    String? description,
  }) {
    return SelectedExperiencesState(
      selectedIds: selectedIds ?? this.selectedIds,
      description: description ?? this.description,
    );
  }
}

/// State notifier for managing selected experiences.
///
/// Handles toggling experience selection, updating description text,
/// and clearing all selections.
class SelectedExperiencesNotifier
    extends StateNotifier<SelectedExperiencesState> {
  SelectedExperiencesNotifier() : super(SelectedExperiencesState());

  /// Toggles the selection state of an experience by ID.
  /// Adds the ID if not selected, removes it if already selected.
  void toggleExperience(int id) {
    final newSet = Set<int>.from(state.selectedIds);
    if (newSet.contains(id)) {
      newSet.remove(id);
    } else {
      newSet.add(id);
    }
    state = state.copyWith(selectedIds: newSet);
  }

  /// Updates the description text for the user's experience preferences.
  void updateDescription(String text) {
    state = state.copyWith(description: text);
  }

  /// Clears all selections and resets state to initial values.
  void clearSelection() {
    state = SelectedExperiencesState();
  }
}

/// Provider for selected experiences state management.
/// Exposes the notifier for updating state and the state itself for reading.
final selectedExperiencesProvider = StateNotifierProvider<
    SelectedExperiencesNotifier, SelectedExperiencesState>(
  (ref) => SelectedExperiencesNotifier(),
);

/// State class for managing question answers (text, audio, video).
class QuestionAnswerState {
  /// User's text answer to the question
  final String textAnswer;

  /// File path to recorded audio answer (null if no audio recorded)
  final String? audioPath;

  /// File path to recorded video answer (null if no video recorded)
  final String? videoPath;

  QuestionAnswerState({
    this.textAnswer = '',
    this.audioPath,
    this.videoPath,
  });

  /// Creates a copy of this state with optional field replacements.
  /// Used for immutable state updates.
  QuestionAnswerState copyWith({
    String? textAnswer,
    String? audioPath,
    String? videoPath,
  }) {
    return QuestionAnswerState(
      textAnswer: textAnswer ?? this.textAnswer,
      audioPath: audioPath,
      videoPath: videoPath,
    );
  }
}

/// State notifier for managing question answers.
///
/// Handles updating text answers and managing audio/video recording paths.
class QuestionAnswerNotifier extends StateNotifier<QuestionAnswerState> {
  QuestionAnswerNotifier() : super(QuestionAnswerState());

  /// Updates the text answer for the current question.
  void updateTextAnswer(String text) {
    state = state.copyWith(textAnswer: text);
  }

  /// Sets the file path for a recorded audio answer.
  void setAudioPath(String? path) {
    state = state.copyWith(audioPath: path);
  }

  /// Sets the file path for a recorded video answer.
  void setVideoPath(String? path) {
    state = state.copyWith(videoPath: path);
  }

  /// Clears the audio recording path.
  void clearAudio() {
    state = state.copyWith(audioPath: null);
  }

  /// Clears the video recording path.
  void clearVideo() {
    state = state.copyWith(videoPath: null);
  }

  /// Clears all answer data (text, audio, and video).
  void clearAll() {
    state = QuestionAnswerState();
  }
}

/// Provider for question answer state management.
/// Exposes the notifier for updating state and the state itself for reading.
final questionAnswerProvider =
    StateNotifierProvider<QuestionAnswerNotifier, QuestionAnswerState>(
  (ref) => QuestionAnswerNotifier(),
);
