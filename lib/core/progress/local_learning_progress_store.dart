import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence boundary for lesson completion.
///
/// This implementation is deliberately scoped to the current installation.
/// It does not identify an authenticated learner or synchronize across devices.
class LocalLearningProgressStore {
  const LocalLearningProgressStore();

  String _completedKey(String courseId) =>
      'spa_academy_completed_$courseId';

  String _timestampKey(String courseId, String lessonId) =>
      'spa_academy_completed_at_${courseId}_$lessonId';

  Future<Set<String>> loadCompletedLessonIds(String courseId) async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_completedKey(courseId)) ?? const [])
        .where((id) => id.trim().isNotEmpty)
        .toSet();
  }

  Future<Map<String, DateTime>> loadCompletionTimestamps(
    String courseId,
    Iterable<String> lessonIds,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final result = <String, DateTime>{};
    for (final lessonId in lessonIds) {
      final raw = preferences.getString(_timestampKey(courseId, lessonId));
      final parsed = raw == null ? null : DateTime.tryParse(raw);
      if (parsed != null) result[lessonId] = parsed;
    }
    return Map.unmodifiable(result);
  }

  /// Marks a lesson complete without moving its original completion date.
  Future<void> completeLesson(
    String courseId,
    String lessonId, {
    DateTime? completedAt,
  }) async {
    if (courseId.trim().isEmpty || lessonId.trim().isEmpty) {
      throw ArgumentError('A course ID and lesson ID are required.');
    }
    final preferences = await SharedPreferences.getInstance();
    final key = _completedKey(courseId);
    final completed = (preferences.getStringList(key) ?? const <String>[])
        .where((id) => id.trim().isNotEmpty)
        .toSet()
      ..add(lessonId);
    await preferences.setStringList(key, completed.toList());

    final timestampKey = _timestampKey(courseId, lessonId);
    if (!preferences.containsKey(timestampKey)) {
      await preferences.setString(
        timestampKey,
        (completedAt ?? DateTime.now()).toIso8601String(),
      );
    }
  }
}
