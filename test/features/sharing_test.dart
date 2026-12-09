import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/widgets/parental_gate.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/sharing/data/fact_sharer.dart';
import 'package:pocket_encyclopedia/features/sharing/presentation/fact_card.dart';

import '../helpers/fixtures.dart';

class RecordingSharer implements FactSharer {
  final shared = <(int, String, String)>[];

  @override
  Future<void> sharePng(Uint8List png, {required String text, required String fileName, Rect? origin}) async =>
      shared.add((png.length, text, fileName));
}

const article = Article(
  id: 'volcano',
  title: 'Volcanoes',
  categoryId: 'earth',
  summary: 'Fire mountains.',
  keyFacts: [
    KeyFact(label: 'Active volcanoes', value: 'About 1,350'),
    KeyFact(label: 'Hottest lava', value: 'About 1,200 °C'),
  ],
);

void main() {
  testWidgets('swipe to a fact, pass the gate, share it as a picture', (tester) async {
    final sharer = RecordingSharer();
    await tester.pumpWidget(testApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showFactShareSheet(context, article: article),
          child: const Text('open'),
        ),
      ),
      overrides: [factSharerProvider.overrideWithValue(sharer)],
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(FactCard), findsWidgets);
    expect(find.text('About 1,350'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentalGateDialog), findsOneWidget);
    final sum = tester.widget<Text>(find.byKey(ParentalGateDialog.questionKey)).data!;
    final parts = sum.split(' × ').map(int.parse).toList();
    await tester.enterText(find.byType(TextField), '${parts[0] * parts[1]}');

    await tester.runAsync(() async {
      await tester.tap(find.text('Continue'));
      for (var i = 0; i < 20 && sharer.shared.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();

    expect(sharer.shared, hasLength(1));
    final (bytes, text, file) = sharer.shared.single;
    expect(bytes, greaterThan(1000));
    expect(text, 'Hottest lava: About 1,200 °C. From "Volcanoes" in Pocket Encyclopedia.');
    expect(file, 'pocket-fact-volcano-2.png');
  });

  testWidgets('cancelling the gate shares nothing', (tester) async {
    final sharer = RecordingSharer();
    await tester.pumpWidget(testApp(
      const Scaffold(body: FactShareSheet(article: article)),
      overrides: [factSharerProvider.overrideWithValue(sharer)],
    ));
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(sharer.shared, isEmpty);
  });
}
