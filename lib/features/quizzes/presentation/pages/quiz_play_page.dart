import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quiz_providers.dart';
import '../providers/quiz_session_state.dart';

class QuizPlayPage extends ConsumerWidget {
  const QuizPlayPage({super.key, required this.quizId});

  final String quizId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quiz = ref.watch(quizProvider(quizId));
    return Scaffold(
      appBar: AppBar(title: Text(quiz.value?.title ?? '')),
      body: AsyncValueView(
        value: quiz,
        onRetry: () => ref.invalidate(quizProvider(quizId)),
        data: (q) => QuizSessionView(quiz: q),
      ),
    );
  }
}

class QuizSessionView extends ConsumerWidget {
  const QuizSessionView({super.key, required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quizSessionProvider(quiz));
    final notifier = ref.read(quizSessionProvider(quiz).notifier);
    // A finished quiz counts towards the reader's day (streaks).
    ref.listen(quizSessionProvider(quiz).select((s) => s.finished), (was, now) {
      if (now && was != true) ref.read(activityProvider.notifier).recordActivity();
    });
    if (state.finished) {
      return _ResultView(state: state, onRestart: notifier.restart);
    }

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final question = state.current;
    final progress = (state.index + (state.isAnswered ? 1 : 0)) / state.total;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                Text(
                  l10n.quizProgress(state.index + 1, state.total),
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: progress, minHeight: 6),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(question.prompt,
                      style: theme.textTheme.headlineSmall),
                ),
                const SizedBox(height: 20),
                for (final (i, option) in question.options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      text: option,
                      status: _statusFor(state, question, i),
                      onTap: state.isAnswered ? null : () => notifier.answer(i),
                    ),
                  ),
                if (state.isAnswered)
                  _Feedback(
                    correct: question.isCorrect(state.selected!),
                    question: question,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: state.isAnswered ? notifier.next : null,
                child: Text(state.isLast ? l10n.quizFinish : l10n.quizNext),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _OptionStatus _statusFor(QuizSessionState s, QuizQuestion q, int i) {
    if (!s.isAnswered) return _OptionStatus.idle;
    if (q.isCorrect(i)) return _OptionStatus.correct;
    if (s.selected == i) return _OptionStatus.wrong;
    return _OptionStatus.dimmed;
  }
}

enum _OptionStatus { idle, correct, wrong, dimmed }

/// Hand-rolled tile rather than a button: full-width, multi-line, and no
/// M3 minimum-size surprises.
class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.text, required this.status, this.onTap});

  final String text;
  final _OptionStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (status) {
      _OptionStatus.idle => (scheme.surfaceContainerHigh, scheme.onSurface, null),
      _OptionStatus.correct => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.check_circle,
        ),
      _OptionStatus.wrong => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.cancel,
        ),
      _OptionStatus.dimmed => (
          scheme.surfaceContainerLow,
          scheme.onSurface.withValues(alpha: 0.5),
          null,
        ),
    };
    return Semantics(
      button: onTap != null,
      selected: status == _OptionStatus.wrong || status == _OptionStatus.correct,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: fg, height: 1.3),
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 12),
                  Icon(icon, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.question});

  final bool correct;
  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              correct ? l10n.quizCorrect : l10n.quizIncorrect,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: correct ? theme.colorScheme.primary : theme.colorScheme.error,
              ),
            ),
            if (question.explanation.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(question.explanation, style: theme.textTheme.bodyLarge),
            ],
            if (question.articleId case final id?)
              TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => context.push(Routes.article(id)),
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(l10n.quizReadMore),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.state, required this.onRestart});

  final QuizSessionState state;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final perfect = state.score == state.total;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              perfect ? Icons.emoji_events : Icons.star_rounded,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.quizScore(state.score, state.total),
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              perfect ? l10n.quizPerfect : l10n.quizKeepGoing,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 240,
              child: FilledButton(
                onPressed: onRestart,
                child: Text(l10n.quizTryAgain),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 240,
              child: OutlinedButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.quizzes),
                child: Text(l10n.quizBackToList),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
