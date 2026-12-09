import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../firebase/firebase_providers.dart';

/// Staff roles, read from the `role` custom claim (see firebase/firestore.rules).
enum StaffRole {
  editor('Editor'),
  admin('Admin');

  const StaffRole(this.label);
  final String label;

  static StaffRole? parse(Object? value) =>
      StaffRole.values.where((r) => r.name == value).firstOrNull;
}

/// The signed-in person. [role] is null for accounts without staff access.
class Staff {
  const Staff({required this.uid, this.email, this.displayName, this.role});

  final String uid;
  final String? email;
  final String? displayName;
  final StaffRole? role;

  bool get isStaff => role != null;
  bool get isAdmin => role == StaffRole.admin;
  String get label => displayName?.trim().isNotEmpty == true
      ? displayName!.trim()
      : (email ?? uid);
}

/// Emits on sign-in, sign-out and every ID-token refresh, so a role granted
/// while the portal is open shows up after "Check again".
final authUserProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).idTokenChanges(),
);

final staffProvider = FutureProvider<Staff?>((ref) async {
  final user = await ref.watch(authUserProvider.future);
  if (user == null) return null;
  final token = await user.getIdTokenResult();
  return Staff(
    uid: user.uid,
    email: user.email,
    displayName: user.displayName,
    role: StaffRole.parse(token.claims?['role']),
  );
});

/// The signed-in staff member. Pages behind the router's role gate use it;
/// during sign-out it briefly holds an empty, role-less placeholder.
final currentStaffProvider = Provider<Staff>(
  (ref) => ref.watch(staffProvider).value ?? const Staff(uid: ''),
);
