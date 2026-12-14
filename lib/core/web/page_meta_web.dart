import 'package:web/web.dart' as web;

String? _last;

/// Updates the document: title, description, canonical link and language.
/// [path] is the page's path (and query) on this site.
void setPageMeta({
  required String title,
  String? description,
  String? path,
  String? lang,
}) {
  final key = '$title|$description|$path|$lang';
  if (key == _last) return;
  _last = key;
  final doc = web.document;
  doc.title = title;
  if (lang != null) doc.documentElement?.setAttribute('lang', lang);
  final head = doc.head;
  if (head == null) return;
  if (description != null && description.isNotEmpty) {
    var meta = doc.querySelector('meta[name="description"]');
    if (meta == null) {
      meta = doc.createElement('meta')..setAttribute('name', 'description');
      head.append(meta);
    }
    meta.setAttribute('content', description);
  }
  var canonical = doc.querySelector('link[rel="canonical"]');
  if (path == null) {
    canonical?.remove();
    return;
  }
  if (canonical == null) {
    canonical = doc.createElement('link')..setAttribute('rel', 'canonical');
    head.append(canonical);
  }
  canonical.setAttribute('href', '${web.window.location.origin}$path');
}
