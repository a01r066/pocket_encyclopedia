import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/locale/content_language.dart';
import 'package:pocket_encyclopedia/core/routing/app_router.dart';
import 'package:pocket_encyclopedia/core/speech/speech_service.dart';
import 'package:pocket_encyclopedia/core/theme/app_theme.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../features/v2/stage_a_test.dart' show exploreFirestore;
import '../helpers/fixtures.dart';
import '../helpers/premium_fakes.dart';

/// Main reader pages, checked with large text (200 %), in both languages,
/// on a small phone and a wide browser: nothing overflows, every tap target
/// is big enough and has a label, and text has enough contrast.
/// (`docs/release-checklist.md`; keyboard and screen-reader checks stay manual.)
const routes = [
  '/discover',
  '/explore',
  '/explore/category/earth',
  '/search',
  '/saved',
  '/profile',
  '/settings/reading',
  '/article/volcano',
  '/collections',
  '/timeline',
  '/map',
  '/connections/volcano',
];

void main() {
  late GoRouter router;

  Future<void> pumpApp(WidgetTester tester, {required Size size, required String lang, double textScale = 1, ThemeData? theme}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = await exploreFirestore();
    final prefs = await testPrefs();
    await prefs.setUiLanguage(lang);
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        firestoreProvider.overrideWithValue(db),
        prefsProvider.overrideWithValue(prefs),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
        speechServiceProvider.overrideWithValue(FakeSpeechService()),
      ],
      child: Consumer(builder: (context, ref, _) {
        router = ref.watch(routerProvider);
        final language = ref.watch(appLanguageProvider);
        return MaterialApp.router(
          theme: theme ?? AppTheme.light(),
          routerConfig: router,
          locale: language == null ? null : Locale(language),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        );
      }),
    ));
    await tester.pumpAndSettle();
  }

  /// [touch]: 48 dp targets (Android); otherwise 44 pt (iOS, tablets and
  /// browsers with the sidebar).
  Future<void> visitAll(WidgetTester tester, {bool contrast = false, bool touch = true}) async {
    final handle = tester.ensureSemantics();
    for (final route in routes) {
      router.go(route);
      await tester.pumpAndSettle();
      final error = tester.takeException();
      expect(error, isNull, reason: '$route: $error');
      await expectLater(tester, meetsGuideline(touch ? androidTapTargetGuideline : iOSTapTargetGuideline), reason: route);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: route);
      if (contrast) await expectLater(tester, meetsGuideline(textContrastGuideline), reason: route);
    }
    handle.dispose();
  }

  for (final lang in ['en', 'vi']) {
    testWidgets('small phone, 200 % text, $lang', (tester) async {
      await pumpApp(tester, size: const Size(360, 740), lang: lang, textScale: 2);
      await visitAll(tester);
    });
  }

  testWidgets('phone, normal text: tap targets, labels and contrast', (tester) async {
    await pumpApp(tester, size: const Size(390, 844), lang: 'en');
    await visitAll(tester, contrast: true);
  });

  testWidgets('sepia and dark themes keep text contrast', (tester) async {
    for (final theme in [AppTheme.sepia(), AppTheme.dark()]) {
      await pumpApp(tester, size: const Size(390, 844), lang: 'en', theme: theme);
      await visitAll(tester, contrast: true);
    }
  });

  testWidgets('wide browser, 150 % text', (tester) async {
    await pumpApp(tester, size: const Size(1400, 1000), lang: 'en', textScale: 1.5);
    await visitAll(tester, touch: false);
  });
}
