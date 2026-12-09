import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Asks a grown-up to solve a sum before purchases, subscription management,
/// profile changes and links out of the app (App Store Kids category and
/// Google Play Families rules). Returns true when it was solved.
///
/// A two-digit × one-digit multiplication is easy for adults and hard for
/// the youngest readers; it changes after every wrong answer.
Future<bool> showParentalGate(BuildContext context, {Random? random}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => ParentalGateDialog(random: random ?? Random()),
  );
  return ok ?? false;
}

class ParentalGateDialog extends StatefulWidget {
  const ParentalGateDialog({super.key, required this.random});

  final Random random;

  static const maxAttempts = 3;
  static const questionKey = ValueKey('parentalGateQuestion');

  @override
  State<ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<ParentalGateDialog> {
  final _answer = TextEditingController();
  late int _a, _b;
  var _attempts = 0;
  var _wrong = false;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _newQuestion() {
    _a = 12 + widget.random.nextInt(8); // 12–19
    _b = 3 + widget.random.nextInt(7); // 3–9
  }

  void _submit() {
    if (int.tryParse(_answer.text.trim()) == _a * _b) {
      Navigator.of(context).pop(true);
      return;
    }
    _attempts++;
    if (_attempts >= ParentalGateDialog.maxAttempts) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _wrong = true;
      _answer.clear();
      _newQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      icon: const Icon(Icons.family_restroom),
      title: Text(l10n.parentalGateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.parentalGateBody, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(
            '$_a × $_b',
            key: ParentalGateDialog.questionKey,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
            semanticsLabel: l10n.parentalGateQuestion(_a, _b),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _answer,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              labelText: l10n.parentalGateAnswer,
              errorText: _wrong ? l10n.parentalGateWrong : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.parentalGateContinue)),
      ],
    );
  }
}
