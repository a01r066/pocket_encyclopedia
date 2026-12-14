import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_links.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/parental_gate.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/simple_markdown.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/profile_sections.dart';

/// Text of [LegalPage] in the content language, English when missing.
final legalTextProvider = FutureProvider.autoDispose.family<String, LegalPage>((ref, page) async {
  final lang = ref.watch(contentLanguageProvider);
  try {
    return await rootBundle.loadString('assets/legal/$lang/${page.asset}');
  } catch (_) {
    return rootBundle.loadString('assets/legal/en/${page.asset}');
  }
});

/// `/legal/<page>`: an editorial or legal page shipped with the app, so it
/// reads offline. Privacy and terms also link to the full published policy
/// when one is configured (behind the parental gate: it leaves the app).
class LegalDocumentPage extends ConsumerWidget {
  const LegalDocumentPage({super.key, required this.page});

  final LegalPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = ref.watch(legalTextProvider(page));
    final fullUrl = switch (page) {
      LegalPage.privacy => AppLinks.privacyPolicy,
      LegalPage.terms => AppLinks.termsOfUse,
      _ => '',
    };
    return Scaffold(
      appBar: AppBar(title: Text(page.title(l10n))),
      body: AsyncValueView(
        value: text,
        data: (markdown) => ListView(
          padding: const EdgeInsets.symmetric(vertical: Space.xl),
          children: [
            PageBody(
              maxWidth: Layout.readingColumn,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SimpleMarkdown(markdown),
                  if (fullUrl.isNotEmpty) ...[
                    const SizedBox(height: Space.lg),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: Text(l10n.legalReadFull),
                      onPressed: () async {
                        if (await showParentalGate(context)) await AppLinks.open(fullUrl);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
