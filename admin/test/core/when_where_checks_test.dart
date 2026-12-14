import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/articles/domain/article_checks.dart';
import 'package:pocket_admin/features/articles/domain/article_draft.dart';

List<String> errors(ArticleDraft a) => [
      for (final c in checkArticle(a, isNew: false))
        if (c.level == CheckLevel.error) c.message,
    ];

void main() {
  const base = ArticleDraft(id: 'a', title: LocalizedText(en: 'A'), categoryId: 'history');

  test('a date needs a start year, and the end comes after it', () {
    expect(errors(base.copyWith(whenStart: -2560, whenEnd: -2540)), isEmpty);
    expect(errors(base.copyWith(whenEnd: 1900)), [contains('start year')]);
    expect(errors(base.copyWith(whenLabel: const LocalizedText(en: 'Long ago'))), [contains('start year')]);
    expect(errors(base.copyWith(whenStart: 1900, whenEnd: 1800)), [contains('before the start')]);
  });

  test('a place needs both coordinates in range; a name is suggested', () {
    expect(errors(base.copyWith(lat: 29.97, lng: 31.13)), isEmpty);
    expect(errors(base.copyWith(lat: 29.97)), [contains('both latitude and longitude')]);
    expect(errors(base.copyWith(lat: 95, lng: 0)), [contains('-90 to 90')]);
    final warnings = checkArticle(base.copyWith(lat: 1, lng: 1), isNew: false).where((c) => c.level == CheckLevel.warning);
    expect(warnings.map((c) => c.message), contains(contains('name the place')));
  });
}
