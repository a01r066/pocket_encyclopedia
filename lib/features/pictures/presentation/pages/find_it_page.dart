import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../domain/find_it_game.dart';
import '../pages/pictures_page.dart';

/// Tap where each label belongs. No timer, no score to lose: misses show
/// where you tapped, and after two the spot is shown.
class FindItPage extends ConsumerWidget {
  const FindItPage({super.key, required this.articleId, this.random});

  final String articleId;

  /// For tests: a fixed order.
  final Random? random;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(articleProvider(articleId));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.findItTitle)),
      body: AsyncValueView(
        value: article,
        onRetry: () => ref.invalidate(articleProvider(articleId)),
        loading: () => const ArticleSkeleton(),
        data: (a) => _Game(article: a, random: random),
      ),
    );
  }
}

class _Game extends ConsumerStatefulWidget {
  const _Game({required this.article, this.random});

  final Article article;
  final Random? random;

  @override
  ConsumerState<_Game> createState() => _GameState();
}

class _GameState extends ConsumerState<_Game> {
  late FindItGame _game = _start();

  FindItGame _start() => FindItGame.start(widget.article.hero?.labels ?? const [], random: widget.random);

  void _tap(Offset normalized) {
    final next = _game.tap(normalized);
    setState(() => _game = next);
    if (next.done) ref.read(activityProvider.notifier).recordActivity();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hero = widget.article.hero!;
    final visual = CategoryVisual.of(ref.watch(categoryProvider(widget.article.categoryId)), scheme);
    final target = _game.current;
    final found = _game.targets.take(_game.index).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (target != null) ...[
          Text(l10n.findItProgress(_game.index + 1, _game.targets.length), style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(l10n.findItPrompt(target.text), style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            _game.showHint
                ? l10n.findItHint
                : _game.missesNow > 0
                    ? l10n.findItTryAgain
                    : l10n.findItTap,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ] else ...[
          Text(l10n.findItDoneTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l10n.findItDoneBody(_game.firstTry, _game.targets.length), style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: LayoutBuilder(
              builder: (context, c) {
                Offset at(double x, double y) => Offset(x * c.maxWidth, y * c.maxHeight);
                return GestureDetector(
                  key: const ValueKey('findItPicture'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: _game.done
                      ? null
                      : (d) => _tap(Offset(d.localPosition.dx / c.maxWidth, d.localPosition.dy / c.maxHeight)),
                  child: Stack(
                    children: [
                      Positioned.fill(child: PictureThumb(illustration: hero, visual: visual)),
                      for (final l in found)
                        _Marker(at: at(l.x, l.y), color: scheme.primary, icon: Icons.check, label: l.text),
                      if (_game.lastMiss case final miss? when target != null)
                        _Marker(at: at(miss.dx, miss.dy), color: scheme.error, icon: Icons.close),
                      if (_game.showHint && target != null)
                        _Hint(at: at(target.x, target.y), radius: FindItGame.radius * c.maxWidth, color: scheme.tertiary),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_game.done) ...[
          FilledButton.icon(
            onPressed: () => setState(() => _game = _start()),
            icon: const Icon(Icons.replay),
            label: Text(l10n.findItAgain),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.article(widget.article.id)),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(l10n.answerReadMore),
          ),
        ],
      ],
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.at, required this.color, required this.icon, this.label});

  final Offset at;
  final Color color;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) => Positioned(
        left: at.dx - 14,
        top: at.dy - 14,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 14, backgroundColor: color, child: Icon(icon, size: 16, color: Colors.white)),
            if (label != null)
              Container(
                margin: const EdgeInsets.only(left: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                child: Text(label!, style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
          ],
        ),
      );
}

class _Hint extends StatelessWidget {
  const _Hint({required this.at, required this.radius, required this.color});

  final Offset at;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
        left: at.dx - radius,
        top: at.dy - radius,
        child: IgnorePointer(
          child: Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
              color: color.withValues(alpha: 0.15),
            ),
          ),
        ),
      );
}
