import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/premium/domain/web_checkout.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/pages/premium_page.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/widgets/web_checkout.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

const _ready = PaypalWebConfig(
  clientId: 'sandbox-client',
  planAnnual: 'P-ANNUAL',
  planMonthly: 'P-MONTHLY',
  annual: 29.99,
  monthly: 3.99,
  trialDays: 7,
);

class _Verifier implements PaypalVerifier {
  _Verifier(this.answers);
  final List<Object> answers;
  final calls = <String>[];

  @override
  Future<PaypalVerification> verify(String subscriptionId) async {
    calls.add(subscriptionId);
    final next = answers.length > 1 ? answers.removeAt(0) : answers.first;
    if (next is Exception) throw next;
    return next as PaypalVerification;
  }
}

void main() {
  group('settings', () {
    test('placeholders block payments and are listed', () {
      const c = PaypalWebConfig(clientId: 'REPLACE_ME_X', planAnnual: 'P-1', planMonthly: '', annual: 30, monthly: 4);
      expect(c.ready, isFalse);
      expect(c.missing, ['clientId', 'planMonthly']);
      expect(_ready.ready, isTrue);
      expect(_ready.planId(WebPlan.monthly), 'P-MONTHLY');
    });

    test('the yearly saving is shown from 5 %', () {
      expect(_ready.annualSaving, 37);
      expect(const PaypalWebConfig(clientId: 'a', planAnnual: 'b', planMonthly: 'c', annual: 46, monthly: 4).annualSaving, 0);
      expect(const PaypalWebConfig(clientId: 'a', planAnnual: 'b', planMonthly: 'c', annual: 30, monthly: 0).annualSaving, 0);
    });

    test('a verification reads the callable result', () {
      final v = PaypalVerification.fromJson({'active': true, 'trial': true, 'status': 'ACTIVE'});
      expect(v.active && v.trial && !v.linkedToAnotherAccount, isTrue);
    });
  });

  group('web checkout', () {
    Future<void> show(WidgetTester tester,
        {PaypalWebConfig config = _ready, AppUser? user, required PaypalVerifier verifier}) async {
      final prefs = await testPrefs();
      tester.view.physicalSize = const Size(1170, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        const PremiumPage(webCheckout: true),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
          paypalWebConfigProvider.overrideWithValue(config),
          paypalVerifierProvider.overrideWithValue(verifier),
          currentUserProvider.overrideWithValue(user),
        ],
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('shows PayPal plans instead of the store, with no restore button', (tester) async {
      await show(tester, verifier: _Verifier([const PaypalVerification(active: true)]));
      expect(find.text('Family, yearly'), findsOneWidget);
      expect(find.text(r'7 days free, then $29.99/year'), findsOneWidget);
      expect(find.text('Save 37%'), findsOneWidget);
      expect(find.text(r'$3.99/month'), findsOneWidget);
      expect(find.text('Restore purchases'), findsNothing);
      expect(find.byType(WebCheckout), findsOneWidget);
    });

    testWidgets('a guest confirms they are the paying adult, then signs in', (tester) async {
      await show(tester, verifier: _Verifier([const PaypalVerification(active: true)]));
      final signIn = find.widgetWithText(FilledButton, 'Sign in or create account');
      expect(tester.widget<FilledButton>(signIn).onPressed, isNull);
      await tester.tap(find.textContaining('parent or guardian, 18 or older'));
      await tester.pump();
      expect(tester.widget<FilledButton>(signIn).onPressed, isNotNull);
      expect(find.byKey(const Key('paypal-buttons')), findsNothing);
    });

    testWidgets('paying confirms with the backend, retrying while PayPal activates it', (tester) async {
      final verifier = _Verifier([
        const PaypalVerification(active: false),
        const PaypalVerification(active: true, trial: true),
      ]);
      await show(tester, user: const AppUser(uid: 'u1', email: 'mum@example.com'), verifier: verifier);
      expect(find.text('Signed in as mum@example.com'), findsOneWidget);
      expect(find.byKey(const Key('paypal-buttons')), findsNothing);
      await tester.tap(find.textContaining('parent or guardian, 18 or older'));
      await tester.pump();
      await tester.tap(find.text('Family, monthly'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('paypal-buttons')));
      await tester.pump();
      expect(find.text('Confirming with PayPal…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(verifier.calls, ['I-TESTSUBSCRIPTION', 'I-TESTSUBSCRIPTION']);
      expect(find.text('Premium is on!'), findsOneWidget);
      expect(find.textContaining('sign in with mum@example.com'), findsOneWidget);
      expect(find.textContaining('free trial ends in 7 days'), findsOneWidget);
    });

    testWidgets('a subscription for another account is refused', (tester) async {
      await show(tester,
          user: const AppUser(uid: 'u1', email: 'mum@example.com'),
          verifier: _Verifier([const PaypalOtherAccountException()]));
      await tester.tap(find.textContaining('parent or guardian, 18 or older'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('paypal-buttons')));
      await tester.pumpAndSettle();
      expect(find.text('That subscription belongs to another account.'), findsOneWidget);
      expect(find.byKey(const Key('paypal-buttons')), findsOneWidget);
    });

    testWidgets('without PayPal settings the page says payments are not set up', (tester) async {
      await show(tester,
          config: const PaypalWebConfig(clientId: 'REPLACE_ME', planAnnual: 'REPLACE_ME', planMonthly: 'REPLACE_ME', annual: 1, monthly: 1),
          verifier: _Verifier([const PaypalVerification(active: true)]));
      expect(find.text('Payments are not set up on this site yet.'), findsOneWidget);
      expect(find.textContaining('Missing PayPal settings: clientId, planAnnual, planMonthly'), findsOneWidget);
    });
  });
}
