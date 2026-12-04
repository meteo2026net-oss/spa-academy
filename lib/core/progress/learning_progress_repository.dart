import 'learning_progress_record.dart';

/// Persistence boundary for authenticated learner progress.
abstract interface class LearningProgressRepository {
  Future<LearningProgressRecord?> load({
    required String userId,
    required String courseId,
  });

  /// Saves a snapshot without losing completions already stored remotely.
  Future<void> save(LearningProgressRecord record);
}
