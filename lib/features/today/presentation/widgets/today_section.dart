import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/providers/reading_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../domain/entities/daily_pick.dart';
import '../providers/today_providers.dart';

/// A short, finite set of daily picks at the top of Explore.
class TodaySection extends ConsumerWidget {
  const TodaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final layout = ref.watch(todayLayoutProvider);
    final pickAsync = ref.watch(dailyPickProvider);
    final pick = pickAsync.value;
    final lastRead = ref.watch(lastReadProvider);

    final everythingOff = TodayCard.values.every((c) => !layout.isVisible(c));
    if (everythingOff) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.wb_sunny_outlined),
          label: Text(l10n.todayShowPicks),
          onPressed: () {
            final notifier = ref.read(todayLayoutProvider.notifier);
            for (final c in TodayCard.values) {
              notifier.restore(c);
            }
          },
        ),
      );
    }

    final cards = <Widget>[
      if (layout.isVisible(TodayCard.curiosity) && pick != null)
        _CuriosityCard(pick: pick),
      if (layout.isVisible(TodayCard.question) && pick?.question != null)
        _QuestionCard(key: ValueKey(pick!.dateKey), daily: pick.question!),
      if (layout.isVisible(TodayCard.continueReading) &&
          lastRead != null &&
          lastRead.id != pick?.article.id)
        _ContinueCard(lastRead: lastRead),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.todayTitle, style: theme.textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        if (pickAsync.isLoading && pick == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (pickAsync.hasError && pick == null)
          Row(
            children: [
              Expanded(
                child: Text(l10n.errorGeneric,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ),
              TextButton(
                onPressed: () => ref.invalidate(dailyPickProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          card,
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.todayAllDone,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: () => _showCustomise(context),
              child: Text(l10n.todayCustomise),
            ),
          ],
        ),
      ],
    );
  }

  void _showCustomise(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const _CustomiseSheet(),
      );
}

String _cardLabel(TodayCard card, AppLocalizations l10n) => switch (card) {
      TodayCard.curiosity => l10n.todayCuriosity,
      TodayCard.question => l10n.todayQuestion,
      TodayCard.continueReading => l10n.todayContinue,
    };

IconData _cardIcon(TodayCard card) => switch (card) {
      TodayCard.curiosity => Icons.auto_awesome_outlined,
      TodayCard.question => Icons.help_outline,
      TodayCard.continueReading => Icons.history,
    };

/// Common frame: label row with a hide menu, then the card body.
class _CardShell extends ConsumerWidget {
  const _CardShell({
    required this.card,
    required this.accent,
    required this.child,
    this.onTap,
  });

  final TodayCard card;
  final Color accent;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: Color.alphaBlend(accent.withValues(alpha: 0.08), theme.colorScheme.surface),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_cardIcon(card), size: 18, color: accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _cardLabel(card, l10n),
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: accent, fontWeight: FontWeight.w700),
                    ),
                  ),
                  PopupMenuButton<_MenuAction>(
                    tooltip: l10n.todayCardOptions,
                    icon: const Icon(Icons.more_horiz),
                    onSelected: (action) => _onMenu(context, ref, action),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _MenuAction.hideToday,
                        child: Text(l10n.todayHideForToday),
                      ),
                      PopupMenuItem(
                        value: _MenuAction.disable,
                        child: Text(l10n.todayDontShow),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onMenu(BuildContext context, WidgetRef ref, _MenuAction action) {
    final l10n = context.l10n;
    final notifier = ref.read(todayLayoutProvider.notifier);
    switch (action) {
      case _MenuAction.hideToday:
        notifier.hideForToday(card);
      case _MenuAction.disable:
        notifier.disable(card);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(action == _MenuAction.hideToday
            ? l10n.todayHiddenSnack
            : l10n.todayDisabledSnack),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => notifier.restore(card),
        ),
      ));
  }
}

enum _MenuAction { hideToday, disable }

class _CuriosityCard extends ConsumerWidget {
  const _CuriosityCard({required this.pick});

  final DailyPick pick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final article = pick.article;
    final visual = CategoryVisual.of(
      ref.watch(categoryProvider(article.categoryId)),
      theme.colorScheme,
    );
    return _CardShell(
      card: TodayCard.curiosity,
      accent: visual.color,
      onTap: () => context.push(Routes.article(article.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(article.title, style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  context.l10n.todayDidYouKnow,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(pick.hook, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: visual.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(visual.icon, color: visual.color, size: 32),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatefulWidget {
  const _QuestionCard({super.key, required this.daily});

  final DailyQuestion daily;

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final q = widget.daily.question;
    final answered = _selected != null;

    return _CardShell(
      card: TodayCard.question,
      accent: scheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.prompt, style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          for (final (i, option) in q.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _MiniOption(
                text: option,
                state: !answered
                    ? null
                    : q.isCorrect(i)
                        ? true
                        : (_selected == i ? false : null),
                onTap: answered ? null : () => setState(() => _selected = i),
              ),
            ),
          if (answered) ...[
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              child: Text(
                q.isCorrect(_selected!) ? l10n.quizCorrect : l10n.quizIncorrect,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: q.isCorrect(_selected!) ? scheme.primary : scheme.error,
                ),
              ),
            ),
            if (q.explanation.isNotEmpty)
              Text(q.explanation, style: theme.textTheme.bodyMedium),
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => context.push(Routes.quiz(widget.daily.quizId)),
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: Text(l10n.todayPlayQuiz),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact answer row. [state]: null = neutral, true = correct, false = wrong.
class _MiniOption extends StatelessWidget {
  const _MiniOption({required this.text, required this.state, this.onTap});

  final String text;
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (state) {
      true => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.check_circle),
      false => (scheme.errorContainer, scheme.onErrorContainer, Icons.cancel),
      null => (scheme.surfaceContainerHigh, scheme.onSurface, null),
    };
    return Semantics(
      button: onTap != null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(text, style: TextStyle(color: fg))),
                if (icon != null) Icon(icon, color: fg, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.lastRead});

  final LastRead lastRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final visual = CategoryVisual.of(
      ref.watch(categoryProvider(lastRead.categoryId)),
      theme.colorScheme,
    );
    return _CardShell(
      card: TodayCard.continueReading,
      accent: visual.color,
      onTap: () => context.push(Routes.article(lastRead.id)),
      child: Row(
        children: [
          Expanded(
            child: Text(lastRead.title, style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          Icon(Icons.arrow_forward, color: visual.color),
        ],
      ),
    );
  }
}

class _CustomiseSheet extends ConsumerWidget {
  const _CustomiseSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final layout = ref.watch(todayLayoutProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.todayCustomiseTitle,
                style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final card in TodayCard.values)
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              secondary: Icon(_cardIcon(card)),
              title: Text(_cardLabel(card, l10n)),
              value: layout.isEnabled(card),
              onChanged: (on) =>
                  ref.read(todayLayoutProvider.notifier).setEnabled(card, on),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
