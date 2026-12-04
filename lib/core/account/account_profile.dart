/// Provider-neutral account profile stored separately from authentication secrets.
///
/// This model is a data contract only. A role or status received by a client
/// must never grant access: Firebase Security Rules and trusted server
/// functions must enforce authorization using verified identity and claims.
enum AccountRole {
  student,
  instructor,
  branchManager,
  administrator,
  contentManager,
}

enum AccountStatus {
  pending,
  active,
  suspended,
  closed,
}

class AccountProfile {
  AccountProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.schemaVersion = 1,
  }) {
    validate();
  }

  final String uid;
  final String displayName;
  final String email;
  final AccountRole role;
  final AccountStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int schemaVersion;

  void validate() {
    if (uid.trim().isEmpty) {
      throw ArgumentError.value(uid, 'uid', 'A stable authentication UID is required.');
    }
    if (displayName.trim().isEmpty) {
      throw ArgumentError.value(displayName, 'displayName', 'A display name is required.');
    }
    if (email.trim().isEmpty || !_looksLikeEmail(email.trim())) {
      throw ArgumentError.value(email, 'email', 'A valid email address is required.');
    }
    if (schemaVersion != 1) {
      throw ArgumentError.value(schemaVersion, 'schemaVersion', 'Unsupported version.');
    }
    if (updatedAt.isBefore(createdAt)) {
      throw ArgumentError('updatedAt cannot be earlier than createdAt.');
    }
  }

  static bool _looksLikeEmail(String value) {
    final at = value.indexOf('@');
    return at > 0 && at < value.length - 3 &&
        value.indexOf('.', at) > at + 1 &&
        !value.contains(' ');
  }

  Map<String, Object?> toMap() => {
        'schemaVersion': schemaVersion,
        'uid': uid,
        'displayName': displayName.trim(),
        'email': email.trim().toLowerCase(),
        'role': role.name,
        'status': status.name,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory AccountProfile.fromMap(Map<String, Object?> map) {
    final roleName = map['role'] as String;
    final statusName = map['status'] as String;
    final role = AccountRole.values.where((value) => value.name == roleName);
    final status = AccountStatus.values.where((value) => value.name == statusName);
    if (role.isEmpty || status.isEmpty) {
      throw ArgumentError('Unknown account role or status.');
    }
    return AccountProfile(
      uid: map['uid'] as String,
      displayName: map['displayName'] as String,
      email: map['email'] as String,
      role: role.first,
      status: status.first,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      schemaVersion: map['schemaVersion'] as int? ?? 1,
    );
  }
}
