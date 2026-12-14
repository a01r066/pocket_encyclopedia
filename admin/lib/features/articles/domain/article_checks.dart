import '../../../core/model/slug.dart';
import '../data/block_codec.dart';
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

  if (a.whenStart == null && (a.whenEnd != null || a.whenLabel.enValue.isNotEmpty)) {
    add(CheckLevel.error, 'Timeline: give a start year (negative for BCE), or clear the date.');
  }
  if (a.whenStart != null && a.whenEnd != null && a.whenEnd! < a.whenStart!) {
    add(CheckLevel.error, 'Timeline: the end year comes before the start year.');
  }
  if ((a.lat == null) != (a.lng == null)) {
    add(CheckLevel.error, 'Map: give both latitude and longitude, or neither.');
  } else if (a.lat != null && (a.lat!.abs() > 90 || a.lng!.abs() > 180)) {
    add(CheckLevel.error, 'Map: latitude is -90 to 90 and longitude -180 to 180.');
  }
  if (a.lat != null && a.placeLabel.enValue.isEmpty) {
    add(CheckLevel.warning, 'Map: name the place (e.g. "Giza, Egypt") so the map card and list read well.');
  }

  final links = <(String, String)>{};
  for (final c in a.connections) {
    if (c.articleId == a.id) add(CheckLevel.warning, 'How it connects: an article can\'t link to itself (it is skipped).');
    if (!links.add((c.type, c.articleId))) add(CheckLevel.warning, 'How it connects: the same link is there twice (saved once).');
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

  // Citations: `[^id]` markers must name a source with that id.
  final sourceIds = <String>{};
  for (final (i, src) in a.sources.indexed) {
    final id = src.id.trim();
    if (id.isEmpty) continue;
    if (!_sourceId.hasMatch(id)) {
      add(CheckLevel.error, 'Source ${i + 1}: id may use letters, digits, - and _ (up to 40).');
    } else if (!sourceIds.add(id)) {
      add(CheckLevel.error, 'Two sources share the id "$id".');
    }
  }
  final cited = <String>{};
  for (final lang in ['en', 'vi']) {
    for (final m in _citation.allMatches(textIn(lang))) {
      final id = m.group(1)!;
      cited.add(id);
      if (!sourceIds.contains(id)) {
        add(CheckLevel.blocksPublish, 'Citation [^$id] in the ${lang == 'en' ? 'English' : 'Vietnamese'} text names no source.');
      }
    }
  }
  for (final id in sourceIds.difference(cited)) {
    add(CheckLevel.warning, 'Source "$id" is never cited in the text.');
  }

  // Blocks must be complete to show in the app.
  for (final (i, s) in a.sections.indexed) {
    for (final (j, b) in s.blocks.indexed) {
      final name = 'Section ${i + 1}, block ${j + 1} (${blockTypes[b.type] ?? b.type})';
      for (final p in BlockCodec.problems(b, 'en')) {
        add(CheckLevel.blocksPublish, '$name $p.');
      }
      if (!BlockCodec.missingVi(b)) {
        for (final p in BlockCodec.problems(b, 'vi')) {
          add(CheckLevel.warning, '$name in Vietnamese $p.');
        }
      }
    }
  }
  if (!contentTypes.containsKey(a.contentType)) {
    add(CheckLevel.error, 'Unknown article type "${a.contentType}".');
  }

  final untranslated = <String>[
    if (a.title.missingVi) 'title',
    if (a.summary.missingVi) 'summary',
    if (a.subtitle.missingVi) 'subtitle',
    if (a.sections.any((s) => s.blocks.any(BlockCodec.missingVi))) 'blocks',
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
  if (!isFullyTranslated(a)) {
    add(CheckLevel.warning,
        'Readers using Vietnamese see this article in English (with a note) until its title, summary and every section are translated.');
  }
  if (a.sourceId != null && a.creditLine.enValue.isEmpty) {
    add(CheckLevel.warning, 'This article has a content source but no credit line.');
  }
  return out;
}

final _citation = RegExp(r'\[\^([A-Za-z0-9_-]{1,40})\]');
final _sourceId = RegExp(r'^[A-Za-z0-9_-]{1,40}$');

/// Article types the app knows (ContentType in the app).
const contentTypes = {
  'article': 'Article',
  'person': 'Person',
  'place': 'Place',
  'event': 'Event',
  'concept': 'Idea or concept',
  'organization': 'Group or organization',
  'species': 'Living thing (species)',
};

/// The app's rule for showing an article in Vietnamese (localized_json.dart
/// `isArticleTranslated`): title, summary and every section's heading and
/// text are translated. Otherwise Vietnamese readers get the English.
bool isFullyTranslated(ArticleDraft a) =>
    a.title.viValue.isNotEmpty &&
    a.summary.viValue.isNotEmpty &&
    a.sections.every((s) => s.heading.viValue.isNotEmpty && s.body.viValue.isNotEmpty);

extension ChecksX on List<Check> {
  bool get canSave => !any((c) => c.level == CheckLevel.error);
  bool get canPublish => canSave && !any((c) => c.level == CheckLevel.blocksPublish);
}
