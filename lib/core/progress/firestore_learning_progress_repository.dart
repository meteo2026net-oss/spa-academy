import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'learning_progress_record.dart';
import 'learning_progress_repository.dart';

/// Firestore-backed progress repository scoped to the currently signed-in UID.
///
/// The authenticated identity is read from FirebaseAuth; callers cannot choose
/// a different owner's document path. Firestore Rules remain the authoritative
/// security boundary and must be deployed before this adapter is enabled.
class FirestoreLearningProgressRepository implements LearningProgressRepository {
  FirestoreLearningProgressRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  void _requireCurrentOwner(String userId) {
    final currentUid = _auth.currentUser?.uid;
    if (currentUid == null || currentUid != userId) {
      throw StateError('Learning progress is available only to its signed-in owner.');
    }
  }

  DocumentReference<Map<String, dynamic>> _progressDocument(
    String userId,
    String courseId,
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection('progress')
      .doc(courseId);

  @override
  Future<LearningProgressRecord?> load({
    required String userId,
    required String courseId,
  }) async {
    if (userId.trim().isEmpty || courseId.trim().isEmpty) {
      throw ArgumentError('A user ID and course ID are required.');
    }
    _requireCurrentOwner(userId);
    final snapshot = await _progressDocument(userId, courseId).get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) return null;
    final record = LearningProgressRecord.fromMap(
      Map<String, Object?>.from(data),
    );
    if (record.userId != userId || record.courseId != courseId) {
      throw const FormatException('Stored progress identity does not match its path.');
    }
    return record;
  }

  @override
  Future<void> save(LearningProgressRecord record) async {
    record.validate();
    _requireCurrentOwner(record.userId);
    final reference = _progressDocument(record.userId, record.courseId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      var value = record;
      if (snapshot.exists) {
        final data = snapshot.data();
        if (data == null) {
          throw const FormatException('Stored progress document is empty.');
        }
        final existing = LearningProgressRecord.fromMap(
          Map<String, Object?>.from(data),
        );
        if (existing.userId != record.userId ||
            existing.courseId != record.courseId) {
          throw const FormatException('Stored progress identity does not match its path.');
        }
        value = existing.merge(record);
      }
      transaction.set(reference, value.toMap());
    });
  }
}
