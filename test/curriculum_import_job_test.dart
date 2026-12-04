import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/content_import/curriculum_import_job.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 4, 12);

  CurriculumImportJob makeJob() => CurriculumImportJob(
        id: 'import-001',
        academyId: 'languages',
        curriculumId: 'en-custom',
        sourceFileName: 'course-outline.pdf',
        sourceMimeType: 'application/pdf',
        sourceSizeBytes: 1024,
        status: CurriculumImportStatus.uploaded,
        createdAt: createdAt,
        updatedAt: createdAt,
      );

  CurriculumImportJob makeExtractingJob() => makeJob()
      .transitionTo(
        CurriculumImportStatus.queuedForExtraction,
        at: createdAt.add(const Duration(minutes: 1)),
      )
      .transitionTo(
        CurriculumImportStatus.extracting,
        at: createdAt.add(const Duration(minutes: 2)),
      );

  CurriculumImportJob makeReviewJob() => makeExtractingJob().transitionTo(
        CurriculumImportStatus.awaitingReview,
        at: createdAt.add(const Duration(minutes: 3)),
        extractedPageCount: 12,
      );

  group('CurriculumImportJob lifecycle', () {
    test('allows upload to extraction to human review', () {
      final review = makeReviewJob();

      expect(review.status, CurriculumImportStatus.awaitingReview);
      expect(review.extractedPageCount, 12);
      expect(review.canTransitionTo(CurriculumImportStatus.approved), isTrue);
    });

    test('requires a reviewer before approving or rejecting content', () {
      final review = makeReviewJob();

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
      final approved = makeReviewJob().transitionTo(
        CurriculumImportStatus.approved,
        reviewerUid: 'staff-01',
      );
      final published = approved.transitionTo(CurriculumImportStatus.published);

      expect(published.status, CurriculumImportStatus.published);
      expect(published.reviewerUid, 'staff-01');
      expect(published.canTransitionTo(CurriculumImportStatus.failed), isFalse);
    });

    test('allows retry only after a failed extraction', () {
      final failed = makeExtractingJob().transitionTo(CurriculumImportStatus.failed);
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
      expect(
        () => makeExtractingJob().transitionTo(
          CurriculumImportStatus.awaitingReview,
          extractedPageCount: 0,
        ),
        throwsArgumentError,
      );
    });

    test('rejects invalid reviewed states on direct construction', () {
      CurriculumImportJob invalid({
        required CurriculumImportStatus status,
        int? pages,
        String? reviewer,
        String? note,
      }) =>
          CurriculumImportJob(
            id: 'import-invalid',
            academyId: 'languages',
            curriculumId: 'en-custom',
            sourceFileName: 'course-outline.pdf',
            sourceMimeType: 'application/pdf',
            sourceSizeBytes: 1024,
            status: status,
            createdAt: createdAt,
            updatedAt: createdAt,
            extractedPageCount: pages,
            reviewerUid: reviewer,
            reviewNote: note,
          );

      expect(
        () => invalid(status: CurriculumImportStatus.awaitingReview),
        throwsArgumentError,
      );
      expect(
        () => invalid(status: CurriculumImportStatus.approved, pages: 12),
        throwsArgumentError,
      );
      expect(
        () => invalid(
          status: CurriculumImportStatus.rejected,
          pages: 12,
          reviewer: 'staff-01',
        ),
        throwsArgumentError,
      );
      expect(
        () => invalid(
          status: CurriculumImportStatus.published,
          pages: 12,
          reviewer: 'staff-01',
        ),
        returnsNormally,
      );
    });

    test('rejects tampered serialized review state', () {
      final map = makeJob().toMap()
        ..['status'] = CurriculumImportStatus.approved.name
        ..['extractedPageCount'] = 12;
      expect(() => CurriculumImportJob.fromMap(map), throwsArgumentError);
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
