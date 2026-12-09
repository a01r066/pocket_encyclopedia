import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_encyclopedia/core/riverpod/cache_for.dart';
import 'package:pocket_encyclopedia/core/speech/speech_service.dart';
import 'package:pocket_encyclopedia/core/theme/app_theme.dart';
import 'package:pocket_encyclopedia/core/theme/appearance.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/repositories/encyclopedia_repository.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/encyclopedia_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/surprise_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/glossary_text.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

class _MockRepo extends Mock implements EncyclopediaRepository {}

Article _a(String id) =>
    Article(id: id, title: id, categoryId: 'earth', summary: '');

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  group('speech chunks', () {
    test('short text is one chunk at offset 0', () {
      expect(FlutterTtsSpeechService.chunks('Hello there.').toList(), [
        ('Hello there.', 0),
      ]);
      expect(FlutterTtsSpeechService.chunks('   ').toList(), isEmpty);
    });

    test('long text splits at sentence ends and offsets map back exactly', () {
      final sentence = '${'word ' * 60}end. ';
      final text = sentence * 12;
      final chunks = FlutterTtsSpeechService.chunks(text).toList();
      expect(chunks.length, greaterThan(1));
      for (final (chunk, offset) in chunks) {
        expect(
          chunk.length,
          lessThanOrEqualTo(FlutterTtsSpeechService.maxChunk),
        );
        expect(text.substring(offset, offset + chunk.length), chunk);
      }
      expect(chunks.map((c) => c.$1).join(), text);
    });
  });

  group('applyHighlight', () {
    const term = GlossaryTerm(term: 'magma', definition: 'x');
    final segments = splitByGlossary('Hot magma rises.', [term]);

    test('splits a plain segment around the highlight', () {
      final out = applyHighlight(segments, const TextRange(start: 0, end: 3));
      expect(out.map((s) => (s.text, s.highlighted)), [
        ('Hot', true),
        (' ', false),
        ('magma', false),
        (' rises.', false),
      ]);
    });

    test('a highlighted glossary word keeps its term', () {
      final out = applyHighlight(segments, const TextRange(start: 4, end: 9));
      final hit = out.singleWhere((s) => s.highlighted);
      expect(hit.text, 'magma');
      expect(hit.term, term);
    });

    test('no highlight leaves segments as they are', () {
      expect(
        applyHighlight(segments, null).every((s) => !s.highlighted),
        isTrue,
      );
      expect(
        applyHighlight(segments, null).map((s) => s.text).join(),
        'Hot magma rises.',
      );
    });
  });

  group('Surprise me', () {
    late _MockRepo repo;
    late ProviderContainer container;

    setUp(() {
      repo = _MockRepo();
      container = ProviderContainer.test(
        overrides: [
          encyclopediaRepositoryProvider.overrideWithValue(repo),
          randomProvider.overrideWithValue(Random(1)),
        ],
      );
    });

    test('never picks the current article and avoids recent picks', () async {
      when(() => repo.getPublishedArticles()).thenAnswer(
        (_) async => Right([
          for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g']) _a(id),
        ]),
      );
      final surprise = container.read(surpriseMeProvider);
      final picks = <String>[];
      for (var i = 0; i < 5; i++) {
        picks.add((await surprise.pick(currentId: 'a'))!);
      }
      expect(picks, isNot(contains('a')));
      expect(picks.toSet().length, 5, reason: 'no repeats among the last five');
      verify(() => repo.getPublishedArticles()).called(1);
    });

    test('returns null when there is nothing else to show', () async {
      when(() => repo.getPublishedArticles())
          .thenAnswer((_) async => Right([_a('only')]));
      expect(
        await container.read(surpriseMeProvider).pick(currentId: 'only'),
        isNull,
      );
    });
  });

  test('cacheFor keeps a value after its last listener leaves', () async {
    var builds = 0;
    final p = FutureProvider.autoDispose<int>((ref) async {
      builds++;
      ref.cacheFor(const Duration(minutes: 5));
      return builds;
    });
    final container = ProviderContainer.test();
    final sub = container.listen(p, (_, _) {});
    await container.read(p.future);
    sub.close();
    await Future<void>.delayed(Duration.zero);
    final again = container.listen(p, (_, _) {});
    expect(await container.read(p.future), 1);
    expect(builds, 1);
    again.close();
  });

  group('appearance', () {
    test('is read from and saved to device prefs', () async {
      final prefs = await testPrefs();
      final container = ProviderContainer.test(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      expect(container.read(appearanceProvider), const Appearance());
      await container
          .read(appearanceProvider.notifier)
          .setTheme(AppearanceTheme.sepia);
      await container.read(appearanceProvider.notifier).setTextSize(9);
      await container.read(appearanceProvider.notifier).setDimImages(false);
      expect(prefs.theme, 'sepia');
      expect(prefs.textSize, 4, reason: 'clamped to the largest step');
      expect(prefs.dimImages, isFalse);
      expect(container.read(appearanceProvider).textScale, 1.5);

      final reopened = ProviderContainer.test(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      expect(reopened.read(appearanceProvider).theme, AppearanceTheme.sepia);
    });

    test('themes map to theme modes', () {
      expect(AppearanceTheme.system.mode.name, 'system');
      expect(AppearanceTheme.sepia.mode.name, 'light');
      expect(AppearanceTheme.dark.mode.name, 'dark');
      expect(AppearanceTheme.fromWire('nonsense'), AppearanceTheme.system);
    });

    test('the text size multiplies the phone setting', () {
      const scaler = MultipliedTextScaler(TextScaler.linear(2), 1.5);
      expect(scaler.scale(10), 30);
    });

    test('sepia and dark body text meet WCAG AA contrast', () {
      for (final theme in [
        AppTheme.sepia(),
        AppTheme.dark(),
        AppTheme.light(),
      ]) {
        final s = theme.colorScheme;
        expect(_contrast(s.onSurface, s.surface), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(s.onSurfaceVariant, s.surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
