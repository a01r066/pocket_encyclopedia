import 'package:material_ui/material_ui.dart';

/// Stand-in outside the web build. Tests tap it to simulate an approval.
class PaypalButtons extends StatelessWidget {
  const PaypalButtons({
    super.key,
    required this.clientId,
    required this.planId,
    required this.customId,
    required this.currency,
    required this.languageCode,
    required this.onApproved,
    required this.onError,
  });

  final String clientId;
  final String planId;

  /// The account's uid, stored by PayPal so the backend can check who the
  /// subscription belongs to.
  final String customId;
  final String currency;
  final String languageCode;
  final ValueChanged<String> onApproved;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: const Key('paypal-buttons'),
    onPressed: () => onApproved('I-TESTSUBSCRIPTION'),
    child: const Text('PayPal'),
  );
}
