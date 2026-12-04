import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/content/lesson_content_record.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 4, 14);

  LessonContentRecord draft() => LessonContentRecord(
        id: 'lesson-001',
        academyId: 'languages',
        curriculumId: 'en-custom',
        languageTag: 'en-GB',
        title: 'Introducing yourself',
        learningObjectives: const ['Introduce yourself using a simple sentence.'],
        blocks: const [
          LessonContentBlock(
            id: 'block-1',
            type: LessonBlockType.explanation,
            text: 'Use My name is followed by your name.',
          ),
          LessonContentBlock(
            id: 'block-2',
            type: LessonBlockType.example,
            text: 'My name is Noor.',
          ),
        ],
        status: LessonPublicationStatus.draft,
        createdAt: createdAt,
        updatedAt: createdAt,
        sourceImportId: 'import-001',
      );

  group('LessonContentRecord', () {
    test('requires learning objectives and content blocks', () {
      expect(
        () => LessonContentRecord(
          id: 'lesson',
          academyId: 'languages',
          curriculumId: 'en-custom',
          languageTag: 'en',
          title: 'Title',
          learningObjectives: const [],
          blocks: const [],
          status: LessonPublicationStatus.draft,
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
        throwsArgumentError,
      );
    });

    test('requires private object paths for audio and video', () {
      expect(
        () => const LessonContentBlock(
          id: 'audio-1',
          type: LessonBlockType.audio,
          text: 'Listen and repeat',
        ).validate(),
        throwsArgumentError,
      );
      expect(
        () => const LessonContentBlock(
          id: 'video-1',
          type: LessonBlockType.video,
          text: 'Watch the explanation',
          mediaObjectPath: 'https://example.com/lesson.mp4',
        ).validate(),
        throwsArgumentError,
      );
    });

    test('enforces human review before publication', () {
      final review = draft().transitionTo(
        LessonPublicationStatus.awaitingReview,
        at: createdAt.add(const Duration(minutes: 1)),
      );
      expect(
        () => review.transitionTo(
          LessonPublicationStatus.approved,
          at: createdAt.add(const Duration(minutes: 2)),
        ),
        throwsArgumentError,
      );
      final approved = review.transitionTo(
        LessonPublicationStatus.approved,
        at: createdAt.add(const Duration(minutes: 2)),
        reviewerUid: 'staff-01',
      );
      final published = approved.transitionTo(
        LessonPublicationStatus.published,
        at: createdAt.add(const Duration(minutes: 3)),
      );
      expect(published.status, LessonPublicationStatus.published);
      expect(published.reviewerUid, 'staff-01');
    });

    test('requires a reason when content is rejected', () {
      final review = draft().transitionTo(
        LessonPublicationStatus.awaitingReview,
        at: createdAt.add(const Duration(minutes: 1)),
      );
      expect(
        () => review.transitionTo(
          LessonPublicationStatus.rejected,
          at: createdAt.add(const Duration(minutes: 2)),
          reviewerUid: 'staff-01',
        ),
        throwsArgumentError,
      );
    });

    test('serializes and restores a lesson draft', () {
      final original = draft();
      final restored = LessonContentRecord.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.languageTag, 'en-GB');
      expect(restored.blocks.length, 2);
      expect(restored.sourceImportId, 'import-001');
      expect(restored.status, LessonPublicationStatus.draft);
    });

    test('does not permit publishing rejected content', () {
      final review = draft().transitionTo(
        LessonPublicationStatus.awaitingReview,
        at: createdAt.add(const Duration(minutes: 1)),
      );
      final rejected = review.transitionTo(
        LessonPublicationStatus.rejected,
        at: createdAt.add(const Duration(minutes: 2)),
        reviewerUid: 'staff-01',
        reviewNote: 'Verify source rights.',
      );
      expect(
        () => rejected.transitionTo(
          LessonPublicationStatus.published,
          at: createdAt.add(const Duration(minutes: 3)),
        ),
        throwsStateError,
      );
    });
  });
}
