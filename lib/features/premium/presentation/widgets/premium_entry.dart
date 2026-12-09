import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../l10n/l10n.dart';

/// Why the paywall opened; shown as its first line.
enum PremiumReason {
  general('general'),
  profiles('profiles'),
  fieldGuides('guides'),
  paths('paths');

  const PremiumReason(this.wire);
  final String wire;

  static PremiumReason fromWire(String? v) =>
      values.firstWhere((r) => r.wire == v, orElse: () => general);
}

/// Opens Premium behind the parental gate ([gated]: already passed on this
/// screen). Returns once the page closes.
Future<void> openPremium(
  BuildContext context, {
  PremiumReason reason = PremiumReason.general,
  bool gated = false,
}) async {
  if (!gated && !await showParentalGate(context)) return;
  if (!context.mounted) return;
  await context.push(Routes.premiumFor(reason.wire));
}

/// Small "Premium" label for locked items.
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: 14, color: scheme.onTertiaryContainer),
            const SizedBox(width: 3),
            Text(
              context.l10n.premiumBadge,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: scheme.onTertiaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}
