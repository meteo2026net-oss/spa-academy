import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/progress/learning_progress_record.dart';

void main() {
  final dayOne = DateTime.utc(2026, 12, 1, 9);
  final dayTwo = DateTime.utc(2026, 12, 2, 9);

  LearningProgressRecord record({
    List<String> ids = const ['lesson-1'],
    Map<String, DateTime> timestamps = const {},
    DateTime? updatedAt,
    String userId = 'learner-1',
    String courseId = 'english-a1',
  }) =>
      LearningProgressRecord(
        userId: userId,
        courseId: courseId,
        completedLessonIds: ids,
        completedAt: timestamps,
        updatedAt: updatedAt ?? dayTwo,
      );

  group('LearningProgressRecord', () {
    test('round-trips a Firestore-friendly map without SDK types', () {
      final original = record(
        ids: const ['lesson-1', 'lesson-2'],
        timestamps: {'lesson-1': dayOne},
      );
      final restored = LearningProgressRecord.fromMap(original.toMap());

      expect(restored.userId, original.userId);
      expect(restored.courseId, original.courseId);
      expect(restored.completedLessonIds, original.completedLessonIds);
      expect(restored.completedAt['lesson-1'], dayOne);
      expect(restored.schemaVersion, 1);
    });

    test('rejects blank identities, duplicate IDs, and orphan timestamps', () {
      expect(() => record(userId: '  '), throwsArgumentError);
      expect(
        () => record(ids: const ['lesson-1', 'lesson-1']),
        throwsArgumentError,
      );
      expect(
        () => record(timestamps: {'unknown-lesson': dayOne}),
        throwsArgumentError,
      );
    });

    test('merges offline progress without losing completed lessons', () {
      final left = record(
        ids: const ['lesson-1'],
        timestamps: {'lesson-1': dayOne},
        updatedAt: dayOne,
      );
      final right = record(
        ids: const ['lesson-2'],
        timestamps: {'lesson-2': dayTwo},
        updatedAt: dayTwo,
      );

      final merged = left.merge(right);

      expect(merged.completedLessonIds, ['lesson-1', 'lesson-2']);
      expect(merged.completedAt['lesson-1'], dayOne);
      expect(merged.completedAt['lesson-2'], dayTwo);
      expect(merged.updatedAt, dayTwo);
    });

    test('keeps the earliest completion timestamp when snapshots overlap', () {
      final merged = record(
        timestamps: {'lesson-1': dayTwo},
      ).merge(record(
        timestamps: {'lesson-1': dayOne},
        updatedAt: dayTwo,
      ));

      expect(merged.completedAt['lesson-1'], dayOne);
    });

    test('refuses to merge different learner or course records', () {
      expect(() => record().merge(record(userId: 'learner-2')), throwsArgumentError);
      expect(() => record().merge(record(courseId: 'grammar')), throwsArgumentError);
    });
  });
}
