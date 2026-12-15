part of '../article_page.dart';

/// Kind of article ("Person", "Place" …) as a small outlined label.
class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});
  final ContentType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(Radii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(contentTypeIcon(type), size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(contentTypeLabel(context.l10n, type), style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

/// The article isn't written in the reader's language yet; the English
/// version is shown instead (never a silent mix of languages).
class _MissingLanguageNote extends StatelessWidget {
  const _MissingLanguageNote({required this.language});
  final String language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(Radii.input),
      ),
      child: Row(
        children: [
          Icon(Icons.translate, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: Space.md),
          Expanded(
            child: Text(
              language == 'vi' ? l10n.articleNotInVietnamese : l10n.articleNotInLanguage,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// The licence credit for the text and pictures, e.g. "Text © 2026 …".
/// Tapping it opens About, where every content source is listed.
class _CreditLine extends StatelessWidget {
  const _CreditLine({required this.credit});

  final String credit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: context.l10n.articleCreditSemantics(credit),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.push(Routes.about),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.copyright, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(credit, style: theme.textTheme.bodySmall?.copyWith(color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final reviewed = article.reviewedAt;
    final color = reviewed != null ? theme.colorScheme.primary : theme.colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(reviewed != null ? Icons.verified_outlined : Icons.pending_outlined, size: 16, color: color),
        const SizedBox(width: 4),
        // Flexible: wraps instead of overflowing with large text.
        Flexible(
          child: Text(
            reviewed != null ? l10n.articleReviewedOn(reviewed) : l10n.articleNotReviewed,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// "About 2560 BCE · Giza, Egypt", each opening the Timeline or Map there.
class _WhenWhere extends StatelessWidget {
  const _WhenWhere({required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final when = article.when?.display(bce: l10n.timelineBce);
    final place = article.place;
    final where = place == null ? null : (place.label ?? l10n.articleSeeOnMap);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (when != null)
          ActionChip(
            avatar: const Icon(Icons.timeline, size: 18),
            label: Text(when),
            tooltip: l10n.articleSeeOnTimeline,
            onPressed: () => context.push(Routes.timelineAt(article.id)),
          ),
        if (where != null)
          ActionChip(
            avatar: const Icon(Icons.place_outlined, size: 18),
            label: Text(where),
            tooltip: l10n.articleSeeOnMap,
            onPressed: () => context.push(Routes.mapAt(article.id)),
          ),
      ],
    );
  }
}
