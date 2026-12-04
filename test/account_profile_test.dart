import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/account/account_profile.dart';

void main() {
  final created = DateTime.utc(2026, 1, 1, 10);
  final updated = DateTime.utc(2026, 1, 2, 10);

  AccountProfile profile({
    String uid = 'auth-uid-1',
    String displayName = 'Learner One',
    String email = 'Learner@example.com',
    AccountRole role = AccountRole.student,
    AccountStatus status = AccountStatus.active,
    DateTime? createdAt,
    DateTime? updatedAt,
    int schemaVersion = 1,
  }) => AccountProfile(
        uid: uid,
        displayName: displayName,
        email: email,
        role: role,
        status: status,
        createdAt: createdAt ?? created,
        updatedAt: updatedAt ?? updated,
        schemaVersion: schemaVersion,
      );

  test('serializes and restores a profile without credentials', () {
    final original = profile(role: AccountRole.instructor);
    final restored = AccountProfile.fromMap(original.toMap());

    expect(restored.uid, original.uid);
    expect(restored.displayName, original.displayName);
    expect(restored.email, 'learner@example.com');
    expect(restored.role, AccountRole.instructor);
    expect(restored.status, AccountStatus.active);
    expect(restored.createdAt, created);
    expect(restored.updatedAt, updated);
    expect(restored.toMap().containsKey('password'), isFalse);
  });

  test('rejects a blank authentication UID', () {
    expect(() => profile(uid: '  '), throwsArgumentError);
  });

  test('rejects a blank display name', () {
    expect(() => profile(displayName: '  '), throwsArgumentError);
  });

  test('rejects an invalid email address', () {
    expect(() => profile(email: 'not-an-email'), throwsArgumentError);
  });

  test('rejects an unsupported schema version', () {
    expect(() => profile(schemaVersion: 2), throwsArgumentError);
  });

  test('rejects an update time earlier than account creation', () {
    expect(
      () => profile(createdAt: updated, updatedAt: created),
      throwsArgumentError,
    );
  });

  test('rejects unknown roles during deserialization', () {
    final map = profile().toMap()..['role'] = 'owner';
    expect(() => AccountProfile.fromMap(map), throwsArgumentError);
  });

  test('rejects unknown statuses during deserialization', () {
    final map = profile().toMap()..['status'] = 'deleted';
    expect(() => AccountProfile.fromMap(map), throwsArgumentError);
  });

  test('round-trips every supported account role', () {
    for (final role in AccountRole.values) {
      final restored = AccountProfile.fromMap(profile(role: role).toMap());
      expect(restored.role, role);
    }
  });

  test('round-trips every supported account status', () {
    for (final status in AccountStatus.values) {
      final restored = AccountProfile.fromMap(profile(status: status).toMap());
      expect(restored.status, status);
    }
  });
}
