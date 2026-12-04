import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/account/account_capabilities.dart';
import 'package:spa_academy/core/account/account_profile.dart';

AccountProfile profile({
  AccountRole role = AccountRole.student,
  AccountStatus status = AccountStatus.active,
}) {
  final now = DateTime.utc(2026, 12, 4);
  return AccountProfile(
    uid: 'user-1',
    displayName: 'Learner',
    email: 'learner@example.com',
    role: role,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('AccountCapabilities', () {
    test('active student receives only learner capabilities', () {
      final capabilities = AccountCapabilities.forProfile(profile());

      expect(capabilities.all, {
        AccountCapability.viewPublishedLearningContent,
        AccountCapability.manageOwnLearningProgress,
        AccountCapability.editOwnProfile,
      });
      expect(capabilities.all, isNot(contains(AccountCapability.manageAccounts)));
    });

    test('instructor can create drafts but cannot publish or administer', () {
      final capabilities = AccountCapabilities.forProfile(
        profile(role: AccountRole.instructor),
      );

      expect(capabilities.all, contains(AccountCapability.createLessonDraft));
      expect(capabilities.all, isNot(contains(AccountCapability.publishApprovedLesson)));
      expect(capabilities.all, isNot(contains(AccountCapability.manageAccounts)));
    });

    test('content manager can review drafts but cannot publish', () {
      final capabilities = AccountCapabilities.forProfile(
        profile(role: AccountRole.contentManager),
      );

      expect(capabilities.all, contains(AccountCapability.reviewLessonDraft));
      expect(capabilities.all, isNot(contains(AccountCapability.publishApprovedLesson)));
      expect(capabilities.all, isNot(contains(AccountCapability.manageExternalIntegrations)));
    });

    test('branch manager receives branch-scoped UI capability only', () {
      final capabilities = AccountCapabilities.forProfile(
        profile(role: AccountRole.branchManager),
      );

      expect(capabilities.all, contains(AccountCapability.manageBranchMembers));
      expect(capabilities.all, isNot(contains(AccountCapability.manageAccounts)));
    });

    test('administrator receives all client capabilities', () {
      final capabilities = AccountCapabilities.forProfile(
        profile(role: AccountRole.administrator),
      );

      expect(capabilities.all, AccountCapability.values.toSet());
    });

    test('non-active accounts receive no capabilities regardless of role', () {
      for (final status in [
        AccountStatus.pending,
        AccountStatus.suspended,
        AccountStatus.closed,
      ]) {
        final capabilities = AccountCapabilities.forProfile(
          profile(role: AccountRole.administrator, status: status),
        );
        expect(capabilities.all, isEmpty, reason: status.name);
      }
    });

    test('exposed capability set cannot mutate internal grants', () {
      final capabilities = AccountCapabilities.forProfile(profile());
      final exposed = capabilities.all;

      expect(() => exposed.add(AccountCapability.manageAccounts), throwsUnsupportedError);
      expect(capabilities.all, isNot(contains(AccountCapability.manageAccounts)));
    });
  });
}
