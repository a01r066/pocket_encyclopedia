import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';
import '../providers/connections_providers.dart';
import '../providers/encyclopedia_providers.dart';
import '../widgets/article_tile.dart';
import '../widgets/connections_section.dart';

/// Walk the links between articles (EP-032): the article in the middle,
/// what it connects to around it. Tapping one moves it to the middle. A
/// grouped list under the picture says the same for screen readers.
class ConnectionsPage extends ConsumerWidget {
  const ConnectionsPage({super.key, required this.articleId});
  final String articleId;

  static const maxAround = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final article = ref.watch(articleProvider(articleId));
    final links = ref.watch(connectionsProvider(articleId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.connectionsTitle)),
      body: AsyncValueView(
        value: links,
        onRetry: () => ref.invalidate(connectionsProvider(articleId)),
        data: (list) {
          final centre = article.value;
          if (centre == null) return const SizedBox.shrink();
          if (list.isEmpty) {
            return MessageView(
              icon: Icons.hub_outlined,
              message: l10n.connectionsEmpty,
              actionLabel: l10n.connectionsOpenArticle,
              onAction: () => context.replace(Routes.article(centre.id)),
            );
          }
          final around = list.take(maxAround).toList();
          return ListView(
            children: [
              PageBody(
                maxWidth: Layout.readingColumn,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Semantics(
                      label: l10n.connectionsMapLabel(centre.title, list.length),
                      child: ExcludeSemantics(
                        child: AspectRatio(
                          // One or two links sit above and below the centre,
                          // so a shorter box avoids a tall empty gap.
                          aspectRatio: around.length <= 2 ? 1.6 : 1.1,
                          child: _Graph(
                            centre: centre,
                            around: around,
                            onCentre: () => context.push(Routes.article(centre.id)),
                            onPick: (a) => context.replace(Routes.connections(a.id)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final (type, articles) in groupLinks(list)) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 2),
                        child: Semantics(
                          header: true,
                          child: Text(connectionLabel(l10n, type), style: Theme.of(context).textTheme.titleSmall),
                        ),
                      ),
                      for (final a in articles)
                        ArticleTile(
                          title: a.title,
                          subtitle: a.subtitle ?? a.summary,
                          categoryId: a.categoryId,
                          onTap: () => context.replace(Routes.connections(a.id)),
                        ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Graph extends StatelessWidget {
  const _Graph({required this.centre, required this.around, required this.onCentre, required this.onPick});

  final Article centre;
  final List<Linked> around;
  final VoidCallback onCentre;
  final ValueChanged<Article> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final palette = context.palette;
    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      final radius = math.min(math.min(size.width, size.height) * 0.36, size.height / 2 - 36);
      // A single link sits above the centre: shift both down so the pair is
      // balanced in the box instead of leaving its lower half empty.
      final c = size.center(Offset.zero) + Offset(0, around.length == 1 ? radius / 2 : 0);
      final nodeWidth = math.min(140.0, size.width * 0.3);
      Offset at(int i) {
        // Start at the top and go clockwise.
        final angle = -math.pi / 2 + 2 * math.pi * i / math.max(1, around.length);
        return c + Offset(math.cos(angle), math.sin(angle)) * radius;
      }

      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _Lines(
                centre: c,
                ends: [for (var i = 0; i < around.length; i++) at(i)],
                color: palette.border,
              ),
            ),
          ),
          for (final (i, (type, a)) in around.indexed)
            Positioned(
              left: at(i).dx - nodeWidth / 2,
              top: at(i).dy - 30,
              width: nodeWidth,
              child: _Node(
                kicker: connectionLabel(l10n, type),
                title: a.title,
                onTap: () => onPick(a),
              ),
            ),
          Positioned(
            left: c.dx - nodeWidth * 0.65,
            top: c.dy - 34,
            width: nodeWidth * 1.3,
            child: Material(
              color: palette.brandContainer,
              shape: StadiumBorder(side: BorderSide(color: palette.brand, width: 1.5)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onCentre,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Text(
                    centre.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: palette.onBrandContainer),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.kicker, required this.title, required this.onTap});
  final String kicker;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: context.palette.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(kicker, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall?.copyWith(color: context.palette.goldInk)),
              Text(title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lines extends CustomPainter {
  _Lines({required this.centre, required this.ends, required this.color});
  final Offset centre;
  final List<Offset> ends;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (final e in ends) {
      canvas.drawLine(centre, e, paint);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => old.centre != centre || old.ends.length != ends.length || old.color != color;
}
