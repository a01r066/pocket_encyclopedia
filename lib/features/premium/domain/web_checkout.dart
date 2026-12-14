import '../../../flavors.dart';

/// Public settings for the family plan bought on the web with PayPal. They
/// ship to every browser, like a Firebase web config: never put the PayPal
/// secret here (it lives in Secret Manager, see docs/web-onboarding.md).
class PaypalWebConfig {
  const PaypalWebConfig({
    required this.clientId,
    required this.planAnnual,
    required this.planMonthly,
    this.currency = 'USD',
    required this.annual,
    required this.monthly,
    this.trialDays = 0,
  });

  /// Sandbox client id for dev, live for prod.
  final String clientId;
  final String planAnnual;
  final String planMonthly;

  /// What the page shows. Keep equal to the PayPal plans and store prices.
  final String currency;
  final double annual;
  final double monthly;
  final int trialDays;

  String planId(WebPlan plan) => plan == WebPlan.annual ? planAnnual : planMonthly;

  /// Settings still left as `REPLACE_ME`.
  List<String> get missing => [
    if (isPlaceholder(clientId)) 'clientId',
    if (isPlaceholder(planAnnual)) 'planAnnual',
    if (isPlaceholder(planMonthly)) 'planMonthly',
  ];

  bool get ready => missing.isEmpty;

  /// Whole-percent saving of the yearly plan over twelve monthly payments
  /// (0 when under 5 %).
  int get annualSaving {
    if (monthly <= 0 || annual <= 0) return 0;
    final p = (100 * (1 - annual / (monthly * 12))).floor();
    return p >= 5 ? p : 0;
  }
}

enum WebPlan { annual, monthly }

bool isPlaceholder(String v) => v.trim().isEmpty || v.startsWith('REPLACE_ME');

const _dev = PaypalWebConfig(
  clientId: 'REPLACE_ME_SANDBOX_CLIENT_ID',
  planAnnual: 'REPLACE_ME',
  planMonthly: 'REPLACE_ME',
  annual: 29.99,
  monthly: 3.99,
  trialDays: 7,
);

const _prod = PaypalWebConfig(
  clientId: 'REPLACE_ME_LIVE_CLIENT_ID',
  planAnnual: 'REPLACE_ME',
  planMonthly: 'REPLACE_ME',
  annual: 29.99,
  monthly: 3.99,
  trialDays: 7,
);

PaypalWebConfig get paypalWebConfig => F.isDev ? _dev : _prod;

/// What `verifyPaypalSubscription` answered.
class PaypalVerification {
  const PaypalVerification({required this.active, this.trial = false, this.linkedToAnotherAccount = false});

  factory PaypalVerification.fromJson(Map<String, dynamic> json) => PaypalVerification(
    active: json['active'] == true,
    trial: json['trial'] == true,
    linkedToAnotherAccount: json['linkedToAnotherAccount'] == true,
  );

  final bool active;
  final bool trial;

  /// The subscription already gives Premium to a different account.
  final bool linkedToAnotherAccount;
}

/// The subscription was started for another account (PayPal's custom id is
/// a different uid).
class PaypalOtherAccountException implements Exception {
  const PaypalOtherAccountException();
}

/// Asks the backend to check a subscription with PayPal.
abstract interface class PaypalVerifier {
  Future<PaypalVerification> verify(String subscriptionId);
}
