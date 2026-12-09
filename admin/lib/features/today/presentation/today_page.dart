import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/content_status.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/localized_field.dart';
import '../../articles/data/articles_repository.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../../quizzes/data/quizzes_repository.dart';
import '../data/daily_repository.dart';
import '../domain/daily_entry.dart';

/// English titles for a set of article ids (key: ids joined by commas).
final _titlesProvider = FutureProvider.autoDispose.family<Map<String, String>, String>((ref, key) {
  final ids = key.isEmpty ? <String>[] : key.split(',');
  return ref.watch(articlesRepositoryProvider).titles(ids);
});

/// A calendar of editor-chosen Today picks. Empty days use the app's
/// automatic rotation.
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final staff = ref.watch(currentStaffProvider);
    final entries = ref.watch(dailyMonthProvider(_month));
    final ids = (entries.value?.values.map((e) => e.articleId).whereType<String>().toSet().toList() ?? [])..sort();
    final titles = ref.watch(_titlesProvider(ids.join(','))).value ?? const {};
    final theme = Theme.of(context);
    return PageFrame(
      title: 'Today',
      subtitle: staff.isAdmin
          ? 'Pick the article, teaser and quiz question for a day. Empty days are chosen automatically.'
          : 'Only admins can schedule days.',
      actions: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
          icon: const Icon(Icons.chevron_left),
        ),
        SizedBox(
          width: 160,
          child: Center(child: Text(DateFormat('MMMM y').format(_month), style: theme.textTheme.titleMedium)),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
      child: AsyncBody(
        value: entries,
        data: (map) {
          final first = DateTime(_month.year, _month.month);
          final days = DateTime(_month.year, _month.month + 1, 0).day;
          final lead = first.weekday - 1; // Monday first
          final today = dateKeyOf(DateTime.now());
          return Padding(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final d in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                      Expanded(
                        child: Center(child: Text(d, style: theme.textTheme.labelMedium)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 7,
                    childAspectRatio: 1.25,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    children: [
                      for (var i = 0; i < lead; i++) const SizedBox(),
                      for (var d = 1; d <= days; d++)
                        () {
                          final key = dateKeyOf(DateTime(_month.year, _month.month, d));
                          final e = map[key];
                          return _DayCell(
                            day: d,
                            entry: e,
                            title: e?.articleId == null ? null : (titles[e!.articleId] ?? e.articleId),
                            isToday: key == today,
                            isPast: key.compareTo(today) < 0,
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => _DayDialog(
                                entry: e ?? DailyEntry(dateKey: key),
                                scheduled: e != null,
                                articleTitle: e?.articleId == null ? null : titles[e!.articleId],
                                canEdit: staff.isAdmin,
                              ),
                            ),
                          );
                        }(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.entry,
    required this.title,
    required this.isToday,
    required this.isPast,
    required this.onTap,
  });

  final int day;
  final DailyEntry? entry;
  final String? title;
  final bool isToday;
  final bool isPast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: entry != null ? AdminColors.primarySoft.withValues(alpha: isPast ? 0.5 : 1) : AdminColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isToday
            ? const BorderSide(color: AdminColors.borderStrong, width: 1.5)
            : const BorderSide(color: AdminColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$day', style: theme.textTheme.labelLarge?.copyWith(color: isPast ? scheme.outline : null)),
              if (entry == null)
                Text('Automatic', style: theme.textTheme.bodySmall?.copyWith(color: scheme.outline))
              else ...[
                if (title != null)
                  Text(title!, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                if (entry!.hook.en.isNotEmpty)
                  Text(
                    '“${entry!.hook.en}”',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                if (entry!.quizId != null) const Icon(Icons.quiz_outlined, size: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDialog extends ConsumerStatefulWidget {
  const _DayDialog({required this.entry, required this.scheduled, required this.articleTitle, required this.canEdit});
  final DailyEntry entry;
  final bool scheduled;
  final String? articleTitle;
  final bool canEdit;

  @override
  ConsumerState<_DayDialog> createState() => _DayDialogState();
}

class _DayDialogState extends ConsumerState<_DayDialog> {
  late DailyEntry _e = widget.entry;
  late String? _articleTitle = widget.articleTitle;
  ContentStatus? _articleStatus;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref.read(dailyRepositoryProvider).save(_e, ref.read(currentStaffProvider));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    setState(() => _busy = true);
    try {
      await ref.read(dailyRepositoryProvider).clear(_e.dateKey);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizzes = ref.watch(quizzesProvider).value ?? const [];
    final quiz = quizzes.where((q) => q.id == _e.quizId).firstOrNull;
    final edit = widget.canEdit;
    return AlertDialog(
      title: Text(DateFormat('EEEE d MMMM y').format(DateTime.parse(_e.dateKey))),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Curiosity of the day', style: Theme.of(context).textTheme.titleSmall),
              Row(
                children: [
                  Expanded(child: Text(_e.articleId == null ? 'Automatic' : (_articleTitle ?? _e.articleId!))),
                  if (edit)
                    TextButton(
                      onPressed: () async {
                        final a = await pickArticle(context);
                        if (a == null) return;
                        setState(() {
                          _e = _e.copyWith(articleId: a.id);
                          _articleTitle = a.title.en;
                          _articleStatus = a.status;
                        });
                      },
                      child: const Text('Choose article'),
                    ),
                  if (edit && _e.articleId != null)
                    TextButton(
                      onPressed: () => setState(() => _e = _e.copyWith(articleId: null)),
                      child: const Text('Automatic'),
                    ),
                ],
              ),
              if (_articleStatus != null && _articleStatus != ContentStatus.published)
                Text(
                  'This article isn\'t published, so readers will get the automatic pick instead.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 12),
              LocalizedField(
                label: 'Teaser line',
                value: _e.hook,
                enabled: edit,
                helper: 'Optional, e.g. "Why is the sea salty?"',
                onChanged: (v) => setState(() => _e = _e.copyWith(hook: v)),
              ),
              const SizedBox(height: 16),
              Text('Question of the day', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: quiz?.id,
                      decoration: const InputDecoration(labelText: 'Quiz'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Automatic')),
                        for (final q in quizzes)
                          DropdownMenuItem(value: q.id, child: Text('${q.title.en} (${q.status.label})')),
                      ],
                      onChanged: edit
                          ? (v) => setState(() => _e = _e.copyWith(quizId: v, questionIndex: v == null ? null : 0))
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (quiz != null)
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: (_e.questionIndex ?? 0).clamp(0, quiz.questions.length - 1),
                        decoration: const InputDecoration(labelText: 'Question'),
                        items: [
                          for (final (i, q) in quiz.questions.indexed)
                            DropdownMenuItem(
                              value: i,
                              child: Text('${i + 1}. ${q.prompt.en}', overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: edit ? (v) => setState(() => _e = _e.copyWith(questionIndex: v)) : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (edit && widget.scheduled) TextButton(onPressed: _busy ? null : _clear, child: const Text('Make automatic')),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(edit ? 'Cancel' : 'Close')),
        if (edit) FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
      ],
    );
  }
}
