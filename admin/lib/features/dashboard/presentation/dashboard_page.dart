import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../../articles/domain/article_draft.dart';
import '../../operations/operations_pages.dart';
import '../data/dashboard_repository.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    final stats = ref.watch(dashboardProvider);
    final name = staff.displayName?.trim().isNotEmpty == true ? staff.displayName!.trim() : staff.label;
    return PageFrame(
      title: 'Overview',
      subtitle: 'Hello, $name. ${staff.isAdmin ? 'Content status, what needs review, and what changed recently.' : 'Write drafts and send them for review; an admin publishes them.'}',
      actions: [
        OutlinedButton(onPressed: () => ref.invalidate(dashboardProvider), child: const Text('Refresh')),
        FilledButton(onPressed: () => context.go(Paths.newArticle), child: const Text('New article')),
      ],
      child: AsyncBody(
        value: stats,
        onRetry: () => ref.invalidate(dashboardProvider),
        data: (s) => ListView(
          padding: const EdgeInsets.fromLTRB(40, 4, 40, 40),
          children: [
            _NowStrip(stats: s),
            const SizedBox(height: 24),
            _OverviewCard(stats: s),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, c) {
                final lists = [
                  _ArticleList(title: 'Waiting for review', items: s.waitingForReview, empty: 'Nothing waiting.'),
                  _ArticleList(title: 'Recently changed', items: s.recentlyChanged, empty: 'No changes yet.'),
                ];
                return c.maxWidth > 900
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: lists[0]),
                          const SizedBox(width: 24),
                          Expanded(child: lists[1]),
                        ],
                      )
                    : Column(children: lists);
              },
            ),
            const SizedBox(height: 24),
            const UsageCard(),
          ],
        ),
      ),
    );
  }
}

/// One-line summary of what needs attention, like a "today so far" strip.
class _NowStrip extends StatelessWidget {
  const _NowStrip({required this.stats});
  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    Widget item(String label, int value, String note, {VoidCallback? onTap, bool warn = false}) => InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$label '),
                TextSpan(
                  text: '$value',
                  style: TextStyle(fontWeight: FontWeight.w700, color: warn && value > 0 ? AdminColors.danger : null),
                ),
                TextSpan(text: '  $note', style: const TextStyle(color: AdminColors.textFaint, fontSize: 15)),
              ]),
              style: const TextStyle(fontSize: 17),
            ),
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
        child: Wrap(
          spacing: 40,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AdminColors.positive, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                const Text('Right now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(width: 12),
                const Text('what needs attention', style: TextStyle(color: AdminColors.textFaint, fontSize: 15)),
              ],
            ),
            item('In review', stats.articles[ContentStatus.review] ?? 0, 'articles',
                onTap: () => context.go('${Paths.articles}?status=review')),
            item('Not reviewed', stats.unreviewedPublished, 'published, no sign-off',
                warn: true, onTap: () => context.go('${Paths.articles}?status=published')),
            item('Today picks', stats.scheduledNext14, 'of the next 14 days', onTap: () => context.go(Paths.today)),
            item('Drafts', stats.articles[ContentStatus.draft] ?? 0, 'articles',
                onTap: () => context.go('${Paths.articles}?status=draft')),
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.stats});
  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final published = stats.articles[ContentStatus.published] ?? 0;
    final total = stats.articles.values.fold(0, (a, b) => a + b);
    final notPublished = total - published - (stats.articles[ContentStatus.archived] ?? 0);
    final tiles = [
      _BigNumber(
        label: 'Published articles',
        value: published,
        color: AdminColors.positive,
        note: '$total in total · ${stats.unreviewedPublished} not reviewed yet',
        onTap: () => context.go('${Paths.articles}?status=published'),
      ),
      _BigNumber(
        label: 'Being written',
        value: notPublished,
        note: '${stats.articles[ContentStatus.draft] ?? 0} drafts · ${stats.articles[ContentStatus.review] ?? 0} in review',
        onTap: () => context.go(Paths.articles),
      ),
      _BigNumber(
        label: 'Quizzes',
        value: stats.quizzes,
        note: 'Shown in the app\'s Quizzes tab and as Question of the day',
        onTap: () => context.go(Paths.quizzes),
      ),
      _BigNumber(
        label: 'Categories',
        value: stats.categories,
        note: 'Subjects on the Explore tab',
        onTap: () => context.go(Paths.categories),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Content overview', style: theme.textTheme.titleLarge?.copyWith(fontSize: 28)),
                      const SizedBox(height: 8),
                      Text('All articles, quizzes and categories · updated ${DateFormat('HH:mm').format(DateTime.now())}',
                          style: theme.textTheme.bodyLarge?.copyWith(color: AdminColors.textMuted)),
                    ],
                  ),
                ),
                const SoftPill(label: 'Live data', large: true),
              ],
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth > 760 ? 2 : 1;
                final w = (c.maxWidth - (cols - 1) * 24) / cols;
                return Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: [for (final t in tiles) SizedBox(width: w, child: t)],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BigNumber extends StatelessWidget {
  const _BigNumber({required this.label, required this.value, required this.note, this.color, this.onTap});

  final String label;
  final int value;
  final String note;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AdminColors.muted,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 19, color: AdminColors.textMuted)),
                const SizedBox(height: 12),
                Text(
                  NumberFormat.decimalPattern().format(value),
                  style: TextStyle(
                    fontSize: 64,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                    color: color ?? AdminColors.text,
                  ),
                ),
                const SizedBox(height: 16),
                Text(note, style: const TextStyle(fontSize: 15, color: AdminColors.textMuted)),
              ],
            ),
          ),
        ),
      );
}

class _ArticleList extends ConsumerWidget {
  const _ArticleList({required this.title, required this.items, required this.empty});

  final String title;
  final List<ArticleDraft> items;
  final String empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(displayLanguageProvider);
    return SectionCard(
      title: title,
      child: items.isEmpty
          ? Text(empty, style: const TextStyle(color: AdminColors.textMuted))
          : Column(
              children: [
                for (final (i, a) in items.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(a.title.en.isEmpty ? a.id : a.title.shown(lang)),
                    subtitle: Text('Changed ${formatDateTime(a.updatedAt?.toDate())}'),
                    trailing: StatusChip(a.status),
                    onTap: () => context.go(Paths.article(a.id)),
                  ),
                ],
              ],
            ),
    );
  }
}
