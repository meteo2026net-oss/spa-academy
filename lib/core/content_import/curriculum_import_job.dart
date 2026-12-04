/// Domain model for the curriculum document import lifecycle.
///
/// This is a client-side contract only. It does not upload files, extract text,
/// authorize staff, or publish content; those operations must be implemented by
/// trusted Firebase services before this model is connected to production.
enum CurriculumImportStatus {
  uploaded,
  queuedForExtraction,
  extracting,
  awaitingReview,
  approved,
  rejected,
  failed,
  cancelled,
  published,
}

class CurriculumImportJob {
  CurriculumImportJob._({
    required this.id,
    required this.academyId,
    required this.curriculumId,
    required this.sourceFileName,
    required this.sourceMimeType,
    required this.sourceSizeBytes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.extractedPageCount,
    this.reviewerUid,
    this.reviewNote,
  }) {
    if (id.trim().isEmpty ||
        academyId.trim().isEmpty ||
        curriculumId.trim().isEmpty ||
        sourceFileName.trim().isEmpty ||
        sourceMimeType.trim().isEmpty) {
      throw ArgumentError('Import identifiers and source metadata are required.');
    }
    if (sourceSizeBytes <= 0) {
      throw ArgumentError.value(sourceSizeBytes, 'sourceSizeBytes', 'Must be positive.');
    }
    if (updatedAt.isBefore(createdAt)) {
      throw ArgumentError('updatedAt cannot be earlier than createdAt.');
    }
    if (extractedPageCount != null && extractedPageCount! < 0) {
      throw ArgumentError.value(extractedPageCount, 'extractedPageCount');
    }

    // Validate invariants on every construction path, including fromMap().
    const reviewableStatuses = {
      CurriculumImportStatus.awaitingReview,
      CurriculumImportStatus.approved,
      CurriculumImportStatus.rejected,
      CurriculumImportStatus.published,
    };
    if (reviewableStatuses.contains(status) &&
        (extractedPageCount == null || extractedPageCount! <= 0)) {
      throw ArgumentError('A positive extractedPageCount is required after extraction.');
    }
    const reviewerRequiredStatuses = {
      CurriculumImportStatus.approved,
      CurriculumImportStatus.rejected,
      CurriculumImportStatus.published,
    };
    if (reviewerRequiredStatuses.contains(status) &&
        (reviewerUid == null || reviewerUid!.trim().isEmpty)) {
      throw ArgumentError('A reviewer identity is required for reviewed content.');
    }
    if (status == CurriculumImportStatus.rejected &&
        (reviewNote == null || reviewNote!.trim().isEmpty)) {
      throw ArgumentError('Rejected imports require a review note.');
    }
  }

  factory CurriculumImportJob({
    required String id,
    required String academyId,
    required String curriculumId,
    required String sourceFileName,
    required String sourceMimeType,
    required int sourceSizeBytes,
    required CurriculumImportStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
    int? extractedPageCount,
    String? reviewerUid,
    String? reviewNote,
  }) =>
      CurriculumImportJob._(
        id: id,
        academyId: academyId,
        curriculumId: curriculumId,
        sourceFileName: sourceFileName,
        sourceMimeType: sourceMimeType,
        sourceSizeBytes: sourceSizeBytes,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
        extractedPageCount: extractedPageCount,
        reviewerUid: reviewerUid,
        reviewNote: reviewNote,
      );

  final String id;
  final String academyId;
  final String curriculumId;
  final String sourceFileName;
  final String sourceMimeType;
  final int sourceSizeBytes;
  final CurriculumImportStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? extractedPageCount;
  final String? reviewerUid;
  final String? reviewNote;

  bool canTransitionTo(CurriculumImportStatus next) {
    final allowed = switch (status) {
      CurriculumImportStatus.uploaded => {
          CurriculumImportStatus.queuedForExtraction,
          CurriculumImportStatus.cancelled,
        },
      CurriculumImportStatus.queuedForExtraction => {
          CurriculumImportStatus.extracting,
          CurriculumImportStatus.cancelled,
        },
      CurriculumImportStatus.extracting => {
          CurriculumImportStatus.awaitingReview,
          CurriculumImportStatus.failed,
        },
      CurriculumImportStatus.awaitingReview => {
          CurriculumImportStatus.approved,
          CurriculumImportStatus.rejected,
        },
      CurriculumImportStatus.approved => {CurriculumImportStatus.published},
      CurriculumImportStatus.failed => {
          CurriculumImportStatus.queuedForExtraction,
          CurriculumImportStatus.cancelled,
        },
      CurriculumImportStatus.rejected ||
      CurriculumImportStatus.cancelled ||
      CurriculumImportStatus.published =>
        <CurriculumImportStatus>{},
    };
    return allowed.contains(next);
  }

  CurriculumImportJob transitionTo(
    CurriculumImportStatus next, {
    DateTime? at,
    int? extractedPageCount,
    String? reviewerUid,
    String? reviewNote,
  }) {
    if (!canTransitionTo(next)) {
      throw StateError('Invalid import transition: ${status.name} -> ${next.name}.');
    }
    final changedAt = at ?? DateTime.now();
    if (changedAt.isBefore(updatedAt)) {
      throw ArgumentError('Transition time cannot be earlier than updatedAt.');
    }
    if (next == CurriculumImportStatus.awaitingReview &&
        (extractedPageCount == null || extractedPageCount <= 0)) {
      throw ArgumentError('A positive extractedPageCount is required for review.');
    }
    if (next == CurriculumImportStatus.approved &&
        (reviewerUid == null || reviewerUid.trim().isEmpty)) {
      throw ArgumentError('An authenticated reviewer is required for approval.');
    }
    if (next == CurriculumImportStatus.rejected &&
        ((reviewerUid == null || reviewerUid.trim().isEmpty) ||
            (reviewNote == null || reviewNote.trim().isEmpty))) {
      throw ArgumentError('A reviewer and rejection note are required.');
    }

    return CurriculumImportJob._(
      id: id,
      academyId: academyId,
      curriculumId: curriculumId,
      sourceFileName: sourceFileName,
      sourceMimeType: sourceMimeType,
      sourceSizeBytes: sourceSizeBytes,
      status: next,
      createdAt: createdAt,
      updatedAt: changedAt,
      extractedPageCount: extractedPageCount ?? this.extractedPageCount,
      reviewerUid: reviewerUid ?? this.reviewerUid,
      reviewNote: reviewNote ?? this.reviewNote,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'academyId': academyId,
        'curriculumId': curriculumId,
        'sourceFileName': sourceFileName,
        'sourceMimeType': sourceMimeType,
        'sourceSizeBytes': sourceSizeBytes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'extractedPageCount': extractedPageCount,
        'reviewerUid': reviewerUid,
        'reviewNote': reviewNote,
      };

  factory CurriculumImportJob.fromMap(Map<String, Object?> map) {
    final statusName = map['status'] as String?;
    CurriculumImportStatus? parsedStatus;
    for (final candidate in CurriculumImportStatus.values) {
      if (candidate.name == statusName) {
        parsedStatus = candidate;
        break;
      }
    }
    if (parsedStatus == null) {
      throw FormatException('Unknown curriculum import status: $statusName');
    }

    return CurriculumImportJob(
      id: map['id'] as String,
      academyId: map['academyId'] as String,
      curriculumId: map['curriculumId'] as String,
      sourceFileName: map['sourceFileName'] as String,
      sourceMimeType: map['sourceMimeType'] as String,
      sourceSizeBytes: map['sourceSizeBytes'] as int,
      status: parsedStatus,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      extractedPageCount: map['extractedPageCount'] as int?,
      reviewerUid: map['reviewerUid'] as String?,
      reviewNote: map['reviewNote'] as String?,
    );
  }
}
