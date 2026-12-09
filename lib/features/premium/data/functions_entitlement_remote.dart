import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../domain/premium_models.dart';

/// Checks receipts with the `verifyPurchase` Cloud Function, which asks
/// Apple / Google directly, and reads `entitlements/{uid}` (server-written).
class FunctionsEntitlementRemote implements EntitlementRemote {
  FunctionsEntitlementRemote(this._functions, this._db);

  final FirebaseFunctions _functions;
  final FirebaseFirestore _db;

  static const entitlementsPath = 'entitlements';

  @override
  Future<Entitlement> verify(StoreReceipt receipt) async {
    final result = await _functions
        .httpsCallable('verifyPurchase')
        .call<Map<String, dynamic>>(receipt.toJson());
    return Entitlement.fromJson(result.data);
  }

  @override
  Stream<Entitlement> watchAccount(String uid) => _db
      .collection(entitlementsPath)
      .doc(uid)
      .snapshots()
      .map((doc) => Entitlement.fromJson(
            doc.data(),
            toDate: (v) => v is Timestamp ? v.toDate() : null,
          ));
}
