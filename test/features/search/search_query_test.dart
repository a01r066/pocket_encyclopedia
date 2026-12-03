import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';

void main() {
  group('SearchQuery.parse', () {
    test('drops question words and singularizes', () {
      final q = SearchQuery.parse('Why do volcanoes erupt?');
      expect(q.terms, ['volcano', 'erupt']);
      expect(q.looksLikeQuestion, isTrue);
    });

    test('plain topic names work', () {
      expect(SearchQuery.parse('Honeybees').terms, ['honeybee']);
      expect(SearchQuery.parse('magnets').terms, ['magnet']);
      expect(SearchQuery.parse('Saturn').looksLikeQuestion, isFalse);
    });

    test('handles punctuation, apostrophes and duplicates', () {
      final q = SearchQuery.parse("  What's inside the Earth's core?? core!  ");
      expect(q.terms, ['inside', 'earth', 'core']);
    });

    test('only stop words -> empty', () {
      expect(SearchQuery.parse('why do they?').isEmpty, isTrue);
      expect(SearchQuery.parse('   ').isEmpty, isTrue);
    });

    test('caps the number of terms', () {
      final q = SearchQuery.parse(List.generate(20, (i) => 'word$i').join(' '));
      expect(q.terms.length, SearchQuery.maxTerms);
    });

    test('keeps non-Latin letters', () {
      expect(SearchQuery.parse('núi lửa').terms, ['núi', 'lửa']);
    });
  });

  group('singularize', () {
    const cases = {
      'volcanoes': 'volcano',
      'butterflies': 'butterfly',
      'boxes': 'box',
      'churches': 'church',
      'planets': 'planet',
      'glass': 'glass',
      'virus': 'virus',
      'axis': 'axis',
      'gas': 'gas',
    };
    cases.forEach((input, expected) {
      test('$input -> $expected',
          () => expect(SearchQuery.singularize(input), expected));
    });
  });
}
