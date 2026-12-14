import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/content_source.dart';
import '../providers/about_providers.dart';

/// Credits for everyone whose text and pictures appear in the app, as each
/// content licence requires, plus the open-source licences.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sources = ref.watch(contentSourcesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          // A calm column on wide screens.
          _side(context), 8, _side(context), 32,
        ),
        children: [
          const SizedBox(height: 8),
          Center(child: AppLogo(height: 72, semanticLabel: l10n.appTitle)),
          const SizedBox(height: 12),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aboutTagline,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          Text(l10n.aboutContentCredits, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          AsyncValueView<List<ContentSource>>(
            value: sources,
            onRetry: () => ref.invalidate(contentSourcesProvider),
            data: (list) => list.isEmpty
                ? Text(l10n.aboutNoSources, style: theme.textTheme.bodyMedium)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final s in list) _SourceCard(source: s)],
                  ),
          ),
          const SizedBox(height: 28),
          Text(l10n.aboutSoftware, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.aboutLicences),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
            ),
          ),
        ],
      ),
    );
  }
}

double _side(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width > Layout.formColumn + 40 ? (width - Layout.formColumn) / 2 : 20;
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});

  final ContentSource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final host = source.url == null ? null : Uri.tryParse(source.url!)?.host;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(source.name, style: theme.textTheme.titleSmall),
            if (source.creditLine.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(source.creditLine, style: theme.textTheme.bodyMedium),
            ],
            // Text, not a link: external links in a kids' app must sit behind
            // a parental gate (App Store Kids / Google Families).
            if (host != null && host.isNotEmpty) ...[
              const SizedBox(height: 4),
              SelectableText(host, style: muted),
            ],
          ],
        ),
      ),
    );
  }
}
