import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/core/model/workflow.dart';
import 'package:pocket_admin/core/widgets/content_editor.dart';

Widget _host(Widget child) => ProviderScope(
      child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))),
    );

void main() {
  group('OrderedArticleList', () {
    Future<List<String>?> pump(WidgetTester tester, {required bool editable, int max = 3}) async {
      List<String>? changed;
      await tester.pumpWidget(_host(OrderedArticleList(
        ids: const ['a', 'b', 'c'],
        titles: const {'a': 'Alpha', 'b': 'Beta'},
        editable: editable,
        max: max,
        removeTooltip: 'Remove from collection',
        onChanged: (next) => changed = next,
        onAdd: () {},
      )));
      return changed;
    }

    testWidgets('moves, removes and marks missing articles', (tester) async {
      List<String>? changed;
      await tester.pumpWidget(_host(OrderedArticleList(
        ids: const ['a', 'b', 'c'],
        titles: const {'a': 'Alpha', 'b': 'Beta'},
        editable: true,
        max: 5,
        removeTooltip: 'Remove from collection',
        onChanged: (next) => changed = next,
        onAdd: () {},
      )));
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Not found'), findsOneWidget);

      await tester.tap(find.byTooltip('Move down').first);
      expect(changed, ['b', 'a', 'c']);
      await tester.tap(find.byTooltip('Move up').last);
      expect(changed, ['a', 'c', 'b']);
      await tester.tap(find.byTooltip('Remove from collection').at(1));
      expect(changed, ['a', 'c']);
    });

    testWidgets('read-only or full lists cannot change', (tester) async {
      await pump(tester, editable: false);
      final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
      expect(buttons.every((b) => b.onPressed == null), isTrue);

      await pump(tester, editable: true, max: 3);
      final add = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Add article'));
      expect(add.onPressed, isNull);
    });
  });

  group('WorkflowActionsCard', () {
    testWidgets('lists problems and hides Delete when not allowed', (tester) async {
      WorkflowAction? ran;
      await tester.pumpWidget(_host(WorkflowActionsCard(
        problems: const ['Add at least one article.'],
        saving: false,
        actions: const [WorkflowAction.save, WorkflowAction.publish],
        onRun: (a) => ran = a,
        deleteLabel: 'Delete collection',
      )));
      expect(find.text('• Add at least one article.'), findsOneWidget);
      expect(find.text('Delete collection'), findsNothing);
      await tester.tap(find.text(WorkflowAction.publish.label));
      expect(ran, WorkflowAction.publish);
    });

    testWidgets('disables every button while saving', (tester) async {
      await tester.pumpWidget(_host(WorkflowActionsCard(
        problems: const [],
        saving: true,
        actions: const [WorkflowAction.save],
        onRun: (_) {},
        onDelete: () {},
        deleteLabel: 'Delete quiz',
      )));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
      expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Delete quiz')).onPressed, isNull);
    });
  });

  testWidgets('runWorkflowSave stops at the first problem without saving', (tester) async {
    late WidgetRef ref;
    await tester.pumpWidget(_host(Consumer(builder: (context, r, _) {
      ref = r;
      return const SizedBox();
    })));
    var saved = false;
    final result = await runWorkflowSave<String>(
      tester.element(find.byType(SizedBox)),
      ref,
      action: WorkflowAction.save,
      problems: const ['English title is required.'],
      what: 'collection',
      label: 'Rocks',
      setSaving: (_) {},
      save: (_) async {
        saved = true;
        return 'rocks';
      },
    );
    await tester.pump();
    expect(result, isNull);
    expect(saved, isFalse);
    expect(find.text('English title is required.'), findsOneWidget);
  });
}
