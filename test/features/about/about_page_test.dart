import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/about/presentation/pages/about_page.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import 'localized_content_test.dart' show importedFirestore;

void main() {
  testWidgets('lists every content source with its credit', (tester) async {
    // Tall enough that the whole list is built.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await importedFirestore();
    await tester.pumpWidget(
      testApp(
        const AboutPage(),
        overrides: [firestoreProvider.overrideWithValue(db)],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About'), findsOneWidget);
    expect(find.text('Pocket Encyclopedia editorial team'), findsOneWidget);
    expect(
      find.text('Text and illustrations © 2026 Pocket Encyclopedia'),
      findsOneWidget,
    );
    expect(find.text('example.org'), findsOneWidget);
    expect(find.text('Atlas Press'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
  });

  testWidgets('explains the default when no sources are imported', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        const AboutPage(),
        overrides: [
          firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('written and made by the Pocket Encyclopedia team'),
      findsOneWidget,
    );
  });
}
