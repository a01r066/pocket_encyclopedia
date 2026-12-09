import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the open editor has unsaved edits; the router asks before
/// leaving (see `onExit` in app/router.dart).
final unsavedChangesProvider = NotifierProvider<UnsavedChanges, bool>(UnsavedChanges.new);

class UnsavedChanges extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool dirty) {
    if (state != dirty) state = dirty;
  }
}

Future<bool> confirmDiscard(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have edits that aren\'t saved yet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
        ],
      ),
    ) ??
    false;
