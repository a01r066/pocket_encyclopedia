import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../paths/domain/learning_path.dart';
import '../../../paths/presentation/providers/paths_providers.dart';
import '../../../profiles/domain/entities/reader_profile.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../../profiles/presentation/widgets/profile_avatar.dart';
import '../../domain/reader_activity.dart';
import '../providers/activity_providers.dart';

/// The last seven days, today included, oldest first.
List<DateTime> reportWeek(DateTime now) =>
    [for (var back = 6; back >= 0; back--) DateTime(now.year, now.month, now.day - back)];

/// Articles by id, for the report (comma-separated ids as the key).
final _reportArticlesProvider =
    FutureProvider.autoDispose.family<Map<String, Article>, String>((ref, key) async {
  final ids = key.isEmpty ? const <String>[] : key.split(',');
  if (ids.isEmpty) return const {};
  final articles = (await ref.watch(encyclopediaRepositoryProvider).getArticlesByIds(ids)).getOrThrow();
  return {for (final a in articles) a.id: a};
});

/// What each reader on this device did this week, for parents (behind the
/// parental gate). Everything comes from the device; nothing is sent.
class FamilyReportPage extends ConsumerWidget {
  const FamilyReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final week = reportWeek(now);
    final from = dateKey(week.first);
    final readers = ref.watch(profilesProvider).profiles;
    final activity = ref.watch(activityProvider);
    final ids = <String>{
      for (final r in readers) ...(activity[r.id] ?? ReaderActivity.empty).finishedSince(from),
    }.toList()
      ..sort();
    final articles = ref.watch(_reportArticlesProvider(ids.join(','))).value ?? const {};
    final paths = ref.watch(pathsProvider).value ?? const <LearningPath>[];
    final locale = Localizations.localeOf(context).toString();
    final range = '${DateFormat.MMMd(locale).format(week.first)} – ${DateFormat.MMMd(locale).format(week.last)}';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(range, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.reportIntro,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final reader in readers)
            _ReaderWeek(
              reader: reader,
              activity: activity[reader.id] ?? ReaderActivity.empty,
              week: week,
              from: from,
              articles: articles,
              paths: paths,
              now: now,
            ),
        ],
      ),
    );
  }
}

class _ReaderWeek extends StatefulWidget {
  const _ReaderWeek({
    required this.reader,
    required this.activity,
    required this.week,
    required this.from,
    required this.articles,
    required this.paths,
    required this.now,
  });

  final ReaderProfile reader;
  final ReaderActivity activity;
  final List<DateTime> week;
  final String from;
  final Map<String, Article> articles;
  final List<LearningPath> paths;
  final DateTime now;

  @override
  State<_ReaderWeek> createState() => _ReaderWeekState();
}

class _ReaderWeekState extends State<_ReaderWeek> {
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = profileName(context, widget.reader);
    final a = widget.activity;
    final activeDays = [for (final d in widget.week) a.days.contains(dateKey(d))];
    final read = a.finishedSince(widget.from);
    final quizzes = a.quizzesSince(widget.from);
    final streak = Streak.from(a.days, widget.now);
    final inProgress = [
      for (final p in widget.paths)
        if (p.progressFor(a.finished) case final pr when pr.started && !pr.complete) (p, pr),
    ];
    // A question to talk about, from the latest article with a key fact.
    final talk = [
      for (final id in read)
        if (widget.articles[id] case final art? when art.keyFacts.isNotEmpty) art,
    ].firstOrNull;
    final locale = Localizations.localeOf(context).toString();

    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProfileAvatar(avatar: widget.reader.avatar),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
                if (streak.days > 0)
                  Chip(
                    avatar: const Icon(Icons.local_fire_department, color: Color(0xFFE8590C), size: 18),
                    label: Text(l10n.streakDays(streak.days)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.reportActiveDays(activeDays.where((d) => d).length), style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final (i, day) in widget.week.indexed)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeDays[i] ? scheme.primary : scheme.surfaceContainerHighest,
                          ),
                          child: activeDays[i]
                              ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(DateFormat.E(locale).format(day), style: theme.textTheme.labelSmall),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (read.isEmpty && quizzes == 0)
              Text(l10n.reportNothingYet(name), style: theme.textTheme.bodyMedium)
            else ...[
              Text(l10n.reportArticlesRead(read.length), style: theme.textTheme.labelLarge),
              for (final id in read.take(5))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• ${widget.articles[id]?.title ?? '…'}', style: theme.textTheme.bodyMedium),
                ),
              if (read.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(l10n.reportAndMore(read.length - 5), style: theme.textTheme.bodySmall),
                ),
              if (quizzes > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.reportQuizzes(quizzes), style: theme.textTheme.labelLarge),
              ],
            ],
            for (final (p, pr) in inProgress) ...[
              const SizedBox(height: 10),
              Text(p.title, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: pr.fraction,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.pathProgress(pr.doneCount, pr.total), style: theme.textTheme.bodySmall),
                ],
              ),
            ],
            if (talk != null) ...[
              const Divider(height: 28),
              Row(
                children: [
                  Icon(Icons.forum_outlined, size: 18, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(l10n.reportTalkTitle, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.reportTalkQuestion(name, talk.keyFacts.first.label, talk.title),
                style: theme.textTheme.bodyLarge,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: _showAnswer
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.reportTalkAnswer(talk.keyFacts.first.value),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      )
                    : TextButton(
                        onPressed: () => setState(() => _showAnswer = true),
                        child: Text(l10n.reportShowAnswer),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
