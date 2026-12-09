import '../../../core/model/slug.dart';
import 'article_draft.dart';

enum CheckLevel {
  /// Can't be saved.
  error,
  /// Can be saved as a draft, but not published.
  blocksPublish,
  /// Worth fixing; doesn't block anything.
  warning,
}

class Check {
  const Check(this.level, this.message);
  final CheckLevel level;
  final String message;
}

bool _containsWord(String text, String term) {
  final t = term.trim();
  if (t.isEmpty) return true;
  final escaped = RegExp.escape(t);
  return RegExp('(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])', caseSensitive: false, unicode: true)
      .hasMatch(text);
}

/// Mirrors the content-package validator (tool/content_package/lib.mjs) so
/// articles from the portal and from packages meet the same bar.
List<Check> checkArticle(ArticleDraft a, {required bool isNew, Set<String>? categoryIds}) {
  final out = <Check>[];
  void add(CheckLevel l, String m) => out.add(Check(l, m));

  if (isNew && !docIdPattern.hasMatch(a.id)) {
    add(CheckLevel.error, 'Id must be lower-case letters, digits and hyphens.');
  }
  if (a.title.enValue.isEmpty) add(CheckLevel.error, 'English title is required.');
  if (a.categoryId.isEmpty) {
    add(CheckLevel.error, 'Choose a category.');
  } else if (categoryIds != null && !categoryIds.contains(a.categoryId)) {
    add(CheckLevel.error, 'Category "${a.categoryId}" doesn\'t exist.');
  }

  if (a.summary.enValue.isEmpty) add(CheckLevel.blocksPublish, 'Add an English summary.');
  if (a.sections.isEmpty) add(CheckLevel.blocksPublish, 'Add at least one section.');
  for (final (i, s) in a.sections.indexed) {
    if (s.body.enValue.isEmpty) add(CheckLevel.blocksPublish, 'Section ${i + 1} has no English text.');
  }
  final hasImage = (a.hero.imageUrl ?? '').isNotEmpty;
  if (hasImage && a.hero.altText.enValue.isEmpty) {
    add(CheckLevel.blocksPublish, 'Describe the picture (alt text) for screen readers.');
  }
  if (!hasImage && a.hero.labels.isNotEmpty) {
    add(CheckLevel.warning, 'Picture labels are hidden until a picture is added.');
  }
  for (final (i, l) in a.hero.labels.indexed) {
    if (l.text.enValue.isEmpty) add(CheckLevel.blocksPublish, 'Picture label ${i + 1} has no English text.');
  }
  for (final (i, f) in a.keyFacts.indexed) {
    if (f.label.enValue.isEmpty || f.value.enValue.isEmpty) {
      add(CheckLevel.blocksPublish, 'Key fact ${i + 1} needs a label and a value.');
    }
  }

  String textIn(String lang) => [
        a.summary.of(lang),
        a.juniorSummary.of(lang),
        for (final s in a.sections) ...[s.body.of(lang), s.juniorBody.of(lang)],
      ].join('\n');
  final enText = textIn('en');
  final viText = textIn('vi');
  for (final g in a.glossary) {
    if (g.term.enValue.isNotEmpty && !_containsWord(enText, g.term.en)) {
      add(CheckLevel.warning, 'Glossary word "${g.term.en}" isn\'t in the English text, so it can\'t be tapped.');
    }
    if (g.term.viValue.isNotEmpty && !_containsWord(viText, g.term.vi)) {
      add(CheckLevel.warning, 'Glossary word "${g.term.vi}" isn\'t in the Vietnamese text.');
    }
  }

  final untranslated = <String>[
    if (a.title.missingVi) 'title',
    if (a.summary.missingVi) 'summary',
    for (final (i, s) in a.sections.indexed)
      if (s.heading.missingVi || s.body.missingVi) 'section ${i + 1}',
    if (a.hero.altText.missingVi) 'picture description',
    if (a.hero.labels.any((l) => l.text.missingVi)) 'picture labels',
    if (a.keyFacts.any((f) => f.label.missingVi || f.value.missingVi)) 'key facts',
    if (a.glossary.any((g) => g.term.missingVi || g.definition.missingVi)) 'glossary',
  ];
  if (untranslated.isNotEmpty) {
    add(CheckLevel.warning, 'Not translated to Vietnamese: ${untranslated.join(', ')}.');
  }
  if (a.sourceId != null && a.creditLine.enValue.isEmpty) {
    add(CheckLevel.warning, 'This article has a content source but no credit line.');
  }
  return out;
}

extension ChecksX on List<Check> {
  bool get canSave => !any((c) => c.level == CheckLevel.error);
  bool get canPublish => canSave && !any((c) => c.level == CheckLevel.blocksPublish);
}
