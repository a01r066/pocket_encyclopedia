import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/locale/content_language.dart';
import 'package:pocket_encyclopedia/core/routing/app_router.dart';
import 'package:pocket_encyclopedia/core/theme/app_palette.dart';
import 'package:pocket_encyclopedia/core/theme/app_theme.dart';
import 'package:pocket_encyclopedia/core/widgets/simple_markdown.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/explore/domain/explore_models.dart';
import 'package:pocket_encyclopedia/features/explore/presentation/providers/explore_providers.dart';
import 'package:pocket_encyclopedia/features/profile/domain/profile_sections.dart';
import 'package:pocket_encyclopedia/features/profile/presentation/pages/legal_page.dart';
import 'package:pocket_encyclopedia/features/profile/presentation/pages/settings_pages.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

Future<FakeFirebaseFirestore> exploreFirestore() async {
  final db = await seededFirestore();
  await db.doc('config/explore').set({
    'featuredId': 'volcano',
    'editorsPickIds': ['lava-lamp', 'missing', 'draft-one', 'plate'],
  });
  await db.doc('articles/volcano').update({'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 1))});
  await db.doc('articles/plate').update({'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 8))});
  await db.doc('articles/lava-lamp').update({'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1))});
  await db.doc('stats/trending').set({'articleIds': ['plate', 'volcano']});
  return db;
}

void main() {
  group('explore data', () {
    test('config parsing ignores junk; section wires are stable URLs', () {
      final c = ExploreConfig.fromJson({'featuredId': '', 'editorsPickIds': ['a', 3, '', 'b']});
      expect(c.featuredId, isNull);
      expect(c.editorsPickIds, ['a', 'b']);
      expect(ExploreConfig.fromJson(null).editorsPickIds, isEmpty);
      expect(ExploreSection.fromWire('editors-picks'), ExploreSection.editorsPicks);
      expect(ExploreSection.fromWire('recently-updated'), ExploreSection.recentlyUpdated);
      expect(ExploreSection.fromWire('nope'), isNull);
    });

    test('sections keep the chosen order and skip missing or unpublished articles', () async {
      final db = await exploreFirestore();
      final c = ProviderContainer(overrides: [firestoreProvider.overrideWithValue(db)], retry: (_, _) => null);
      addTearDown(c.dispose);
      Future<List<String>> ids(ExploreSection s) async =>
          [for (final a in await c.read(exploreSectionProvider(s).future)) a.id];
      expect(await ids(ExploreSection.editorsPicks), ['lava-lamp', 'plate']);
      expect(await ids(ExploreSection.featured), ['volcano']);
      expect(await ids(ExploreSection.trending), ['plate', 'volcano']);
      expect(await ids(ExploreSection.recentlyUpdated), ['plate', 'volcano', 'lava-lamp']);
      expect((await c.read(featuredArticleProvider.future))?.title, 'Volcanoes');
    });
  });

  group('navigation', () {
    Future<void> pumpApp(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await exploreFirestore();
      final prefs = await testPrefs();
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [
          firestoreProvider.overrideWithValue(db),
          prefsProvider.overrideWithValue(prefs),
          ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: ref.watch(routerProvider),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('phones get five bottom tabs and open on Discover with the featured article', (tester) async {
      await pumpApp(tester, const Size(400, 860));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      for (final label in ['Discover', 'Explore', 'Search', 'Saved', 'Profile']) {
        expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)), findsOneWidget);
      }
      expect(find.text('Featured'), findsOneWidget);
      expect(find.text('Volcanoes'), findsWidgets);

      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Browse subjects'), findsOneWidget);
      expect(find.text('Earth'), findsWidgets);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Keep reading in step'), findsOneWidget);
      expect(find.text('How we write articles'), findsOneWidget);
    });

    testWidgets('wide browsers get a labelled sidebar and editors\' picks on Explore', (tester) async {
      await pumpApp(tester, const Size(1400, 2400));
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Explore')));
      await tester.pumpAndSettle();
      expect(find.text("Editors' picks"), findsOneWidget);
      expect(find.text('Trending this week'), findsOneWidget);
      expect(find.text('Recently updated'), findsOneWidget);
    });
  });

  testWidgets('Material widgets have Vietnamese strings (material_ui delegates)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(appBar: AppBar(title: const Text('x')), body: const BackButton()),
    ));
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(BackButton));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Quay lại');
  });

  group('settings', () {
    testWidgets('choosing Vietnamese switches the app and its content language', (tester) async {
      final prefs = await testPrefs();
      tester.view.physicalSize = const Size(500, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late WidgetRef captured;
      await tester.pumpWidget(ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: Consumer(builder: (context, ref, _) {
          captured = ref;
          final lang = ref.watch(appLanguageProvider);
          return MaterialApp(
            locale: lang == null ? null : Locale(lang),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsSectionPage(section: SettingsSection.language),
          );
        }),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Language'), findsOneWidget);
      await tester.tap(find.text('Tiếng Việt'));
      await tester.pumpAndSettle();
      expect(find.text('Ngôn ngữ'), findsOneWidget);
      expect(captured.read(contentLanguageProvider), 'vi');
      expect(prefs.uiLanguage, 'vi');

      await tester.tap(find.text('Ngôn ngữ của thiết bị'));
      await tester.pumpAndSettle();
      expect(prefs.uiLanguage, isNull);
    });

    testWidgets('privacy explains what stays on the device; delete only when signed in', (tester) async {
      final prefs = await testPrefs();
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> pump(AppUser? user) async {
        await tester.pumpWidget(testApp(
          const SettingsSectionPage(section: SettingsSection.privacy),
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            currentUserProvider.overrideWithValue(user),
          ],
        ));
        await tester.pumpAndSettle();
      }

      await pump(null);
      expect(find.text('On this device'), findsOneWidget);
      expect(find.text('Delete account'), findsNothing);
      await pump(const AppUser(uid: 'u1', email: 'parent@example.com'));
      expect(find.text('Delete account'), findsOneWidget);
    });
  });

  group('pages and tokens', () {
    testWidgets('every editorial page exists in both languages and renders', (tester) async {
      for (final lang in ['en', 'vi']) {
        for (final page in LegalPage.values) {
          final text = await rootBundle.loadString('assets/legal/$lang/${page.asset}');
          expect(text.trimLeft(), startsWith('# '), reason: '$lang/${page.asset}');
        }
      }
      await tester.pumpWidget(testApp(const LegalDocumentPage(page: LegalPage.editorialPolicy)));
      await tester.pumpAndSettle();
      expect(find.text('How we write articles'), findsWidgets);
      expect(find.text('Review before publishing'), findsOneWidget);
    });

    testWidgets('markdown subset: headings, bullets and bold, nothing else', (tester) async {
      await tester.pumpWidget(testApp(const Scaffold(
        body: SimpleMarkdown('# Title\n\nOne **bold** word.\n\n- first\n- second\n<script>x</script>'),
      )));
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('first'), findsOneWidget);
      expect(find.textContaining('<script>x</script>', findRichText: true), findsOneWidget,
          reason: 'shown as plain text, never interpreted');
      var bold = false;
      for (final r in tester.widgetList<RichText>(find.byType(RichText))) {
        r.text.visitChildren((span) {
          if (span is TextSpan && span.text == 'bold' && span.style?.fontWeight == FontWeight.w700) bold = true;
          return true;
        });
      }
      expect(bold, isTrue);
    });

    test('themes carry the palette and the blueprint colours', () {
      final light = AppTheme.light();
      expect(light.colorScheme.primary, const Color(0xFF315C73));
      expect(light.colorScheme.surface, const Color(0xFFF8F7F3));
      expect(light.extension<AppPalette>()?.gold, const Color(0xFFC59A59));
      expect(AppTheme.dark().extension<AppPalette>(), AppPalette.dark);
      expect(AppTheme.sepia().extension<AppPalette>(), isNotNull);
      expect(light.textTheme.headlineMedium?.fontFamily, 'SourceSerif4');
    });
  });
}
