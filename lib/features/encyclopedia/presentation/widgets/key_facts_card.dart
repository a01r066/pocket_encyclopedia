import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';

class KeyFactsCard extends StatelessWidget {
  const KeyFactsCard({super.key, required this.facts, required this.accent, this.onShare});

  final List<KeyFact> facts;
  final Color accent;

  /// Opens the fact cards to share; no button when null.
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.articleKeyFacts,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (onShare != null)
                IconButton(
                  tooltip: context.l10n.shareTitle,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.ios_share, color: accent, size: 20),
                  onPressed: onShare,
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, fact) in facts.indexed) ...[
            if (i > 0) Divider(color: accent.withValues(alpha: 0.2), height: 20),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fact.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fact.value,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
