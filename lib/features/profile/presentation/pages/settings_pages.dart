import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/data/account_deletion.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/domain/entities/reading_level.dart';
import '../../../encyclopedia/presentation/providers/reading_providers.dart';
import '../../../encyclopedia/presentation/widgets/appearance_sheet.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../../profiles/presentation/widgets/profile_avatar.dart';
import '../../../progress/presentation/widgets/streak_widgets.dart';
import '../../../search/presentation/providers/search_providers.dart';
import '../../domain/profile_sections.dart';

/// `/settings`: the list of settings pages (also reachable from Profile).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: Space.lg),
        children: [
          PageBody(
            maxWidth: Layout.formColumn,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}

/// One settings page.
class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({super.key, required this.section});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget body = switch (section) {
      SettingsSection.language => const _LanguageSettings(),
      SettingsSection.appearance => const AppearanceControls(),
      SettingsSection.reading => const _ReadingSettings(),
      SettingsSection.notifications => const _NotificationSettings(),
      SettingsSection.privacy => const _PrivacySettings(),
    };
    return Scaffold(
      appBar: AppBar(title: Text(section.title(l10n))),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: Space.lg),
        children: [PageBody(maxWidth: Layout.formColumn, child: body)],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// Language ---------------------------------------------------------------------

class _LanguageSettings extends ConsumerWidget {
  const _LanguageSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chosen = ref.watch(appLanguageProvider);
    final notifier = ref.read(appLanguageProvider.notifier);
    // Native names, so anyone can find their language.
    final options = <(String?, String, String?)>[
      (null, l10n.languageDevice, l10n.languageDeviceHint),
      ('en', 'English', null),
      ('vi', 'Tiếng Việt', null),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hint(l10n.languageHint),
        Card(
          clipBehavior: Clip.antiAlias,
          child: RadioGroup<String?>(
            groupValue: chosen,
            onChanged: notifier.set,
            child: Column(
              children: [
                for (final (code, label, hint) in options)
                  RadioListTile<String?>(
                    value: code,
                    title: Text(label),
                    subtitle: hint == null ? null : Text(hint),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        _Hint(l10n.languageArticlesNote),
      ],
    );
  }
}

// Reading ------------------------------------------------------------------------

class _ReadingSettings extends ConsumerWidget {
  const _ReadingSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final level = ref.watch(readingLevelProvider);
    final reader = ref.watch(activeProfileProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hint(l10n.settingsReadingHint(profileName(context, reader))),
        Text(l10n.readingLevelLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: Space.sm),
        SegmentedButton<ReadingLevel>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ReadingLevel.junior, label: Text(l10n.readingLevelJunior)),
            ButtonSegment(value: ReadingLevel.standard, label: Text(l10n.readingLevelStandard)),
          ],
          selected: {level},
          onSelectionChanged: (s) => ref.read(readingLevelProvider.notifier).set(s.first),
        ),
        const SizedBox(height: Space.xl),
        const BilingualSwitch(),
      ],
    );
  }
}

// Notifications --------------------------------------------------------------------

class _NotificationSettings extends StatelessWidget {
  const _NotificationSettings();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Hint(context.l10n.settingsNotificationsHint),
      const ReminderControls(),
    ],
  );
}

// Privacy ----------------------------------------------------------------------------

class _PrivacySettings extends ConsumerWidget {
  const _PrivacySettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.privacyOnDeviceTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.xs),
        _Hint(l10n.privacyOnDeviceBody),
        Text(l10n.privacyAccountTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.xs),
        _Hint(l10n.privacyAccountBody),
        Text(l10n.privacyCountsTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.xs),
        _Hint(l10n.privacyCountsBody),
        Text(l10n.privacyNeverTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.xs),
        _Hint(l10n.privacyNeverBody),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(l10n.privacyClearSearches),
                onTap: () async {
                  await ref.read(recentSearchesProvider.notifier).clear();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.privacySearchesCleared)));
                  }
                },
              ),
              const Divider(indent: 56),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.legalPrivacy),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.legal(LegalPage.privacy.wire)),
              ),
              if (user != null) ...[
                const Divider(indent: 56),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                  title: Text(l10n.deleteAccountTitle, style: TextStyle(color: theme.colorScheme.error)),
                  subtitle: Text(l10n.deleteAccountSubtitle),
                  onTap: () => _deleteAccount(context, ref),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Grown-up check, a clear confirmation, then the server deletes the
  /// account and everything stored for it.
  static Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    if (!await showParentalGate(context) || !context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_forever_outlined),
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(accountDeleterProvider).deleteMyAccount();
      await ref.read(authNotifierProvider.notifier).logout();
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
      if (context.mounted) context.go(Routes.profile);
    } catch (e, st) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessageFor(mapToFailure(e, st), l10n))),
      );
    }
  }
}
