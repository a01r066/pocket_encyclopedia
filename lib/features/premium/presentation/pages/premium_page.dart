import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_links.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/premium_models.dart';
import '../providers/premium_providers.dart';
import '../widgets/premium_entry.dart';
import '../widgets/web_checkout.dart';

/// The paywall, and the subscription's status once it's on. Reached only
/// through [openPremium], which shows the parental gate first.
class PremiumPage extends ConsumerStatefulWidget {
  const PremiumPage({super.key, this.reason = PremiumReason.general, this.webCheckout});

  final PremiumReason reason;

  /// Overrides the platform check (tests).
  final bool? webCheckout;

  @override
  ConsumerState<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends ConsumerState<PremiumPage> {
  String? _selected;

  /// On the web there is no store: the family plan is paid with PayPal.
  bool get webCheckout => widget.webCheckout ?? kIsWeb;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entitlement = ref.watch(currentEntitlementProvider);
    final busy = ref.watch(premiumProvider.select((s) => s.busy));

    ref.listen(premiumProvider.select((s) => s.notice), (_, notice) {
      if (notice == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_noticeText(l10n, notice))));
      ref.read(premiumProvider.notifier).clearNotice();
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Icon(Icons.workspace_premium, size: 56, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            _headline(l10n),
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.premiumSubtitle,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _Benefit(
            icon: Icons.family_restroom,
            title: l10n.premiumBenefitProfiles,
            body: l10n.premiumBenefitProfilesBody,
          ),
          _Benefit(
            icon: Icons.download_for_offline_outlined,
            title: l10n.premiumBenefitOffline,
            body: l10n.premiumBenefitOfflineBody,
          ),
          _Benefit(
            icon: Icons.volunteer_activism_outlined,
            title: l10n.premiumBenefitSupport,
            body: l10n.premiumBenefitSupportBody,
          ),
          const SizedBox(height: 16),
          if (entitlement.active)
            _StatusCard(entitlement: entitlement)
          else if (webCheckout)
            const WebCheckout()
          else
            _plans(context, busy),
          const SizedBox(height: 8),
          _Links(busy: busy, showRestore: !entitlement.active && !webCheckout),
        ],
      ),
    );
  }

  String _headline(AppLocalizations l10n) => switch (widget.reason) {
        PremiumReason.profiles => l10n.premiumReasonProfiles,
        PremiumReason.fieldGuides => l10n.premiumReasonGuides,
        PremiumReason.paths => l10n.premiumReasonPaths,
        PremiumReason.general => l10n.premiumHeadline,
      };

  Widget _plans(BuildContext context, bool busy) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final offers = ref.watch(planOffersProvider);
    return offers.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => _StoreUnavailable(onRetry: () => ref.invalidate(planOffersProvider)),
      data: (list) {
        if (list.isEmpty) {
          return _StoreUnavailable(onRetry: () => ref.invalidate(planOffersProvider));
        }
        final selected = list.firstWhere(
          (o) => o.productId == _selected,
          orElse: () => list.first,
        );
        final monthly =
            list.where((o) => o.period == PlanPeriod.monthly).firstOrNull;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RadioGroup<String>(
              groupValue: selected.productId,
              onChanged: (id) => busy ? null : setState(() => _selected = id),
              child: Column(
                children: [
                  for (final offer in list)
                    _PlanCard(
                      offer: offer,
                      selected: offer.productId == selected.productId,
                      savingPercent: _saving(offer, monthly),
                      onTap: busy
                          ? null
                          : () => setState(() => _selected = offer.productId),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: busy
                  ? null
                  : () => ref.read(premiumProvider.notifier).buy(selected),
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(selected.trialDays == null
                      ? l10n.premiumSubscribe
                      : l10n.premiumStartTrial(selected.trialDays!)),
            ),
            const SizedBox(height: 10),
            Text(
              _terms(l10n, selected),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  /// Whole-percent saving of the annual plan over twelve monthly payments.
  static int? _saving(PlanOffer offer, PlanOffer? monthly) {
    if (offer.period != PlanPeriod.annual || monthly == null) return null;
    if (monthly.currencyCode != offer.currencyCode || monthly.rawPrice <= 0) return null;
    final percent = (100 * (1 - offer.rawPrice / (monthly.rawPrice * 12))).floor();
    return percent >= 5 ? percent : null;
  }

  static String _terms(AppLocalizations l10n, PlanOffer offer) {
    final period = offer.period == PlanPeriod.annual
        ? l10n.premiumPerYear(offer.price)
        : l10n.premiumPerMonth(offer.price);
    final days = offer.trialDays;
    final first = days == null ? period : l10n.premiumTrialThen(days, period);
    return '$first. ${l10n.premiumAutoRenewTerms}';
  }

  static String _noticeText(AppLocalizations l10n, PremiumNotice n) => switch (n) {
        PremiumNotice.purchased => l10n.premiumNoticePurchased,
        PremiumNotice.restored => l10n.premiumNoticeRestored,
        PremiumNotice.nothingToRestore => l10n.premiumNoticeNothingToRestore,
        PremiumNotice.pending => l10n.premiumNoticePending,
        PremiumNotice.failed => l10n.premiumNoticeFailed,
        PremiumNotice.checkFailed => l10n.premiumNoticeCheckFailed,
      };
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(icon, color: theme.colorScheme.onSecondaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.offer,
    required this.selected,
    required this.onTap,
    this.savingPercent,
  });

  final PlanOffer offer;
  final bool selected;
  final int? savingPercent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final annual = offer.period == PlanPeriod.annual;
    final perMonth = annual ? _perMonth(context, offer) : null;
    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
          child: Row(
            children: [
              Radio<String>(value: offer.productId),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          annual ? l10n.premiumPlanFamilyAnnual : l10n.premiumPlanMonthly,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (savingPercent case final p?)
                          _Chip(text: l10n.premiumSave(p)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (offer.trialDays case final d?) l10n.premiumTrialDays(d),
                        ?perMonth,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(offer.price, style: theme.textTheme.titleMedium),
                  Text(
                    annual ? l10n.premiumYear : l10n.premiumMonth,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _perMonth(BuildContext context, PlanOffer offer) {
    if (offer.rawPrice <= 0) return null;
    try {
      final format = NumberFormat.simpleCurrency(
        locale: Localizations.localeOf(context).toString(),
        name: offer.currencyCode,
      );
      return context.l10n.premiumPerMonth(format.format(offer.rawPrice / 12));
    } catch (_) {
      return null;
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onPrimary),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.entitlement});

  final Entitlement entitlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ends = entitlement.expiresAt;
    final when = ends == null
        ? null
        : DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(ends.toLocal());
    final lines = [
      entitlement.productId == PremiumProducts.monthly
          ? l10n.premiumPlanMonthly
          : l10n.premiumPlanFamilyAnnual,
      if (entitlement.trial) l10n.premiumOnTrial,
      if (entitlement.familyShared) l10n.premiumFamilyShared,
      if (entitlement.boughtOnWeb) l10n.premiumOnAccount,
      if (when != null)
        entitlement.willRenew ? l10n.premiumRenewsOn(when) : l10n.premiumEndsOn(when),
    ];
    return Card.filled(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: theme.colorScheme.onPrimaryContainer),
                const SizedBox(width: 8),
                Text(
                  l10n.premiumOn,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final line in lines)
              Text(line, style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
            const SizedBox(height: 12),
            // Web sign-ups are managed where they were bought. Store rules:
            // no link or mention of outside payment from inside the app.
            if (entitlement.boughtOnWeb)
              Text(
                l10n.premiumManagedElsewhere,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
              )
            else
              OutlinedButton.icon(
                onPressed: () => AppLinks.open(AppLinks.manageSubscriptions),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(l10n.premiumManage),
              ),
          ],
        ),
      ),
    );
  }
}

class _StoreUnavailable extends StatelessWidget {
  const _StoreUnavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(l10n.premiumStoreUnavailable, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

class _Links extends ConsumerWidget {
  const _Links({required this.busy, required this.showRestore});

  final bool busy;
  final bool showRestore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final terms = AppLinks.termsOfUse;
    const privacy = AppLinks.privacyPolicy;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        if (showRestore)
          TextButton(
            onPressed: busy ? null : () => ref.read(premiumProvider.notifier).restore(),
            child: Text(l10n.premiumRestore),
          ),
        if (terms.isNotEmpty)
          TextButton(
            onPressed: () => AppLinks.open(terms),
            child: Text(l10n.premiumTerms),
          ),
        if (privacy.isNotEmpty)
          TextButton(
            onPressed: () => AppLinks.open(privacy),
            child: Text(l10n.premiumPrivacy),
          ),
      ],
    );
  }
}
