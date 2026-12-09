import '../../../core/auth/staff.dart';

/// A row from the `adminListUsers` Cloud Function.
class StaffUser {
  const StaffUser({
    required this.uid,
    this.email,
    this.displayName,
    this.role,
    this.disabled = false,
    this.createdAt,
    this.lastSignInAt,
    this.providers = const [],
    this.bookmarks,
  });

  factory StaffUser.fromMap(Map<String, dynamic> m) => StaffUser(
        uid: m['uid'] as String,
        email: m['email'] as String?,
        displayName: m['displayName'] as String?,
        role: StaffRole.parse(m['role']),
        disabled: m['disabled'] == true,
        createdAt: DateTime.tryParse('${m['createdAt'] ?? ''}'),
        lastSignInAt: DateTime.tryParse('${m['lastSignInAt'] ?? ''}'),
        providers: [for (final p in (m['providers'] as List? ?? const [])) '$p'],
        bookmarks: (m['bookmarks'] as num?)?.toInt(),
      );

  final String uid;
  final String? email;
  final String? displayName;
  final StaffRole? role;
  final bool disabled;
  final DateTime? createdAt;
  final DateTime? lastSignInAt;
  final List<String> providers;
  final int? bookmarks;

  StaffUser withRole(StaffRole? r) => StaffUser(
        uid: uid, email: email, displayName: displayName, role: r, disabled: disabled,
        createdAt: createdAt, lastSignInAt: lastSignInAt, providers: providers, bookmarks: bookmarks,
      );
}
