import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../l10n/l10n.dart';
import '../providers/auth_providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.from});

  /// Where to go after sign-in. When null the page pops itself, returning
  /// the reader to whatever they were looking at.
  final String? from;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(authNotifierProvider.notifier);
    final ok = _creating
        ? await notifier.signUp(_email.text, _password.text)
        : await notifier.signIn(_email.text, _password.text);
    // With `from`, the router redirect takes over; otherwise go back.
    if (ok && mounted && widget.from == null && context.canPop()) {
      context.pop();
    }
  }

  Future<void> _resetPassword() async {
    final l10n = context.l10n;
    if (!_emailPattern.hasMatch(_email.text.trim())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.emailInvalid)));
      return;
    }
    final ok = await ref
        .read(authNotifierProvider.notifier)
        .sendPasswordReset(_email.text);
    if (ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.resetEmailSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppLogo(height: 72, semanticLabel: l10n.appTitle),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _creating ? l10n.loginCreateTitle : l10n.loginTitle,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.loginSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(labelText: l10n.emailLabel),
                        validator: (v) => _emailPattern.hasMatch((v ?? '').trim())
                            ? null
                            : l10n.emailInvalid,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: [
                          _creating
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        onFieldSubmitted: (_) => _submit(),
                        decoration:
                            InputDecoration(labelText: l10n.passwordLabel),
                        validator: (v) => (v ?? '').length >= 8
                            ? null
                            : l10n.passwordTooShort,
                      ),
                      if (state.failure case final failure?) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            failure.displayMessage(l10n),
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: state.isSubmitting ? null : _submit,
                        child: state.isSubmitting
                            ? const SizedBox.square(
                                dimension: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_creating
                                ? l10n.signUpSubmit
                                : l10n.loginSubmit),
                      ),
                      if (!_creating)
                        TextButton(
                          onPressed: state.isSubmitting ? null : _resetPassword,
                          child: Text(l10n.forgotPassword),
                        ),
                      TextButton(
                        onPressed: () {
                          ref.read(authNotifierProvider.notifier).clearFailure();
                          setState(() => _creating = !_creating);
                        },
                        child: Text(_creating
                            ? l10n.loginSwitchToSignIn
                            : l10n.loginSwitchToSignUp),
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
