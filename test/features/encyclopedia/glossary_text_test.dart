import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/reading_level.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/glossary_text.dart';

const _g = [
  GlossaryTerm(term: 'lava', definition: 'molten rock above ground'),
  GlossaryTerm(term: 'lava flow', definition: 'a river of lava'),
  GlossaryTerm(term: 'ash', definition: 'tiny rock shards'),
];

String _linked(List<GlossarySegment> s) =>
    s.where((x) => x.term != null).map((x) => x.text).join('|');

void main() {
  group('splitByGlossary', () {
    test('links whole words only, case-insensitively', () {
      final s = splitByGlossary('A crash of Ash and LAVA.', _g);
      expect(_linked(s), 'Ash|LAVA');
      expect(s.map((x) => x.text).join(), 'A crash of Ash and LAVA.');
    });

    test('longer terms win and each term links once', () {
      final s = splitByGlossary('The lava flow met more lava flow and lava.', _g);
      expect(_linked(s), 'lava flow|lava');
    });

    test('no glossary or no match leaves text untouched', () {
      expect(splitByGlossary('Plain text', const []).single.term, isNull);
      expect(splitByGlossary('Plain text', _g).single.text, 'Plain text');
    });

    test('regex characters in terms are escaped', () {
      final s = splitByGlossary('Use C++ daily',
          const [GlossaryTerm(term: 'C++', definition: 'a language')]);
      expect(_linked(s), 'C++');
    });
  });

  group('reading level text', () {
    const article = Article(
      id: 'a',
      title: 'A',
      categoryId: 'c',
      summary: 'Standard summary',
      juniorSummary: 'Easy summary',
      sections: [
        ArticleSection(heading: 'One', body: 'Standard one', juniorBody: 'Easy one'),
        ArticleSection(heading: 'Two', body: 'Standard two'),
      ],
    );

    test('junior falls back to standard per section', () {
      expect(article.hasJuniorText, isTrue);
      expect(article.summaryFor(ReadingLevel.junior), 'Easy summary');
      expect(article.sections[0].bodyFor(ReadingLevel.junior), 'Easy one');
      expect(article.sections[1].bodyFor(ReadingLevel.junior), 'Standard two');
      expect(article.summaryFor(ReadingLevel.standard), 'Standard summary');
    });

    test('unknown wire value defaults to standard', () {
      expect(ReadingLevel.fromWire('nope'), ReadingLevel.standard);
      expect(ReadingLevel.fromWire('junior'), ReadingLevel.junior);
    });
  });
}
