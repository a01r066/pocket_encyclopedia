import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pages the paywall must link to (App Store guideline 3.1.2, Google Play
/// subscriptions policy). Set the privacy policy with
/// `--dart-define=PRIVACY_URL=https://…` (see docs/premium-setup.md).
abstract final class AppLinks {
  static const privacyPolicy = String.fromEnvironment('PRIVACY_URL');

  /// Your own terms, or empty to use Apple's standard licence on iOS.
  static const _terms = String.fromEnvironment('TERMS_URL');

  static const _appleStandardEula =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';

  static String get termsOfUse => _terms.isNotEmpty
      ? _terms
      : defaultTargetPlatform == TargetPlatform.iOS
          ? _appleStandardEula
          : '';

  /// The store's own page for changing or cancelling a subscription.
  static String get manageSubscriptions =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'https://apps.apple.com/account/subscriptions'
          : 'https://play.google.com/store/account/subscriptions';

  /// Opens [url] in the browser or store app. Callers put this behind the
  /// parental gate.
  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || url.isEmpty) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
