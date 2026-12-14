import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/appearance.dart';
import '../../../../l10n/l10n.dart';
import '../providers/bilingual_providers.dart';

/// Theme, article text size and picture dimming, all applied live.
Future<void> showAppearanceSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _AppearanceSheet(),
    );

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.appearanceTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            const AppearanceControls(),
            const BilingualSwitch(),
          ],
        ),
      ),
    );
  }
}

/// Theme, article text size (with a live sample) and picture dimming. Used
/// by the article's Aa sheet and Settings → Appearance.
class AppearanceControls extends ConsumerWidget {
  const AppearanceControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final appearance = ref.watch(appearanceProvider);
    final notifier = ref.read(appearanceProvider.notifier);
    final sizeLabels = [
      l10n.textSizeSmaller,
      l10n.textSizeDefault,
      l10n.textSizeLarge,
      l10n.textSizeLarger,
      l10n.textSizeLargest,
    ];
    final mq = MediaQuery.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.appearanceTheme, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<AppearanceTheme>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: AppearanceTheme.system,
              label: Text(l10n.themeSystem, maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: AppearanceTheme.light,
              label: Text(l10n.themeLight, maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: AppearanceTheme.sepia,
              label: Text(l10n.themeSepia, maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: AppearanceTheme.dark,
              label: Text(l10n.themeDark, maxLines: 1, softWrap: false),
            ),
          ],
          selected: {appearance.theme},
          onSelectionChanged: (s) => notifier.setTheme(s.first),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.appearanceTextSize,
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              sizeLabels[appearance.textSize],
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.text_decrease, size: 20),
            Expanded(
              child: Slider(
                value: appearance.textSize.toDouble(),
                min: 0,
                max: (Appearance.textScales.length - 1).toDouble(),
                divisions: Appearance.textScales.length - 1,
                label: sizeLabels[appearance.textSize],
                semanticFormatterCallback: (v) => sizeLabels[v.round()],
                onChanged: (v) => notifier.setTextSize(v.round()),
              ),
            ),
            const Icon(Icons.text_increase, size: 20),
          ],
        ),
        // Live sample at the chosen size, on top of the phone's own scaling.
        MediaQuery(
          data: mq.copyWith(
            textScaler: MultipliedTextScaler(
              mq.textScaler,
              appearance.textScale,
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l10n.appearanceSample,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.appearanceDimImages),
          value: appearance.dimImages,
          onChanged: notifier.setDimImages,
        ),
      ],
    );
  }
}

/// Side-by-side reading in the other language.
class BilingualSwitch extends ConsumerWidget {
  const BilingualSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.bilingualTitle),
      subtitle: Text(ref.watch(secondLanguageProvider) == 'en'
          ? l10n.bilingualShowEnglish
          : l10n.bilingualShowVietnamese),
      value: ref.watch(bilingualProvider),
      onChanged: ref.read(bilingualProvider.notifier).set,
    );
  }
}
