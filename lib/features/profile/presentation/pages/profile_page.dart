import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../../profiles/presentation/widgets/profile_avatar.dart';
import '../../../profiles/presentation/widgets/profile_switcher.dart';
import '../../domain/profile_sections.dart';

final _appVersionProvider = FutureProvider.autoDispose<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.buildNumber.isEmpty ? info.version : '${info.version} (${info.buildNumber})';
});

/// Profile tab: the family account, readers, Premium, settings and the
/// editorial and legal pages. Grown-up items sit behind the parental gate.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final version = ref.watch(_appVersionProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.x4),
        children: [
          PageBody(
            maxWidth: Layout.formColumn,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _AccountCard(),
                const SizedBox(height: Space.lg),
                const _ReaderCard(),
                _Group(
                  title: l10n.profileFamilyGroup,
                  children: [
                    const _PremiumTile(),
                    ListTile(
                      leading: const Icon(Icons.insights_outlined),
                      title: Text(l10n.reportTitle),
                      subtitle: Text(l10n.profileReportSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        if (await showParentalGate(context) && context.mounted) {
                          await context.push(Routes.familyReport);
                        }
                      },
                    ),
                  ],
                ),
                _Group(
                  title: l10n.settingsTitle,
                  children: [
                    for (final s in SettingsSection.visible)
                      ListTile(
                        leading: Icon(s.icon),
                        title: Text(s.title(l10n)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(Routes.settingsPage(s.wire)),
                      ),
                  ],
                ),
                _Group(
                  title: l10n.profileAboutGroup,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(l10n.aboutTitle),
                      subtitle: Text(l10n.profileAboutSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.about),
                    ),
                    for (final p in LegalPage.values)
                      ListTile(
                        leading: Icon(p.icon),
                        title: Text(p.title(l10n)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(Routes.legal(p.wire)),
                      ),
                  ],
                ),
                if (version != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xxl),
                    child: Text(
                      l10n.profileVersion(version),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: Space.xs, bottom: Space.sm),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const Divider(indent: 56),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Signed-in parent account, or why to create one.
class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final palette = context.palette;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: user == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.profileSignedOutTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: Space.xs),
                  Text(
                    l10n.profileSignedOutBody,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: Space.lg),
                  FilledButton(
                    onPressed: () => context.push(Routes.login),
                    child: Text(l10n.signIn),
                  ),
                ],
              )
            : Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: palette.brandContainer,
                    foregroundColor: palette.onBrandContainer,
                    child: Text(
                      (user.email ?? '?').characters.first.toUpperCase(),
                      style: theme.textTheme.titleLarge?.copyWith(color: palette.onBrandContainer),
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.profileFamilyAccount, style: theme.textTheme.labelMedium),
                        Text(
                          user.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(Routes.account),
                    child: Text(l10n.profileManageAccount),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Who is reading now; tap to switch.
class _ReaderCard extends ConsumerWidget {
  const _ReaderCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final active = ref.watch(activeProfileProvider);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
        leading: ProfileAvatar(avatar: active.avatar, radius: 20),
        title: Text(l10n.profileReadingNow(profileName(context, active))),
        subtitle: Text(l10n.profileSwitchReader),
        trailing: const Icon(Icons.swap_horiz),
        onTap: () => showProfileSwitcher(context),
      ),
    );
  }
}

class _PremiumTile extends ConsumerWidget {
  const _PremiumTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final premium = ref.watch(isPremiumProvider);
    return ListTile(
      leading: Icon(Icons.workspace_premium_outlined, color: context.palette.brandInk),
      title: Text(l10n.premiumTitle),
      subtitle: Text(premium
          ? l10n.profilePremiumOn
          : kIsWeb
          ? l10n.profilePremiumWeb
          : l10n.profilePremiumOff),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openPremium(context),
    );
  }
}
