import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../l10n/l10n.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../providers/profiles_providers.dart';
import 'profile_avatar.dart';

/// The active reader's picture in the Explore app bar; opens "Who's
/// reading?".
class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeProfileProvider);
    return IconButton(
      tooltip: context.l10n.profileSwitchTooltip(profileName(context, active)),
      icon: ProfileAvatar(avatar: active.avatar, radius: 14),
      onPressed: () => showProfileSwitcher(context),
    );
  }
}

enum _SheetAction { manage, report, premium }

/// Shows "Who's reading?"; managing readers and Premium open after the sheet
/// closes, behind the parental gate.
Future<void> showProfileSwitcher(BuildContext context) async {
  final action = await showModalBottomSheet<_SheetAction>(
    context: context,
    showDragHandle: true,
    builder: (_) => const ProfileSwitcherSheet(),
  );
  if (!context.mounted) return;
  switch (action) {
    case _SheetAction.manage:
      if (await showParentalGate(context) && context.mounted) {
        await context.push(Routes.profiles);
      }
    case _SheetAction.report:
      if (await showParentalGate(context) && context.mounted) {
        await context.push(Routes.familyReport);
      }
    case _SheetAction.premium:
      await openPremium(context);
    case null:
      break;
  }
}

/// Switching readers is open to everyone (kids pick themselves); changing
/// the list asks a grown-up.
class ProfileSwitcherSheet extends ConsumerWidget {
  const ProfileSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(profilesProvider);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.profileWhoIsReading, style: Theme.of(context).textTheme.titleLarge),
          ),
          for (final p in state.profiles)
            ListTile(
              leading: ProfileAvatar(avatar: p.avatar),
              title: Text(profileName(context, p)),
              trailing: p.id == state.activeId
                  ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                  : null,
              selected: p.id == state.activeId,
              onTap: () async {
                await ref.read(profilesProvider.notifier).switchTo(p.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.manage_accounts_outlined),
            title: Text(l10n.profileManage),
            subtitle: Text(l10n.profileManageHint),
            onTap: () => Navigator.of(context).pop(_SheetAction.manage),
          ),
          ListTile(
            leading: const Icon(Icons.insights_outlined),
            title: Text(l10n.reportTitle),
            subtitle: Text(l10n.reportHint),
            onTap: () => Navigator.of(context).pop(_SheetAction.report),
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium),
            title: Text(l10n.premiumTitle),
            subtitle: Text(
              ref.watch(isPremiumProvider) ? l10n.premiumOnShort : l10n.premiumTileUpsell,
            ),
            onTap: () => Navigator.of(context).pop(_SheetAction.premium),
          ),
        ],
      ),
    );
  }
}
