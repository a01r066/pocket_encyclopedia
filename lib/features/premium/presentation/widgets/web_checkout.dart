import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../flavors.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/web_checkout.dart';
import '../providers/premium_providers.dart';
import 'paypal_buttons.dart';

enum _Stage { choose, checking, done }

/// The family plan on the web reader, paid with PayPal: choose a plan,
/// confirm you're the paying adult, sign in, pay. The backend checks the
/// subscription with PayPal and writes `entitlements/{uid}`, so Premium
/// reaches every device signed in to the account. Shown only in the web
/// build; the mobile apps never link here (store payment rules).
class WebCheckout extends ConsumerStatefulWidget {
  const WebCheckout({super.key, this.retryDelays = const [Duration(milliseconds: 2500), Duration(seconds: 5), Duration(milliseconds: 7500)]});

  /// Pauses between checks while PayPal activates a new subscription.
  final List<Duration> retryDelays;

  @override
  ConsumerState<WebCheckout> createState() => _WebCheckoutState();
}

class _WebCheckoutState extends ConsumerState<WebCheckout> {
  WebPlan _plan = WebPlan.annual;
  bool _adult = false;
  _Stage _stage = _Stage.choose;
  String? Function(AppLocalizations)? _error;
  bool _trial = false;

  Future<void> _confirm(String subscriptionId) async {
    setState(() {
      _stage = _Stage.checking;
      _error = null;
    });
    final verifier = ref.read(paypalVerifierProvider);
    for (var attempt = 0; attempt <= widget.retryDelays.length; attempt++) {
      try {
        final result = await verifier.verify(subscriptionId);
        if (!mounted) return;
        if (result.linkedToAnotherAccount) return _fail((l) => l.webPayErrOtherAccount);
        if (result.active) {
          setState(() {
            _stage = _Stage.done;
            _trial = result.trial;
          });
          return;
        }
      } on PaypalOtherAccountException {
        return _fail((l) => l.webPayErrOtherAccount);
      } catch (_) {
        // PayPal may still be activating it; try again below.
      }
      if (attempt < widget.retryDelays.length) await Future<void>.delayed(widget.retryDelays[attempt]);
      if (!mounted) return;
    }
    // The webhook and the daily sync still turn Premium on.
    _fail((l) => l.webPayErrVerify);
  }

  void _fail(String? Function(AppLocalizations) message) {
    if (!mounted) return;
    setState(() {
      _stage = _Stage.choose;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(paypalWebConfigProvider);
    final user = ref.watch(currentUserProvider);
    final lang = Localizations.localeOf(context).languageCode;
    String money(double v) => NumberFormat.simpleCurrency(locale: lang, name: config.currency).format(v);

    if (_stage == _Stage.done) {
      return Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 40),
              const SizedBox(height: 8),
              Text(l10n.webPayDoneTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l10n.webPayDoneBody(user?.email ?? '')),
              if (_trial && config.trialDays > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.webPayDoneTrial(config.trialDays)),
              ],
              const SizedBox(height: 8),
              Text(l10n.webPayManage, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      );
    }

    if (!config.ready) {
      return Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.webPayNotReady),
              if (F.isDev) ...[
                const SizedBox(height: 6),
                Text(l10n.webPayNotReadyDev(config.missing.join(', ')), style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      );
    }

    final saving = config.annualSaving;
    final checking = _stage == _Stage.checking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.webPayIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        RadioGroup<WebPlan>(
          groupValue: _plan,
          onChanged: (p) => checking || p == null ? null : setState(() => _plan = p),
          child: Column(
            children: [
              _WebPlanCard(
                plan: WebPlan.annual,
                selected: _plan == WebPlan.annual,
                title: l10n.webPayAnnual,
                price: config.trialDays > 0
                    ? l10n.webPayTrialThen(config.trialDays, money(config.annual))
                    : l10n.webPayPerYear(money(config.annual)),
                badges: [
                  if (saving > 0) l10n.webPaySave(saving),
                  if (config.trialDays > 0) l10n.webPayTrialBadge(config.trialDays),
                ],
                onTap: checking ? null : () => setState(() => _plan = WebPlan.annual),
              ),
              _WebPlanCard(
                plan: WebPlan.monthly,
                selected: _plan == WebPlan.monthly,
                title: l10n.webPayMonthly,
                price: l10n.webPayPerMonth(money(config.monthly)),
                badges: const [],
                onTap: checking ? null : () => setState(() => _plan = WebPlan.monthly),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _adult,
          onChanged: checking ? null : (v) => setState(() => _adult = v ?? false),
          title: Text(l10n.webPayAdult),
        ),
        const SizedBox(height: 8),
        if (user == null) ...[
          Text(l10n.webPaySignInBody),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: _adult ? () => context.push(Routes.login) : null,
            child: Text(l10n.webPaySignIn),
          ),
        ] else ...[
          Text(l10n.webPaySignedInAs(user.email ?? ''), style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(l10n.webPayBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          if (checking)
            Row(
              children: [
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.webPayChecking)),
              ],
            )
          else if (_adult)
            PaypalButtons(
              key: ValueKey(_plan),
              clientId: config.clientId,
              planId: config.planId(_plan),
              customId: user.uid,
              currency: config.currency,
              languageCode: lang,
              onApproved: (id) => unawaited(_confirm(id)),
              onError: () => _fail((l) => l.webPayErrPayment),
            ),
        ],
        if (_error?.call(l10n) case final message?) ...[
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 12),
        Text(l10n.webPayRenew, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _WebPlanCard extends StatelessWidget {
  const _WebPlanCard({
    required this.plan,
    required this.selected,
    required this.title,
    required this.price,
    required this.badges,
    required this.onTap,
  });

  final WebPlan plan;
  final bool selected;
  final String title;
  final String price;
  final List<String> badges;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
          child: Row(
            children: [
              Radio<WebPlan>(value: plan),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        for (final b in badges)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(b, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(price, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
