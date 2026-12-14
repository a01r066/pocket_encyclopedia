import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';
import '../providers/connections_providers.dart';

String connectionLabel(AppLocalizations l10n, ConnectionType t) => switch (t) {
  ConnectionType.partOf => l10n.connPartOf,
  ConnectionType.includes => l10n.connIncludes,
  ConnectionType.causes => l10n.connCauses,
  ConnectionType.causedBy => l10n.connCausedBy,
  ConnectionType.influenced => l10n.connInfluenced,
  ConnectionType.influencedBy => l10n.connInfluencedBy,
  ConnectionType.createdBy => l10n.connCreatedBy,
  ConnectionType.created => l10n.connCreated,
  ConnectionType.locatedIn => l10n.connLocatedIn,
  ConnectionType.locationOf => l10n.connLocationOf,
  ConnectionType.relatedTo => l10n.connRelatedTo,
};

/// Links grouped by kind, in the order of [ConnectionType].
List<(ConnectionType, List<Article>)> groupLinks(List<Linked> links) => [
  for (final t in ConnectionType.values)
    if ([for (final (k, a) in links) if (k == t) a] case final list when list.isNotEmpty) (t, list),
];

/// "How it connects" at the end of an article; hidden when it has no links.
class ConnectionsSection extends ConsumerWidget {
  const ConnectionsSection({super.key, required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(connectionsProvider(articleId)).value ?? const <Linked>[];
    if (links.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l10n.connectionsTitle, style: theme.textTheme.titleLarge)),
        const SizedBox(height: 8),
        for (final (type, articles) in groupLinks(links))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(connectionLabel(l10n, type), style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final a in articles)
                      ActionChip(label: Text(a.title), onPressed: () => context.push(Routes.article(a.id))),
                  ],
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: () => context.push(Routes.connections(articleId)),
          icon: const Icon(Icons.hub_outlined),
          label: Text(l10n.connectionsExplore),
        ),
      ],
    );
  }
}
