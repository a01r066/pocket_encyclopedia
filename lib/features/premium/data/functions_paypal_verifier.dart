import 'package:cloud_functions/cloud_functions.dart';

import '../domain/web_checkout.dart';

/// `verifyPaypalSubscription` checks with PayPal that the subscription was
/// started for the caller (custom_id == uid) and writes the entitlement.
class FunctionsPaypalVerifier implements PaypalVerifier {
  FunctionsPaypalVerifier(this._functions);
  final FirebaseFunctions _functions;

  @override
  Future<PaypalVerification> verify(String subscriptionId) async {
    try {
      final result = await _functions
          .httpsCallable('verifyPaypalSubscription')
          .call<Map<String, dynamic>>({'subscriptionId': subscriptionId});
      return PaypalVerification.fromJson(Map<String, dynamic>.from(result.data));
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'permission-denied') throw const PaypalOtherAccountException();
      rethrow;
    }
  }
}
