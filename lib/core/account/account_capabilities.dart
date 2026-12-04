import 'account_profile.dart';

/// Capabilities used to adapt the client experience to an account role.
///
/// This is a UI contract only. It is never an authorization boundary.
/// Firestore Security Rules and trusted Cloud Functions must independently
/// verify the authenticated UID, trusted role claims, account status, and
/// resource scope before allowing any operation.
enum AccountCapability {
  viewPublishedLearningContent,
  manageOwnLearningProgress,
  editOwnProfile,
  createLessonDraft,
  reviewLessonDraft,
  publishApprovedLesson,
  manageBranchMembers,
  manageAccounts,
  viewSecurityAuditLog,
  manageExternalIntegrations,
}

class AccountCapabilities {
  AccountCapabilities._(this._granted);

  final Set<AccountCapability> _granted;

  bool allows(AccountCapability capability) => _granted.contains(capability);

  Set<AccountCapability> get all => Set.unmodifiable(_granted);

  factory AccountCapabilities.forProfile(AccountProfile profile) {
    // Pending, suspended, and closed accounts receive no client capabilities.
    if (profile.status != AccountStatus.active) {
      return AccountCapabilities._(<AccountCapability>{});
    }

    final common = <AccountCapability>{
      AccountCapability.viewPublishedLearningContent,
      AccountCapability.manageOwnLearningProgress,
      AccountCapability.editOwnProfile,
    };

    switch (profile.role) {
      case AccountRole.student:
        break;
      case AccountRole.instructor:
        common.add(AccountCapability.createLessonDraft);
        break;
      case AccountRole.branchManager:
        common.add(AccountCapability.manageBranchMembers);
        break;
      case AccountRole.contentManager:
        common
          ..add(AccountCapability.createLessonDraft)
          ..add(AccountCapability.reviewLessonDraft);
        break;
      case AccountRole.administrator:
        common.addAll(AccountCapability.values);
        break;
    }

    return AccountCapabilities._(common);
  }
}
