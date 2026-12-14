import 'dart:convert';
import 'dart:io';

import '../domain/field_guide.dart';

/// Where downloaded guides are kept on the device.
abstract interface class GuideStore {
  Future<Map<String, SavedGuide>> index();

  /// Saves (or replaces) a guide and its raw articles.
  Future<void> put(SavedGuide guide, List<Map<String, dynamic>> articles);

  Future<void> delete(String guideId);

  /// Raw data of [articleId] saved with [guideId], or null.
  Future<Map<String, dynamic>?> article(String guideId, String articleId);
}

/// The web keeps no downloads (browsers already cache what was read, and
/// storage there can be cleared at any time). Saving is turned off in the UI.
class NoGuideStore implements GuideStore {
  const NoGuideStore();

  @override
  Future<Map<String, SavedGuide>> index() async => const {};

  @override
  Future<void> put(SavedGuide guide, List<Map<String, dynamic>> articles) =>
      throw UnsupportedError('Guides are saved in the mobile app only.');

  @override
  Future<void> delete(String guideId) async {}

  @override
  Future<Map<String, dynamic>?> article(String guideId, String articleId) async => null;
}

/// JSON files under the app support folder: `index.json` plus one file per
/// guide. Not backed up to iCloud on iOS as `Library/Application Support`
/// content is re-downloadable.
class FileGuideStore implements GuideStore {
  FileGuideStore(this._root);

  /// Resolves the folder lazily (path_provider is async).
  final Future<Directory> Function() _root;

  Map<String, SavedGuide>? _index;
  final _articles = <String, Map<String, dynamic>>{};

  Future<File> _file(String name) async {
    final dir = await _root();
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}/$name');
  }

  static String _guideFile(String id) =>
      'guide_${id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.json';

  @override
  Future<Map<String, SavedGuide>> index() async {
    if (_index case final cached?) return cached;
    final file = await _file('index.json');
    var result = <String, SavedGuide>{};
    if (await file.exists()) {
      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is List) {
          result = {
            for (final item in decoded)
              if (SavedGuide.fromJson(item) case final g?) g.id: g, // ignore: use_null_aware_elements
          };
        }
      } on FormatException {
        result = {};
      }
    }
    return _index = result;
  }

  Future<void> _writeIndex(Map<String, SavedGuide> index) async {
    _index = index;
    final file = await _file('index.json');
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode([for (final g in index.values) g.toJson()]));
    await tmp.rename(file.path);
  }

  @override
  Future<void> put(SavedGuide guide, List<Map<String, dynamic>> articles) async {
    final file = await _file(_guideFile(guide.id));
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode({for (final a in articles) '${a['id']}': a}));
    await tmp.rename(file.path);
    _articles.remove(guide.id);
    await _writeIndex({...await index(), guide.id: guide});
  }

  @override
  Future<void> delete(String guideId) async {
    final file = await _file(_guideFile(guideId));
    if (await file.exists()) await file.delete();
    _articles.remove(guideId);
    await _writeIndex({...await index()}..remove(guideId));
  }

  @override
  Future<Map<String, dynamic>?> article(String guideId, String articleId) async {
    var all = _articles[guideId];
    if (all == null) {
      final file = await _file(_guideFile(guideId));
      if (!await file.exists()) return null;
      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is! Map<String, dynamic>) return null;
        all = _articles[guideId] = decoded;
      } on FormatException {
        return null;
      }
    }
    final raw = all[articleId];
    return raw is Map<String, dynamic> ? raw : null;
  }
}
