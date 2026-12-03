import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../providers/auth_providers.dart';

class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(currentUserProvider) != null;
    return IconButton(
      tooltip: context.l10n.accountTooltip,
      icon: Icon(signedIn ? Icons.account_circle : Icons.account_circle_outlined),
      onPressed: () =>
          context.push(signedIn ? Routes.account : Routes.login),
    );
  }
}
