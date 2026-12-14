import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'page_meta.dart';

/// Pages that set their own title and description once their content has
/// loaded (article, subject, collection).
bool _describesItself(String path) =>
    path.startsWith('/article/') ||
    path.startsWith('/explore/category/') ||
    RegExp(r'^/collections/[^/]+').hasMatch(path);

/// Pages a search engine may list; the rest get no canonical link.
bool _public(String path) => !RegExp(
  r'^/(saved|profile|settings|login|account|profiles|family-report)(/|$)',
).hasMatch(path);

/// Keeps the browser tab title, description, canonical link and page
/// language in step with the route on the web reader.
class RouteTitles extends StatefulWidget {
  const RouteTitles({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  State<RouteTitles> createState() => _RouteTitlesState();
}

class _RouteTitlesState extends State<RouteTitles> {
  @override
  void initState() {
    super.initState();
    if (kIsWeb) widget.router.routerDelegate.addListener(_update);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The language changed: say so in the page too.
    if (kIsWeb) WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    if (kIsWeb) widget.router.routerDelegate.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final l10n = context.l10n;
    final uri = widget.router.routerDelegate.currentConfiguration.uri;
    final path = uri.path;
    if (_describesItself(path)) return;
    final section = switch (path
        .split('/')
        .where((s) => s.isNotEmpty)
        .firstOrNull) {
      'discover' => l10n.tabDiscover,
      'explore' => l10n.tabExplore,
      'search' => l10n.tabSearch,
      'saved' => l10n.tabSaved,
      'profile' => l10n.tabProfile,
      'timeline' => l10n.timelineTitle,
      'map' => l10n.mapTitle,
      _ => null,
    };
    setPageMeta(
      title: pageTitle(section, l10n.appTitle),
      description: l10n.webSiteDescription,
      path: _public(path) ? path : null,
      lang: Localizations.localeOf(context).languageCode,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// For pages that describe themselves once loaded: sets the tab title,
/// description and canonical link after this frame, if the page is still
/// the one on top. Web reader only.
void describePage(
  BuildContext context, {
  required String? name,
  String? description,
  required String path,
}) {
  if (!kIsWeb) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
    final l10n = context.l10n;
    setPageMeta(
      title: pageTitle(name, l10n.appTitle),
      description: description == null || description.isEmpty
          ? l10n.webSiteDescription
          : metaDescription(description),
      path: path,
      lang: Localizations.localeOf(context).languageCode,
    );
  });
}
