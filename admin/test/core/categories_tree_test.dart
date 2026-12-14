import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/categories/domain/category_draft.dart';

CategoryDraft c(String id, [String? parent]) => CategoryDraft(id: id, title: LocalizedText(en: id), parentId: parent);

void main() {
  test('sub-subjects go one level deep under a top-level subject', () {
    final all = [c('earth'), c('forces', 'earth'), c('history')];
    expect(parentProblem(c('forces', 'earth'), all), isNull);
    expect(parentProblem(c('earth'), all), isNull);
    expect(parentProblem(c('deep', 'forces'), all), contains('itself a sub-subject'));
    expect(parentProblem(c('earth', 'history'), all), contains('has sub-subjects'));
    expect(parentProblem(c('x', 'x'), all), contains('under itself'));
    expect(parentProblem(c('x', 'gone'), all), contains('no longer exists'));
  });
}
