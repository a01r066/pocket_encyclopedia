import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/core/widgets/parental_gate.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/reading_level.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/reading_providers.dart';
import 'package:pocket_encyclopedia/features/premium/domain/premium_models.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';
import 'package:pocket_encyclopedia/features/profiles/presentation/pages/profiles_page.dart';
import 'package:pocket_encyclopedia/features/profiles/presentation/providers/profiles_providers.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

void main() {
  late PrefsService prefs;

  setUp(() async => prefs = await testPrefs());

  ProviderContainer make() {
    final c = ProviderContainer.test(overrides: [
      prefsProvider.overrideWithValue(prefs),
      ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
    ]);
    c.listen(profilesProvider, (_, _) {});
    return c;
  }

  group('profiles', () {
    test('first launch makes one reader with the level chosen before v1.3', () async {
      await prefs.setReadingLevel(ReadingLevel.junior.wire);
      final c = make();
      final state = c.read(profilesProvider);
      expect(state.profiles, hasLength(1));
      expect(state.active.name, isEmpty);
      expect(c.read(readingLevelProvider), ReadingLevel.junior);
    });

    test('each reader keeps their own level; switching follows it', () async {
      final c = make();
      final n = c.read(profilesProvider.notifier);
      final first = c.read(profilesProvider).activeId;

      final mai = await n.add(name: '  Mai  ', avatar: 2, level: ReadingLevel.junior);
      expect(mai!.name, 'Mai');
      expect(c.read(profilesProvider).activeId, mai.id, reason: 'a new reader becomes active');
      expect(c.read(readingLevelProvider), ReadingLevel.junior);

      await c.read(readingLevelProvider.notifier).set(ReadingLevel.standard);
      expect(c.read(activeProfileProvider).level, ReadingLevel.standard);

      await n.switchTo(first);
      expect(c.read(readingLevelProvider), ReadingLevel.standard);
      await n.setLevel(ReadingLevel.junior);
      await n.switchTo(mai.id);
      expect(c.read(readingLevelProvider), ReadingLevel.standard);

      // Saved on the device.
      final again = make();
      expect(again.read(profilesProvider).profiles.map((p) => p.name), ['', 'Mai']);
      expect(again.read(profilesProvider).activeId, mai.id);
    });

    test('at most five readers; the last one stays; removing the active one switches', () async {
      final c = make();
      final n = c.read(profilesProvider.notifier);
      for (var i = 0; i < 6; i++) {
        await n.add(name: 'Kid $i', avatar: i, level: ReadingLevel.junior);
      }
      expect(c.read(profilesProvider).profiles, hasLength(ProfilesNotifier.maxProfiles));
      expect(c.read(profilesProvider).isFull, isTrue);

      final active = c.read(profilesProvider).activeId;
      await n.remove(active);
      expect(c.read(profilesProvider).activeId, c.read(profilesProvider).profiles.first.id);

      for (final p in [...c.read(profilesProvider).profiles]) {
        await n.remove(p.id);
      }
      expect(c.read(profilesProvider).profiles, hasLength(1));
    });

    test('long names are trimmed to the limit', () async {
      final c = make();
      final p = await c
          .read(profilesProvider.notifier)
          .add(name: 'A' * 40, avatar: 0, level: ReadingLevel.standard);
      expect(p!.name.length, ProfilesNotifier.maxNameLength);
    });
  });

  group('parental gate', () {
    Future<bool?> open(WidgetTester tester) async {
      bool? result;
      await tester.pumpWidget(testApp(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showParentalGate(context, random: Random(1)),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      return result;
    }

    int answer(WidgetTester tester) {
      final text = tester.widget<Text>(find.byKey(ParentalGateDialog.questionKey)).data!;
      final parts = text.split(' × ').map(int.parse).toList();
      return parts[0] * parts[1];
    }

    testWidgets('the right answer opens the gate', (tester) async {
      bool? result;
      await tester.pumpWidget(testApp(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showParentalGate(context, random: Random(1)),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '${answer(tester)}');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('three wrong answers close it; each miss asks a new sum', (tester) async {
      await open(tester);
      final first = answer(tester);
      await tester.enterText(find.byType(TextField), '${first + 1}');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text("Not quite. Here's a new one."), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.enterText(find.byType(TextField), '1');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(ParentalGateDialog), findsNothing);
    });
  });

  group('readers page', () {
    Widget page(ScriptedRemote remote, ScriptedBilling billing) => testApp(
          const ProfilesPage(),
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            ...premiumOverrides(billing: billing, remote: remote),
          ],
        );

    testWidgets('free: adding a second reader is a Premium feature', (tester) async {
      await tester.pumpWidget(page(ScriptedRemote(), ScriptedBilling()));
      await tester.pumpAndSettle();
      expect(find.text('Reader'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
    });

    testWidgets('Premium: add a reader with a name, picture and level', (tester) async {
      final billing = ScriptedBilling();
      final remote = ScriptedRemote();
      await tester.pumpWidget(page(remote, billing));
      final container = ProviderScope.containerOf(tester.element(find.byType(ProfilesPage)));
      container.read(premiumProvider.notifier);
      await container.read(premiumProvider.notifier).buy(annualOffer);
      billing.controller.add(billing.purchase(PremiumProducts.annual));
      await tester.pumpAndSettle();
      expect(container.read(isPremiumProvider), isTrue);
      expect(find.text('Premium'), findsNothing);

      await tester.tap(find.text('Add a reader'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Linh');
      await tester.tap(find.bySemanticsLabel('Picture 4'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Linh'), findsOneWidget);
      final linh = container.read(profilesProvider).active;
      expect(linh.name, 'Linh');
      expect(linh.avatar, 3);
      expect(linh.level, ReadingLevel.junior);
    });
  });
}
