import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/auth/staff.dart';
import '../../core/firebase/firebase_providers.dart';
import '../../core/widgets/common.dart';
import '../articles/data/articles_repository.dart';
import '../articles/presentation/widgets/article_picker.dart';
import 'operations_repository.dart';

String _age(DateTime? at) {
  if (at == null) return '';
  final d = DateTime.now().difference(at);
  if (d.inDays >= 1) return '${d.inDays} d';
  if (d.inHours >= 1) return '${d.inHours} h';
  return '${d.inMinutes} min';
}

// Review queue -------------------------------------------------------------------

class ReviewQueuePage extends ConsumerWidget {
  const ReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(reviewQueueProvider);
    return PageFrame(
      title: 'Review queue',
      subtitle: 'Everything sent for review, oldest first. Open an item to publish it, request changes or reject '
          'it with a note. Below: drafts sent back to their authors.',
      actions: [OutlinedButton(onPressed: () => ref.invalidate(reviewQueueProvider), child: const Text('Refresh'))],
      child: AsyncBody(
        value: queue,
        onRetry: () => ref.invalidate(reviewQueueProvider),
        data: (q) => ListView(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
          children: [
            SectionCard(
              title: 'Waiting for review (${q.waiting.length})',
              child: q.waiting.isEmpty
                  ? const Text('Nothing waiting. 🎉')
                  : Column(children: [for (final i in q.waiting) _QueueTile(item: i)]),
            ),
            SectionCard(
              title: 'Sent back with changes (${q.sentBack.length})',
              child: q.sentBack.isEmpty
                  ? const Text('No drafts are waiting on changes.')
                  : Column(children: [for (final i in q.sentBack) _QueueTile(item: i)]),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.item});
  final QueueItem item;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: SoftPill(label: item.kind, background: AdminColors.infoSoft, foreground: AdminColors.info),
    title: Text(item.title),
    subtitle: Text([
      if (item.note != null) 'Note: ${item.note}',
      'waiting ${_age(item.updatedAt)} · changed ${formatDateTime(item.updatedAt)}',
    ].join('\n')),
    isThreeLine: item.note != null,
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.go(item.editPath),
  );
}

// Feedback ------------------------------------------------------------------------------

class FeedbackPage extends ConsumerWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(feedbackStatusFilterProvider);
    final items = ref.watch(feedbackProvider);
    return PageFrame(
      title: 'Reader feedback',
      subtitle: '"Report a problem" from the app. Reports carry no account or contact details.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final MapEntry(:key, :value) in feedbackStatuses.entries)
                  ChoiceChip(
                    label: Text(value),
                    selected: status == key,
                    onSelected: (_) => ref.read(feedbackStatusFilterProvider.notifier).state = key,
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: items,
              data: (list) => list.isEmpty
                  ? const Center(child: Text('No reports here.'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                      children: [ListCard(children: [for (final f in list) _FeedbackTile(item: f)])],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackTile extends ConsumerWidget {
  const _FeedbackTile({required this.item});
  final FeedbackItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    final db = ref.watch(firestoreProvider);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      title: Text('${feedbackKinds[item.kind] ?? item.kind} · ${item.articleTitle}'),
      subtitle: Text([
        if (item.message.isNotEmpty) '"${item.message}"',
        '${item.language.toUpperCase()} · ${formatDateTime(item.createdAt)}',
        if (item.note != null) 'Staff note: ${item.note}',
      ].join('\n')),
      isThreeLine: true,
      trailing: Wrap(
        spacing: 4,
        children: [
          TextButton(onPressed: () => context.go('/articles/edit/${item.articleId}'), child: const Text('Open article')),
          PopupMenuButton<String>(
            tooltip: 'Mark as',
            onSelected: (status) async {
              String? note;
              if (status != 'new') {
                note = await askForNote(context,
                    title: 'Note (optional)', hint: 'What was done', action: feedbackStatuses[status]!, optional: true);
                if (note == null) return;
              }
              try {
                await setFeedbackStatus(db, staff, item.id, status, note: note == null || note.isEmpty ? null : note);
              } catch (e) {
                if (context.mounted) showError(context, e);
              }
            },
            itemBuilder: (_) => [
              for (final MapEntry(:key, :value) in feedbackStatuses.entries)
                if (key != item.status) PopupMenuItem(value: key, child: Text(value)),
            ],
          ),
        ],
      ),
    );
  }
}

// Home sections ----------------------------------------------------------------------------

class HomeSectionsPage extends ConsumerStatefulWidget {
  const HomeSectionsPage({super.key});

  @override
  ConsumerState<HomeSectionsPage> createState() => _HomeSectionsPageState();
}

class _HomeSectionsPageState extends ConsumerState<HomeSectionsPage> {
  ExploreChoice? _edited;
  final _titles = <String, String>{};
  bool _saving = false;

  Future<void> _loadTitles(List<String> ids) async {
    final missing = ids.where((id) => !_titles.containsKey(id)).toList();
    if (missing.isEmpty) return;
    final found = await ref.read(articlesRepositoryProvider).titles(missing);
    if (mounted) setState(() => _titles.addAll(found));
  }

  @override
  Widget build(BuildContext context) {
    final staff = ref.watch(currentStaffProvider);
    final stored = ref.watch(exploreChoiceProvider);
    return PageFrame(
      title: 'Home sections',
      subtitle: 'What the app shows on Discover (featured) and Explore (editors\' picks). Only published '
          'articles appear. Trending and recently updated fill themselves.',
      child: AsyncBody(
        value: stored,
        data: (initial) {
          final c = _edited ?? initial;
          _loadTitles([?c.featuredId, ...c.editorsPickIds]);
          final editable = staff.isAdmin;
          return ListView(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
            children: [
              if (!editable)
                const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('Only admins can change these.'))),
              SectionCard(
                title: 'Featured article',
                child: Row(
                  children: [
                    Expanded(child: Text(c.featuredId == null ? 'None' : (_titles[c.featuredId] ?? c.featuredId!))),
                    TextButton(
                      onPressed: !editable
                          ? null
                          : () async {
                              final a = await pickArticle(context, title: 'Featured article');
                              if (a != null) {
                                _titles[a.id] = a.title.en;
                                setState(() => _edited = (featuredId: a.id, editorsPickIds: c.editorsPickIds));
                              }
                            },
                      child: const Text('Choose'),
                    ),
                    if (c.featuredId != null)
                      TextButton(
                        onPressed: !editable
                            ? null
                            : () => setState(() => _edited = (featuredId: null, editorsPickIds: c.editorsPickIds)),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Editors\' picks (${c.editorsPickIds.length}/30)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, id) in c.editorsPickIds.indexed)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Text('${i + 1}.'),
                        title: Text(_titles[id] ?? id),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Move up',
                              onPressed: editable && i > 0
                                  ? () => setState(() => _edited = (
                                        featuredId: c.featuredId,
                                        editorsPickIds: [...c.editorsPickIds]..insert(i - 1, c.editorsPickIds[i])..removeAt(i + 1),
                                      ))
                                  : null,
                              icon: const Icon(Icons.arrow_upward, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              onPressed: editable
                                  ? () => setState(() => _edited = (
                                        featuredId: c.featuredId,
                                        editorsPickIds: [...c.editorsPickIds]..removeAt(i),
                                      ))
                                  : null,
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Add article'),
                        onPressed: !editable || c.editorsPickIds.length >= 30
                            ? null
                            : () async {
                                final a = await pickArticle(context,
                                    title: 'Add an editors\' pick', exclude: c.editorsPickIds.toSet());
                                if (a != null) {
                                  _titles[a.id] = a.title.en;
                                  setState(() => _edited = (
                                        featuredId: c.featuredId,
                                        editorsPickIds: [...c.editorsPickIds, a.id],
                                      ));
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: !editable || _edited == null || _saving
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          try {
                            await saveExploreChoice(ref.read(firestoreProvider), staff, _edited!);
                            ref.invalidate(exploreChoiceProvider);
                            if (context.mounted) showDone(context, 'Home sections saved');
                            setState(() => _edited = null);
                          } catch (e) {
                            if (context.mounted) showError(context, e);
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        },
                  child: const Text('Save'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Audit log ------------------------------------------------------------------------------

class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => PageFrame(
    title: 'Audit log',
    subtitle: 'Role changes, package removals and scheduled publishing, newest first. Written by Cloud '
        'Functions only.',
    child: AsyncBody(
      value: ref.watch(auditProvider),
      data: (entries) => entries.isEmpty
          ? const Center(child: Text('Nothing logged yet.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
              children: [
                ListCard(children: [
                  for (final e in entries)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      title: Text('${e['action'] ?? '?'} · ${e['email'] ?? e['target'] ?? ''}'),
                      subtitle: Text([
                        'by ${e['by'] ?? '?'}',
                        if (e['from'] != null || e['to'] != null) '${e['from'] ?? '—'} → ${e['to'] ?? '—'}',
                        formatDateTime((e['at'] as dynamic)?.toDate() as DateTime?),
                      ].join(' · ')),
                    ),
                ]),
              ],
            ),
    ),
  );
}

// Usage card for the dashboard -----------------------------------------------------------------

class UsageCard extends ConsumerWidget {
  const UsageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Reading, last 7 days',
      subtitle: 'Anonymous counts from the app (no accounts or devices). Days are UTC.',
      child: AsyncBody(
        value: ref.watch(usageProvider),
        data: (u) {
          final maxViews = u.days.fold<int>(1, (m, d) => d.$2 > m ? d.$2 : m);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 32,
                runSpacing: 12,
                children: [
                  _Big('${u.views}', 'article views'),
                  _Big('${u.searches}', 'searches'),
                  _Big('${(u.zeroRate * 100).round()}%', 'searches with no results'),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 80,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (day, n) in u.days)
                      Expanded(
                        child: Tooltip(
                          message: '$day: $n views',
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 4 + 70 * n / maxViews,
                            decoration: BoxDecoration(
                              color: AdminColors.positive,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Most read', style: theme.textTheme.titleSmall),
              if (u.topArticles.isEmpty) const Text('No reading recorded yet.'),
              for (final (id, n) in u.topArticles) Text('$id · $n'),
              const SizedBox(height: 12),
              Text('Searches that found nothing (words kept 30 days)', style: theme.textTheme.titleSmall),
              if (u.zeroTerms.isEmpty) const Text('None.'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final (t, n) in u.zeroTerms) Chip(label: Text('$t · $n'))],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineMedium),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

// Translations ---------------------------------------------------------------------

const _viLabels = {
  'complete': ('Vietnamese complete', AdminColors.positiveSoft, AdminColors.positive),
  'partial': ('Vietnamese partly done', AdminColors.warningSoft, AdminColors.warning),
  'missing': ('No Vietnamese', AdminColors.warningSoft, AdminColors.warning),
  'unknown': ('Not checked yet', AdminColors.infoSoft, AdminColors.info),
};

class TranslationsPage extends ConsumerWidget {
  const TranslationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onlyWork = ref.watch(translationsOnlyNeedingWorkProvider);
    return PageFrame(
      title: 'Translations',
      subtitle: 'Readers see an article in Vietnamese only when all of it is translated. "Out of date" means the '
          'English changed after the Vietnamese was last edited. Status updates whenever an article is saved.',
      actions: [OutlinedButton(onPressed: () => ref.invalidate(translationsProvider), child: const Text('Refresh'))],
      child: AsyncBody(
        value: ref.watch(translationsProvider),
        onRetry: () => ref.invalidate(translationsProvider),
        data: (rows) {
          final count = {for (final k in _viLabels.keys) k: rows.where((r) => r.vi == k).length};
          final outdated = rows.where((r) => r.viOutdated).length;
          final shown = onlyWork ? rows.where((r) => r.needsWork).toList() : rows;
          return ListView(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final MapEntry(:key, :value) in _viLabels.entries)
                    SoftPill(label: '${value.$1}: ${count[key]}', background: value.$2, foreground: value.$3),
                  SoftPill(label: 'Out of date: $outdated', background: AdminColors.warningSoft, foreground: AdminColors.warning),
                  const SizedBox(width: 16),
                  FilterChip(
                    label: const Text('Only those needing work'),
                    selected: onlyWork,
                    onSelected: (v) => ref.read(translationsOnlyNeedingWorkProvider.notifier).state = v,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Text('Everything is translated. 🎉'))
              else
                ListCard(children: [
                  for (final r in shown)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                      title: Text(r.title),
                      subtitle: Text('${r.status} · changed ${formatDateTime(r.updatedAt)}'),
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          if (r.viOutdated)
                            const SoftPill(label: 'Out of date', background: AdminColors.warningSoft, foreground: AdminColors.warning),
                          SoftPill(
                            label: _viLabels[r.vi]?.$1 ?? r.vi,
                            background: _viLabels[r.vi]?.$2 ?? AdminColors.infoSoft,
                            foreground: _viLabels[r.vi]?.$3 ?? AdminColors.info,
                          ),
                        ],
                      ),
                      onTap: () => context.go('/articles/edit/${r.id}'),
                    ),
                ]),
            ],
          );
        },
      ),
    );
  }
}
