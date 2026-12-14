import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deletes the signed-in account and everything stored for it on the
/// server (bookmarks, reading history, Premium link). The caller signs out
/// afterwards. Subscriptions are billed by the store or PayPal and are not
/// cancelled by this.
abstract interface class AccountDeleter {
  Future<void> deleteMyAccount();
}

class FunctionsAccountDeleter implements AccountDeleter {
  FunctionsAccountDeleter(this._functions);
  final FirebaseFunctions _functions;

  @override
  Future<void> deleteMyAccount() async {
    await _functions.httpsCallable('deleteMyAccount').call<Map<String, dynamic>>();
  }
}

final accountDeleterProvider = Provider<AccountDeleter>(
  (ref) => FunctionsAccountDeleter(FirebaseFunctions.instance),
);
