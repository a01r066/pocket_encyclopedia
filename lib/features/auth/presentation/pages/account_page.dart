import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../providers/auth_providers.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final submitting =
        ref.watch(authNotifierProvider.select((s) => s.isSubmitting));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 36,
            child: Icon(Icons.person, size: 36, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 16),
          if (user?.email case final email?)
            Text(
              l10n.accountSignedInAs(email),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 32),
          FilledButton.tonalIcon(
            onPressed: submitting
                ? null
                : () async {
                    await ref.read(authNotifierProvider.notifier).logout();
                    if (context.mounted) context.go(Routes.explore);
                  },
            icon: const Icon(Icons.logout),
            label: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }
}
