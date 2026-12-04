import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/content_import/curriculum_import_job.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 4, 12);

  CurriculumImportJob makeJob({
    CurriculumImportStatus status = CurriculumImportStatus.uploaded,
  }) =>
      CurriculumImportJob(
        id: 'import-001',
        academyId: 'languages',
        curriculumId: 'en-custom',
        sourceFileName: 'course-outline.pdf',
        sourceMimeType: 'application/pdf',
        sourceSizeBytes: 1024,
        status: status,
        createdAt: createdAt,
        updatedAt: createdAt,
      );

  group('CurriculumImportJob lifecycle', () {
    test('allows upload to extraction to human review', () {
      final queued = makeJob().transitionTo(
        CurriculumImportStatus.queuedForExtraction,
        at: createdAt.add(const Duration(minutes: 1)),
      );
      final extracting = queued.transitionTo(
        CurriculumImportStatus.extracting,
        at: createdAt.add(const Duration(minutes: 2)),
      );
      final review = extracting.transitionTo(
        CurriculumImportStatus.awaitingReview,
        at: createdAt.add(const Duration(minutes: 3)),
        extractedPageCount: 12,
      );

      expect(review.status, CurriculumImportStatus.awaitingReview);
      expect(review.extractedPageCount, 12);
      expect(review.canTransitionTo(CurriculumImportStatus.approved), isTrue);
    });

    test('requires a reviewer before approving or rejecting content', () {
      final review = makeJob(status: CurriculumImportStatus.awaitingReview);

      expect(
        () => review.transitionTo(CurriculumImportStatus.approved),
        throwsArgumentError,
      );
      expect(
        () => review.transitionTo(
          CurriculumImportStatus.rejected,
          reviewerUid: 'staff-01',
        ),
        throwsArgumentError,
      );
      expect(
        () => review.transitionTo(
          CurriculumImportStatus.rejected,
          reviewerUid: 'staff-01',
          reviewNote: 'Source rights could not be verified.',
        ),
        returnsNormally,
      );
    });

    test('does not allow publishing before approval', () {
      expect(
        () => makeJob().transitionTo(CurriculumImportStatus.published),
        throwsStateError,
      );
      final review = makeJob(status: CurriculumImportStatus.awaitingReview);
      final approved = review.transitionTo(
        CurriculumImportStatus.approved,
        reviewerUid: 'staff-01',
      );
      final published = approved.transitionTo(
        CurriculumImportStatus.published,
      );

      expect(published.status, CurriculumImportStatus.published);
      expect(published.reviewerUid, 'staff-01');
      expect(published.canTransitionTo(CurriculumImportStatus.failed), isFalse);
    });

    test('allows retry only after a failed extraction', () {
      final failed = makeJob(status: CurriculumImportStatus.extracting)
          .transitionTo(CurriculumImportStatus.failed);
      expect(failed.canTransitionTo(CurriculumImportStatus.queuedForExtraction), isTrue);
      expect(failed.canTransitionTo(CurriculumImportStatus.published), isFalse);
    });

    test('rejects backwards timestamps and empty extraction results', () {
      final job = makeJob();
      expect(
        () => job.transitionTo(
          CurriculumImportStatus.queuedForExtraction,
          at: createdAt.subtract(const Duration(seconds: 1)),
        ),
        throwsArgumentError,
      );
      final extracting = job
          .transitionTo(CurriculumImportStatus.queuedForExtraction)
          .transitionTo(CurriculumImportStatus.extracting);
      expect(
        () => extracting.transitionTo(
          CurriculumImportStatus.awaitingReview,
          extractedPageCount: 0,
        ),
        throwsArgumentError,
      );
    });

    test('serializes and restores the import record', () {
      final original = makeJob().transitionTo(
        CurriculumImportStatus.queuedForExtraction,
        at: createdAt.add(const Duration(minutes: 1)),
      );
      final restored = CurriculumImportJob.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.status, original.status);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.sourceFileName, original.sourceFileName);
    });

    test('rejects unknown serialized statuses', () {
      final map = makeJob().toMap()..['status'] = 'unknown';
      expect(() => CurriculumImportJob.fromMap(map), throwsFormatException);
    });
  });
}
