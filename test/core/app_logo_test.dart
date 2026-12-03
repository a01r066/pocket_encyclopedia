import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/widgets/app_logo.dart';

void main() {
  testWidgets('logo asset is bundled and labelled only when asked', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Column(children: [
        AppLogo(height: 40),
        AppLogo(height: 72, semanticLabel: 'Pocket Encyclopedia'),
      ]),
    ));
    await tester.pumpAndSettle();

    // The declared asset loads (a missing pubspec entry would throw here).
    final data = await rootBundle.load(AppLogo.asset);
    expect(data.lengthInBytes, greaterThan(0));

    expect(find.bySemanticsLabel('Pocket Encyclopedia'), findsOneWidget);
    final decorative = tester.widget<Image>(find.byType(Image).first);
    expect(decorative.excludeFromSemantics, isTrue);
  });
}
