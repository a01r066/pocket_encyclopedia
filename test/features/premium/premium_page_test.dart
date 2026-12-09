import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/features/premium/domain/premium_models.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/pages/premium_page.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/widgets/premium_entry.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

void main() {
  late ScriptedBilling billing;
  late ScriptedRemote remote;

  setUp(() {
    billing = ScriptedBilling();
    remote = ScriptedRemote();
    PremiumNotifier.restoreSettle = Duration.zero;
  });

  Future<void> show(WidgetTester tester,
      {PremiumReason reason = PremiumReason.general, Entitlement? account}) async {
    final prefs = await testPrefs();
    tester.view.physicalSize = const Size(1170, 6000); // tall: the whole page at once
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(
      PremiumPage(reason: reason),
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        ...premiumOverrides(billing: billing, remote: remote),
        if (account != null)
          accountEntitlementProvider.overrideWith((ref) => Stream.value(account)),
      ],
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows both plans with the trial, saving and per-month price', (tester) async {
    await show(tester, reason: PremiumReason.fieldGuides);
    expect(find.text('Download every field guide with Premium'), findsOneWidget);
    expect(find.text('Family, yearly'), findsOneWidget);
    expect(find.text('Family, monthly'), findsOneWidget);
    expect(find.text('Save 37%'), findsOneWidget);
    expect(find.text(r'7 days free · $2.50/month'), findsOneWidget);
    expect(find.text('Start 7-day free trial'), findsOneWidget);
    expect(find.textContaining(r'7 days free, then $29.99/year.'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
  });

  testWidgets('picking monthly changes the button and terms; buying turns Premium on',
      (tester) async {
    await show(tester);
    await tester.tap(find.text('Family, monthly'));
    await tester.pump();
    expect(find.text('Subscribe'), findsOneWidget);
    expect(find.textContaining(r'$3.99/month.'), findsOneWidget);

    await tester.tap(find.text('Subscribe'));
    await tester.pump();
    expect(billing.bought, [PremiumProducts.monthly]);

    billing.controller.add(billing.purchase(PremiumProducts.monthly));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Premium!'), findsOneWidget);
    expect(find.text('Premium is on'), findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
    expect(find.text('Restore purchases'), findsNothing);
  });

  testWidgets('no plans from the store: explains and offers a retry', (tester) async {
    billing.offers = const [];
    await show(tester);
    expect(find.textContaining("store isn't available"), findsOneWidget);
    billing.offers = const [annualOffer];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Family, yearly'), findsOneWidget);
    expect(find.textContaining('Save'), findsNothing, reason: 'no monthly to compare with');
  });

  testWidgets('restore with nothing found says so', (tester) async {
    await show(tester);
    await tester.tap(find.text('Restore purchases'));
    await tester.pumpAndSettle();
    expect(find.text('No active subscription found for this store account.'), findsOneWidget);
  });

  testWidgets('Premium from the family web sign-up: no store link, no outside-payment link',
      (tester) async {
    await show(
      tester,
      account: Entitlement(
        active: true,
        productId: PremiumProducts.annual,
        expiresAt: DateTime.now().add(const Duration(days: 300)),
        willRenew: true,
        platform: 'paypal',
      ),
    );
    expect(find.text('Premium is on'), findsOneWidget);
    expect(find.text('Included with your family account'), findsOneWidget);
    expect(find.textContaining('managed where it was set up'), findsOneWidget);
    expect(find.text('Manage subscription'), findsNothing);
    expect(find.textContaining('PayPal'), findsNothing);
  });

  test('entitlement keeps where it was bought through JSON', () {
    final e = Entitlement.fromJson({'active': true, 'platform': 'paypal', 'expiresAt': 1});
    expect(e.boughtOnWeb, isTrue);
    expect(Entitlement.fromJson(e.toJson()), e);
    expect(Entitlement.fromJson({'active': true, 'platform': 'something'}).platform, isNull);
    expect(const Entitlement(active: true).toJson().containsKey('platform'), isFalse);
  });
}
