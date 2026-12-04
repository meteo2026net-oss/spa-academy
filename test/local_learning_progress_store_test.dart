import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/core/progress/local_learning_progress_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalLearningProgressStore', () {
    const store = LocalLearningProgressStore();

    test('stores and reloads completed lessons by course', () async {
      await store.completeLesson('english-a1', 'lesson-1');
      await store.completeLesson('english-a1', 'lesson-2');
      await store.completeLesson('grammar', 'lesson-1');

      expect(
        await store.loadCompletedLessonIds('english-a1'),
        {'lesson-1', 'lesson-2'},
      );
      expect(await store.loadCompletedLessonIds('grammar'), {'lesson-1'});
    });

    test('retains the first completion timestamp when a lesson is repeated',
        () async {
      final first = DateTime.utc(2026, 12, 1, 9);
      final later = DateTime.utc(2026, 12, 4, 9);

      await store.completeLesson('english-a1', 'lesson-1', completedAt: first);
      await store.completeLesson('english-a1', 'lesson-1', completedAt: later);

      final timestamps = await store.loadCompletionTimestamps(
        'english-a1',
        const ['lesson-1'],
      );
      expect(timestamps['lesson-1'], first);
    });

    test('returns only parseable timestamps for requested lessons', () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'spa_academy_completed_at_english-a1_lesson-1',
        'not-a-date',
      );
      await store.completeLesson(
        'english-a1',
        'lesson-2',
        completedAt: DateTime.utc(2026, 12, 2),
      );

      final timestamps = await store.loadCompletionTimestamps(
        'english-a1',
        const ['lesson-1', 'lesson-2', 'lesson-3'],
      );
      expect(timestamps.keys, ['lesson-2']);
    });

    test('rejects blank course or lesson identifiers', () async {
      await expectLater(
        store.completeLesson(' ', 'lesson-1'),
        throwsArgumentError,
      );
      await expectLater(
        store.completeLesson('english-a1', ' '),
        throwsArgumentError,
      );
    });
  });
}
