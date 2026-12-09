import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell.dart';
import '../../../app/theme.dart';
import '../../../core/firebase/firebase_providers.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(FirebaseAuth auth) action) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action(ref.read(firebaseAuthProvider));
    } on FirebaseAuthException catch (e) {
      setState(() => _error = switch (e.code) {
            'invalid-credential' || 'wrong-password' || 'user-not-found' => 'Email or password is wrong.',
            'too-many-requests' => 'Too many attempts. Wait a minute and try again.',
            'popup-closed-by-user' || 'cancelled-popup-request' => null,
            'unauthorized-domain' => 'This web address isn\'t allowed to use Google sign-in yet. '
                'Add it in Firebase console → Authentication → Settings → Authorized domains.',
            _ => e.message ?? e.code,
          });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _signIn() => _run((auth) => auth.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      ));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset('assets/logo_mark.png', height: 72),
                      const SizedBox(height: 16),
                      Text('Pocket Encyclopedia',
                          textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text('Admin portal · sign in to continue',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(color: AdminColors.textMuted)),
                      const SizedBox(height: 16),
                      const Center(child: EnvPill()),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _signIn(),
                        decoration: const InputDecoration(labelText: 'Password'),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                      ],
                      if (_info != null) ...[
                        const SizedBox(height: 12),
                        Text(_info!),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _busy ? null : _signIn, child: const Text('Sign in')),
                      const SizedBox(height: 8),
                      const SizedBox(height: 4),
                      OutlinedButton(
                        onPressed: _busy ? null : () => _run((auth) => auth.signInWithPopup(GoogleAuthProvider())),
                        child: const Text('Sign in with Google'),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () {
                                final email = _email.text.trim();
                                if (email.isEmpty) {
                                  setState(() => _error = 'Enter your email first.');
                                  return;
                                }
                                _run((auth) async {
                                  await auth.sendPasswordResetEmail(email: email);
                                  if (mounted) setState(() => _info = 'If $email has an account, a reset link is on its way.');
                                });
                              },
                        child: const Text('Forgot password?'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
