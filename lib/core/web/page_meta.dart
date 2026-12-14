/// Page title, description, canonical link and language for the web
/// reader's browser tab and for crawlers that run JavaScript. The first
/// load of an article already carries these from the server
/// (functions/src/seo.js); this keeps them right as the reader moves around.
/// Does nothing outside the web build.
library;

export 'page_meta_stub.dart' if (dart.library.js_interop) 'page_meta_web.dart';

/// "Volcanoes · Pocket Encyclopedia"; just the site name when [name] is empty.
String pageTitle(String? name, String site) =>
    name == null || name.trim().isEmpty ? site : '${name.trim()} · $site';

/// Shortens [text] to about [max] characters at a word boundary.
String metaDescription(String text, {int max = 160}) {
  final t = text
      .replaceAll(RegExp(r'\s?\[\^[A-Za-z0-9_-]{1,40}\]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (t.length <= max) return t;
  final cut = t.substring(0, max - 1);
  final space = cut.lastIndexOf(' ');
  return '${(space > max * 0.6 ? cut.substring(0, space) : cut).trim()}…';
}

/// The link for an article in [lang] (English has no `?lang=`).
String articlePath(String id, String lang) =>
    '/article/${Uri.encodeComponent(id)}${lang == 'en' ? '' : '?lang=$lang'}';
