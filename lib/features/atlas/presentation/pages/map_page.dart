import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/domain/entities/category.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../providers/atlas_providers.dart';
import '../widgets/subject_filter.dart';
import '../widgets/world_map.dart';

/// Places on an offline world map (EP-034), with a list view that screen
/// readers and keyboards can use. [focusId] selects one article's place
/// (from "On the map" in an article).
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key, this.focusId});
  final String? focusId;

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  late String? _selected = widget.focusId;
  bool _list = false;

  @override
  void didUpdateWidget(MapPage old) {
    super.didUpdateWidget(old);
    if (old.focusId != widget.focusId) _selected = widget.focusId;
  }

  void _open(Article a) => context.push(Routes.article(a.id));

  Future<void> _tapped(List<Article> hits) async {
    if (hits.length == 1) {
      setState(() => _selected = hits.single.id);
      return;
    }
    // Several places under the finger: let the reader choose.
    final chosen = await showModalBottomSheet<Article>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(context.l10n.mapHere(hits.length), style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final a in hits)
              ArticleTile(
                title: a.title,
                subtitle: a.place!.label,
                categoryId: a.categoryId,
                onTap: () => Navigator.pop(context, a),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) setState(() => _selected = chosen.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final articles = ref.watch(placedArticlesProvider);
    final land = ref.watch(landRingsProvider);
    final tree = ref.watch(categoriesProvider).value ?? const <Category>[];
    final subject = ref.watch(atlasSubjectProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        actions: [
          IconButton(
            tooltip: _list ? l10n.mapShowMap : l10n.mapShowList,
            icon: Icon(_list ? Icons.public : Icons.list),
            onPressed: () => setState(() => _list = !_list),
          ),
        ],
      ),
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(placedArticlesProvider),
        data: (all) {
          if (all.isEmpty) return MessageView(icon: Icons.public, message: l10n.mapEmpty);
          final shown = inSubject(all, subject, tree);
          final selected = shown.where((a) => a.id == _selected).firstOrNull;
          if (_list) {
            final sorted = [...shown]..sort((a, b) => (a.place!.label ?? a.title).compareTo(b.place!.label ?? b.title));
            return ListView(
              children: [
                SubjectFilter(articles: all),
                for (final a in sorted)
                  ArticleTile(
                    title: a.title,
                    subtitle: a.place!.label,
                    categoryId: a.categoryId,
                    onTap: () => _open(a),
                  ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubjectFilter(articles: all),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Center(
                        child: switch (land) {
                          AsyncValue(:final value?) => WorldMap(
                            land: value,
                            articles: shown,
                            selectedId: selected?.id,
                            onTapDots: _tapped,
                            semanticsLabel: l10n.mapSemantics(shown.length),
                          ),
                          AsyncError() => const Icon(Icons.public_off, size: 48),
                          _ => const CircularProgressIndicator(),
                        },
                      ),
                    ),
                    if (selected != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: _PlaceCard(article: selected, onOpen: () => _open(selected)),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  '${l10n.mapZoomHint}  ·  ${l10n.mapCredit}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.article, required this.onOpen});
  final Article article;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title, style: theme.textTheme.titleMedium),
                  if (article.place!.label case final label?)
                    Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: onOpen, child: Text(context.l10n.mapRead)),
          ],
        ),
      ),
    );
  }
}
