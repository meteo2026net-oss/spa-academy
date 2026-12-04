import 'dart:collection';

/// Provider-neutral contract for synchronizing a learner's course progress.
///
/// This model is independent of Firebase packages so it can be validated
/// offline and reused by local, Firestore, and test repositories. A client
/// record is data, not authorization: trusted rules/functions must derive the
/// learner identity from the authenticated request.
class LearningProgressRecord {
  LearningProgressRecord({
    required this.userId,
    required this.courseId,
    required Iterable<String> completedLessonIds,
    required Map<String, DateTime> completedAt,
    required this.updatedAt,
    this.schemaVersion = 1,
  })  : completedLessonIds = List.unmodifiable(
          LinkedHashSet<String>.from(completedLessonIds),
        ),
        completedAt = Map.unmodifiable(completedAt) {
    validate();
  }

  final String userId;
  final String courseId;
  final List<String> completedLessonIds;
  final Map<String, DateTime> completedAt;
  final DateTime updatedAt;
  final int schemaVersion;

  void validate() {
    if (userId.trim().isEmpty || courseId.trim().isEmpty) {
      throw ArgumentError('A user ID and course ID are required.');
    }
    if (schemaVersion != 1) {
      throw ArgumentError.value(schemaVersion, 'schemaVersion', 'Unsupported version.');
    }
    if (completedLessonIds.any((id) => id.trim().isEmpty) ||
        completedLessonIds.toSet().length != completedLessonIds.length) {
      throw ArgumentError('Completed lesson IDs must be non-empty and unique.');
    }
    final completed = completedLessonIds.toSet();
    if (completedAt.keys.any((id) => !completed.contains(id))) {
      throw ArgumentError('Completion timestamps must refer to completed lessons.');
    }
    if (completedAt.values.any((date) => date.isAfter(updatedAt))) {
      throw ArgumentError('A completion timestamp cannot be later than updatedAt.');
    }
  }

  /// Merges offline snapshots monotonically: completed lessons are never lost.
  ///
  /// When both snapshots contain a timestamp for a lesson, the earliest
  /// recorded completion is retained to avoid moving activity forward merely
  /// because an old device synchronized later.
  LearningProgressRecord merge(LearningProgressRecord other) {
    if (userId != other.userId || courseId != other.courseId) {
      throw ArgumentError('Only records for the same user and course can merge.');
    }
    final ids = LinkedHashSet<String>.from(completedLessonIds)
      ..addAll(other.completedLessonIds);
    final timestamps = <String, DateTime>{...completedAt};
    for (final entry in other.completedAt.entries) {
      final current = timestamps[entry.key];
      if (current == null || entry.value.isBefore(current)) {
        timestamps[entry.key] = entry.value;
      }
    }
    final mergedUpdatedAt =
        updatedAt.isAfter(other.updatedAt) ? updatedAt : other.updatedAt;
    return LearningProgressRecord(
      userId: userId,
      courseId: courseId,
      completedLessonIds: ids,
      completedAt: timestamps,
      updatedAt: mergedUpdatedAt,
      schemaVersion: schemaVersion,
    );
  }

  Map<String, Object?> toMap() => {
        'schemaVersion': schemaVersion,
        'userId': userId,
        'courseId': courseId,
        'completedLessonIds': completedLessonIds,
        'completedAt': completedAt.map(
          (id, date) => MapEntry(id, date.toUtc().toIso8601String()),
        ),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory LearningProgressRecord.fromMap(Map<String, Object?> map) {
    final rawIds = map['completedLessonIds'] as List<Object?>;
    final rawTimestamps = map['completedAt'] as Map<Object?, Object?>;
    return LearningProgressRecord(
      userId: map['userId'] as String,
      courseId: map['courseId'] as String,
      completedLessonIds: rawIds.cast<String>(),
      completedAt: rawTimestamps.map(
        (key, value) => MapEntry(key as String, DateTime.parse(value as String)),
      ),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      schemaVersion: map['schemaVersion'] as int? ?? 1,
    );
  }
}
