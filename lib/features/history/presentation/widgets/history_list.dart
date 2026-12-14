import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../../domain/history_entry.dart';
import '../providers/history_providers.dart';

/// Reading history, newest first, with how far each article was read.
/// Swipe to remove one; "Clear" asks first.
class HistoryList extends ConsumerWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = ref.watch(historyProvider);
    final signedIn = ref.watch(currentUserProvider) != null;
    if (entries.isEmpty) {
      return MessageView(icon: Icons.history, message: l10n.historyEmpty);
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      itemCount: entries.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return PageBody(
            maxWidth: Layout.formColumn,
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.sm, Space.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    signedIn ? l10n.historySynced : l10n.historyThisDevice,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
                TextButton(onPressed: () => _confirmClear(context, ref), child: Text(l10n.historyClear)),
              ],
            ),
          );
        }
        final e = entries[i - 1];
        return PageBody(
          maxWidth: Layout.formColumn,
          padding: EdgeInsets.zero,
          child: Dismissible(
            key: ValueKey('history-${e.articleId}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              color: theme.colorScheme.errorContainer,
              child: Icon(Icons.delete_outline, color: theme.colorScheme.onErrorContainer),
            ),
            onDismissed: (_) => ref.read(deviceHistoryProvider.notifier).remove(e.articleId),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArticleTile(
                  title: e.title,
                  categoryId: e.categoryId,
                  subtitle: _subtitle(context, e),
                  onTap: () => context.push(Routes.article(e.articleId)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(82, 0, Space.lg, Space.md),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: e.progress,
                      minHeight: 4,
                      color: e.finished ? context.palette.success : null,
                      semanticsLabel: l10n.historyProgress((e.progress * 100).round()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _subtitle(BuildContext context, HistoryEntry e) {
    final l10n = context.l10n;
    final when = MaterialLocalizations.of(context).formatShortDate(e.readAt);
    final how = e.finished ? l10n.historyFinished : l10n.historyProgress((e.progress * 100).round());
    return '$how · $when';
  }

  static Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.historyClearTitle),
        content: Text(l10n.historyClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.historyClear)),
        ],
      ),
    );
    if (ok == true) await ref.read(deviceHistoryProvider.notifier).clear();
  }
}
