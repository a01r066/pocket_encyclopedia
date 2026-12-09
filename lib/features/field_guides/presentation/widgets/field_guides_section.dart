import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../providers/field_guides_providers.dart';
import 'guide_widgets.dart';

/// "Field guides" row on Explore. Hidden until there are guides to show,
/// and when they can't load (the rest of Explore shows the error).
class FieldGuidesSection extends ConsumerWidget {
  const FieldGuidesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(fieldGuidesProvider).value ?? const [];
    if (guides.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.guidesTitle, style: theme.textTheme.titleLarge)),
            TextButton(
              onPressed: () => context.push(Routes.fieldGuides),
              child: Text(l10n.guidesSeeAll),
            ),
          ],
        ),
        Text(
          l10n.guidesSubtitle,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: guides.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => GuideCard(guide: guides[i]),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
