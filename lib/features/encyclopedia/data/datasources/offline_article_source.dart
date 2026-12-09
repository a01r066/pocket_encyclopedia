/// Articles saved on the device (downloaded field guides), used when the
/// network can't provide one.
abstract interface class OfflineArticleSource {
  /// Raw article data with every language, or null when not saved (or not
  /// readable right now, e.g. a Premium guide after Premium ended).
  Future<Map<String, dynamic>?> rawArticle(String id);
}
