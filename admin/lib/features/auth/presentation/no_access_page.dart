import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';

/// Signed in, but the account has no staff role yet.
class NoAccessPage extends ConsumerStatefulWidget {
  const NoAccessPage({super.key});

  @override
  ConsumerState<NoAccessPage> createState() => _NoAccessPageState();
}

class _NoAccessPageState extends ConsumerState<NoAccessPage> {
  bool _checking = false;

  Future<void> _checkAgain() async {
    setState(() => _checking = true);
    try {
      // Fetches a fresh ID token with the latest custom claims.
      await ref.read(firebaseAuthProvider).currentUser?.getIdToken(true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final staff = ref.watch(staffProvider).value;
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.lock_outline, size: 48, color: theme.colorScheme.primary),
                  const SizedBox(height: 12),
                  Text('No staff access yet', textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 12),
                  Text(
                    'You\'re signed in as ${staff?.email ?? 'an account'} but it isn\'t an editor or admin. '
                    'Ask an admin to give you a role on the Users page, then press Check again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (staff != null)
                    SelectableText('User id: ${staff.uid}',
                        textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _checking ? null : _checkAgain,
                    child: Text(_checking ? 'Checking…' : 'Check again'),
                  ),
                  if (staff != null)
                    TextButton(
                      onPressed: () => Clipboard.setData(ClipboardData(text: staff.email ?? staff.uid)),
                      child: const Text('Copy my email'),
                    ),
                  TextButton(
                    onPressed: () => ref.read(firebaseAuthProvider).signOut(),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
