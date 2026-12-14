/// How one article relates to another (EP-032). Stored on the article it
/// starts from; the other article shows the inverse ("Part of" ↔
/// "Includes"), so editors set each link once.
enum ConnectionType {
  partOf('partOf'),
  includes('includes'),
  causes('causes'),
  causedBy('causedBy'),
  influenced('influenced'),
  influencedBy('influencedBy'),
  createdBy('createdBy'),
  created('created'),
  locatedIn('locatedIn'),
  locationOf('locationOf'),
  relatedTo('relatedTo');

  const ConnectionType(this.wire);
  final String wire;

  static ConnectionType? fromWire(Object? value) =>
      ConnectionType.values.where((t) => t.wire == value).firstOrNull;

  ConnectionType get inverse => switch (this) {
    partOf => includes,
    includes => partOf,
    causes => causedBy,
    causedBy => causes,
    influenced => influencedBy,
    influencedBy => influenced,
    createdBy => created,
    created => createdBy,
    locatedIn => locationOf,
    locationOf => locatedIn,
    relatedTo => relatedTo,
  };
}

/// A link from this article to [articleId].
class ArticleConnection {
  const ArticleConnection({required this.type, required this.articleId});

  final ConnectionType type;
  final String articleId;

  /// Null for an unknown type or a missing id (ignored by the app).
  static ArticleConnection? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = ConnectionType.fromWire(json['type']);
    final id = json['articleId'];
    if (type == null || id is! String || id.isEmpty) return null;
    return ArticleConnection(type: type, articleId: id);
  }

  @override
  bool operator ==(Object other) => other is ArticleConnection && other.type == type && other.articleId == articleId;

  @override
  int get hashCode => Object.hash(type, articleId);
}
