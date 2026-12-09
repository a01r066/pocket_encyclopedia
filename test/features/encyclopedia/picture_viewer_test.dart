import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/category_visuals.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/labelled_illustration.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/picture_viewer.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

const _picture = Illustration(
  imageUrl: 'https://example.com/volcano.png',
  altText: 'Cross-section of a volcano',
  credit: 'Pocket team',
  labels: [
    ImageLabel(
      text: 'Magma chamber',
      x: 0.5,
      y: 0.8,
      detail: 'A pool of molten rock.',
    ),
  ],
);

void main() {
  late PrefsService prefs;
  setUp(() async => prefs = await testPrefs());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) => LabelledIllustration(
                illustration: _picture,
                visual: CategoryVisual.of(null, Theme.of(context).colorScheme),
                heroTag: 'picture-volcano',
              ),
            ),
          ),
        ),
        overrides: [prefsProvider.overrideWithValue(prefs)],
      ),
    );
    await tester.pump();
  }

  testWidgets('opens full screen with caption and tappable labels', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('View picture full screen'));
    await tester.pumpAndSettle();

    expect(find.byType(PictureViewer), findsOneWidget);
    expect(
      find.text('Cross-section of a volcano\nImage: Pocket team'),
      findsOneWidget,
    );
    expect(find.byType(InteractiveViewer), findsOneWidget);

    final hotspots = find.descendant(
      of: find.byType(PictureViewer),
      matching: find.byType(LabelHotspot),
    );
    expect(hotspots, findsOneWidget);
    await tester.tap(hotspots);
    await tester.pumpAndSettle(); // no double-tap wait for labels
    expect(find.text('A pool of molten rock.'), findsOneWidget);
    Navigator.of(tester.element(find.text('A pool of molten rock.'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hide labels'));
    await tester.pump();
    expect(hotspots, findsNothing);

    await tester.tap(find.byTooltip('Close picture'));
    await tester.pumpAndSettle();
    expect(find.byType(PictureViewer), findsNothing);
  });

  testWidgets('double-tap zooms in and out', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('View picture full screen'));
    await tester.pumpAndSettle();
    final viewer = find.byType(InteractiveViewer);
    double scale() =>
        tester.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis();
    final image = find.descendant(of: find.byType(PictureViewer), matching: find.byType(CachedNetworkImage));
    await tester.tapAt(tester.getCenter(image) + const Offset(-100, -60));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tester.getCenter(image) + const Offset(-100, -60));
    await tester.pumpAndSettle();
    expect(scale(), closeTo(2.5, 0.01));
    await tester.tapAt(tester.getCenter(viewer));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tester.getCenter(viewer));
    await tester.pumpAndSettle();
    expect(scale(), closeTo(1, 0.01));
  });

  testWidgets('swiping down closes the viewer', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('View picture full screen'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(InteractiveViewer),
      const Offset(0, 400),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.byType(PictureViewer), findsNothing);
  });
}
