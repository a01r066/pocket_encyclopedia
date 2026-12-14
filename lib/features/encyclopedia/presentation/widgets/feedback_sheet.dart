import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../l10n/l10n.dart';
import '../../../feedback/data/feedback_remote.dart';
import '../../domain/entities/article.dart';

/// "Report a problem" for an article: a grown-up check (it sends text out
/// of the app), then what's wrong and an optional note.
Future<void> showFeedbackSheet(BuildContext context, Article article) async {
  if (!await showParentalGate(context) || !context.mounted) return;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _FeedbackSheet(article: article),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.feedbackThanks)));
  }
}

class _FeedbackSheet extends ConsumerStatefulWidget {
  const _FeedbackSheet({required this.article});
  final Article article;

  @override
  ConsumerState<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<_FeedbackSheet> {
  FeedbackKind? _kind;
  final _note = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final kind = _kind;
    if (kind == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(feedbackRemoteProvider).send(
        articleId: widget.article.id,
        articleTitle: widget.article.title,
        kind: kind,
        language: ref.read(contentLanguageProvider),
        message: _note.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = errorMessageFor(mapToFailure(e, st), context.l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kinds = {
      FeedbackKind.mistake: l10n.feedbackMistake,
      FeedbackKind.unclear: l10n.feedbackUnclear,
      FeedbackKind.picture: l10n.feedbackPicture,
      FeedbackKind.other: l10n.feedbackOther,
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.feedbackReport, style: theme.textTheme.titleLarge),
              const SizedBox(height: Space.xs),
              Text(widget.article.title, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: Space.lg),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final MapEntry(:key, :value) in kinds.entries)
                    ChoiceChip(
                      label: Text(value),
                      selected: _kind == key,
                      onSelected: (_) => setState(() => _kind = key),
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              TextField(
                controller: _note,
                maxLength: FeedbackRemote.maxMessage,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.feedbackNote,
                  helperText: l10n.feedbackNoteHint,
                  helperMaxLines: 2,
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: Space.sm),
                  child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                ),
              const SizedBox(height: Space.lg),
              FilledButton(
                onPressed: _kind == null || _sending ? null : _send,
                child: Text(l10n.feedbackSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
