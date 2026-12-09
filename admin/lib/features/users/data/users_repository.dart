import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/staff_user.dart';

final usersRepositoryProvider = Provider((ref) => UsersRepository(() => ref.read(functionsProvider)));

/// Accounts and roles go through Cloud Functions (functions/index.js):
/// listing users and setting custom claims need the Admin SDK.
class UsersRepository {
  UsersRepository(this._functions);
  final FirebaseFunctions Function() _functions;

  Future<(List<StaffUser>, String?)> list({String? pageToken}) async {
    final res = await _functions().httpsCallable('adminListUsers').call({'pageToken': ?pageToken});
    final data = Map<String, dynamic>.from(res.data as Map);
    return (
      [for (final u in data['users'] as List) StaffUser.fromMap(Map<String, dynamic>.from(u as Map))],
      data['nextPageToken'] as String?,
    );
  }

  Future<void> setRole(String uid, StaffRole? role) =>
      _functions().httpsCallable('adminSetUserRole').call({'uid': uid, 'role': role?.name});
}
