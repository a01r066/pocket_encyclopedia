// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'article.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Article {

 String get id; String get title; String get categoryId; String get summary;/// Simpler summary for younger readers; falls back to [summary].
 String? get juniorSummary; ContentType get contentType;/// One line under the title.
 String? get subtitle;/// The language the reader asked for when this article isn't written in
/// it yet (the text shown is English); null otherwise.
 String? get missingLanguage; int get readingMinutes; Illustration? get hero; List<ArticleSection> get sections; List<KeyFact> get keyFacts; List<String> get relatedIds; List<Source> get sources; List<GlossaryTerm> get glossary; DateTime? get publishedAt; DateTime? get reviewedAt; DateTime? get updatedAt; String? get reviewedBy;/// Credit shown under the article, e.g. "Text © 2026 Publisher".
 String? get creditLine;/// Content source id; details are on the About screen.
 String? get sourceId;/// When it happened or lived (Timeline).
 ArticleWhen? get when;/// Where it is (Map).
 ArticlePlace? get place;/// Typed links set on this article (How it connects).
 List<ArticleConnection> get connections;
/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleCopyWith<Article> get copyWith => _$ArticleCopyWithImpl<Article>(this as Article, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Article;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Article&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.juniorSummary, _this.juniorSummary) || other.juniorSummary == _this.juniorSummary)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.missingLanguage, _this.missingLanguage) || other.missingLanguage == _this.missingLanguage)&&(identical(other.readingMinutes, _this.readingMinutes) || other.readingMinutes == _this.readingMinutes)&&(identical(other.hero, _this.hero) || other.hero == _this.hero)&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.keyFacts, _this.keyFacts)&&const DeepCollectionEquality().equals(other.relatedIds, _this.relatedIds)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&const DeepCollectionEquality().equals(other.glossary, _this.glossary)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.reviewedBy, _this.reviewedBy) || other.reviewedBy == _this.reviewedBy)&&(identical(other.creditLine, _this.creditLine) || other.creditLine == _this.creditLine)&&(identical(other.sourceId, _this.sourceId) || other.sourceId == _this.sourceId)&&(identical(other.when, _this.when) || other.when == _this.when)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.connections, _this.connections));
}


@override
int get hashCode {
  final _this = this as Article;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.categoryId,_this.summary,_this.juniorSummary,_this.contentType,_this.subtitle,_this.missingLanguage,_this.readingMinutes,_this.hero,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.keyFacts),const DeepCollectionEquality().hash(_this.relatedIds),const DeepCollectionEquality().hash(_this.sources),const DeepCollectionEquality().hash(_this.glossary),_this.publishedAt,_this.reviewedAt,_this.updatedAt,_this.reviewedBy,_this.creditLine,_this.sourceId,_this.when,_this.place,const DeepCollectionEquality().hash(_this.connections)]);
}

@override
String toString() {
  final _this = this as Article;
  return 'Article(id: ${_this.id}, title: ${_this.title}, categoryId: ${_this.categoryId}, summary: ${_this.summary}, juniorSummary: ${_this.juniorSummary}, contentType: ${_this.contentType}, subtitle: ${_this.subtitle}, missingLanguage: ${_this.missingLanguage}, readingMinutes: ${_this.readingMinutes}, hero: ${_this.hero}, sections: ${_this.sections}, keyFacts: ${_this.keyFacts}, relatedIds: ${_this.relatedIds}, sources: ${_this.sources}, glossary: ${_this.glossary}, publishedAt: ${_this.publishedAt}, reviewedAt: ${_this.reviewedAt}, updatedAt: ${_this.updatedAt}, reviewedBy: ${_this.reviewedBy}, creditLine: ${_this.creditLine}, sourceId: ${_this.sourceId}, when: ${_this.when}, place: ${_this.place}, connections: ${_this.connections})';
}


}

/// @nodoc
abstract mixin class $ArticleCopyWith<$Res>  {
  factory $ArticleCopyWith(Article value, $Res Function(Article) _then) = _$ArticleCopyWithImpl;
@useResult
$Res call({
 String id, String title, String categoryId, String summary, String? juniorSummary, ContentType contentType, String? subtitle, String? missingLanguage, int readingMinutes, Illustration? hero, List<ArticleSection> sections, List<KeyFact> keyFacts, List<String> relatedIds, List<Source> sources, List<GlossaryTerm> glossary, DateTime? publishedAt, DateTime? reviewedAt, DateTime? updatedAt, String? reviewedBy, String? creditLine, String? sourceId, ArticleWhen? when, ArticlePlace? place, List<ArticleConnection> connections
});


$IllustrationCopyWith<$Res>? get hero;

}
/// @nodoc
class _$ArticleCopyWithImpl<$Res>
    implements $ArticleCopyWith<$Res> {
  _$ArticleCopyWithImpl(this._self, this._then);

  final Article _self;
  final $Res Function(Article) _then;

/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? categoryId = null,Object? summary = null,Object? juniorSummary = freezed,Object? contentType = null,Object? subtitle = freezed,Object? missingLanguage = freezed,Object? readingMinutes = null,Object? hero = freezed,Object? sections = null,Object? keyFacts = null,Object? relatedIds = null,Object? sources = null,Object? glossary = null,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? updatedAt = freezed,Object? reviewedBy = freezed,Object? creditLine = freezed,Object? sourceId = freezed,Object? when = freezed,Object? place = freezed,Object? connections = null,}) {
  return _then(Article(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,juniorSummary: freezed == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as String?,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as ContentType,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,missingLanguage: freezed == missingLanguage ? _self.missingLanguage : missingLanguage // ignore: cast_nullable_to_non_nullable
as String?,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: freezed == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as Illustration?,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<ArticleSection>,keyFacts: null == keyFacts ? _self.keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFact>,relatedIds: null == relatedIds ? _self.relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,glossary: null == glossary ? _self.glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryTerm>,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,creditLine: freezed == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String?,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as ArticleWhen?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ArticlePlace?,connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as List<ArticleConnection>,
  ));
}
/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IllustrationCopyWith<$Res>? get hero {
    if (_self.hero == null) {
    return null;
  }

  return $IllustrationCopyWith<$Res>(_self.hero!, (value) {
    return _then(_self.copyWith(hero: value));
  });
}
}


/// Adds pattern-matching-related methods to [Article].
extension ArticlePatterns on Article {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Article value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Article() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Article value)  $default,){
final _that = this;
switch (_that) {
case _Article():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Article value)?  $default,){
final _that = this;
switch (_that) {
case _Article() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  ContentType contentType,  String? subtitle,  String? missingLanguage,  int readingMinutes,  Illustration? hero,  List<ArticleSection> sections,  List<KeyFact> keyFacts,  List<String> relatedIds,  List<Source> sources,  List<GlossaryTerm> glossary,  DateTime? publishedAt,  DateTime? reviewedAt,  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  ArticleWhen? when,  ArticlePlace? place,  List<ArticleConnection> connections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Article() when $default != null:
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  ContentType contentType,  String? subtitle,  String? missingLanguage,  int readingMinutes,  Illustration? hero,  List<ArticleSection> sections,  List<KeyFact> keyFacts,  List<String> relatedIds,  List<Source> sources,  List<GlossaryTerm> glossary,  DateTime? publishedAt,  DateTime? reviewedAt,  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  ArticleWhen? when,  ArticlePlace? place,  List<ArticleConnection> connections)  $default,) {final _that = this;
switch (_that) {
case _Article():
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  ContentType contentType,  String? subtitle,  String? missingLanguage,  int readingMinutes,  Illustration? hero,  List<ArticleSection> sections,  List<KeyFact> keyFacts,  List<String> relatedIds,  List<Source> sources,  List<GlossaryTerm> glossary,  DateTime? publishedAt,  DateTime? reviewedAt,  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  ArticleWhen? when,  ArticlePlace? place,  List<ArticleConnection> connections)?  $default,) {final _that = this;
switch (_that) {
case _Article() when $default != null:
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
  return null;

}
}

}

/// @nodoc


class _Article extends Article {
  const _Article({required this.id, required this.title, required this.categoryId, required this.summary, this.juniorSummary, this.contentType = ContentType.article, this.subtitle, this.missingLanguage, this.readingMinutes = 3, this.hero,  List<ArticleSection> sections = const [],  List<KeyFact> keyFacts = const [],  List<String> relatedIds = const [],  List<Source> sources = const [],  List<GlossaryTerm> glossary = const [], this.publishedAt, this.reviewedAt, this.updatedAt, this.reviewedBy, this.creditLine, this.sourceId, this.when, this.place,  List<ArticleConnection> connections = const []}): _sections = sections,_keyFacts = keyFacts,_relatedIds = relatedIds,_sources = sources,_glossary = glossary,_connections = connections,super._();
  

@override final  String id;
@override final  String title;
@override final  String categoryId;
@override final  String summary;
/// Simpler summary for younger readers; falls back to [summary].
@override final  String? juniorSummary;
@override@JsonKey() final  ContentType contentType;
/// One line under the title.
@override final  String? subtitle;
/// The language the reader asked for when this article isn't written in
/// it yet (the text shown is English); null otherwise.
@override final  String? missingLanguage;
@override@JsonKey() final  int readingMinutes;
@override final  Illustration? hero;
 final  List<ArticleSection> _sections;
@override@JsonKey() List<ArticleSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  List<KeyFact> _keyFacts;
@override@JsonKey() List<KeyFact> get keyFacts {
  if (_keyFacts is EqualUnmodifiableListView) return _keyFacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keyFacts);
}

 final  List<String> _relatedIds;
@override@JsonKey() List<String> get relatedIds {
  if (_relatedIds is EqualUnmodifiableListView) return _relatedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relatedIds);
}

 final  List<Source> _sources;
@override@JsonKey() List<Source> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

 final  List<GlossaryTerm> _glossary;
@override@JsonKey() List<GlossaryTerm> get glossary {
  if (_glossary is EqualUnmodifiableListView) return _glossary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_glossary);
}

@override final  DateTime? publishedAt;
@override final  DateTime? reviewedAt;
@override final  DateTime? updatedAt;
@override final  String? reviewedBy;
/// Credit shown under the article, e.g. "Text © 2026 Publisher".
@override final  String? creditLine;
/// Content source id; details are on the About screen.
@override final  String? sourceId;
/// When it happened or lived (Timeline).
@override final  ArticleWhen? when;
/// Where it is (Map).
@override final  ArticlePlace? place;
/// Typed links set on this article (How it connects).
 final  List<ArticleConnection> _connections;
/// Typed links set on this article (How it connects).
@override@JsonKey() List<ArticleConnection> get connections {
  if (_connections is EqualUnmodifiableListView) return _connections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_connections);
}


/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleCopyWith<_Article> get copyWith => __$ArticleCopyWithImpl<_Article>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Article&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.juniorSummary, juniorSummary) || other.juniorSummary == juniorSummary)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.missingLanguage, missingLanguage) || other.missingLanguage == missingLanguage)&&(identical(other.readingMinutes, readingMinutes) || other.readingMinutes == readingMinutes)&&(identical(other.hero, hero) || other.hero == hero)&&const DeepCollectionEquality().equals(other.sections, _sections)&&const DeepCollectionEquality().equals(other.keyFacts, _keyFacts)&&const DeepCollectionEquality().equals(other.relatedIds, _relatedIds)&&const DeepCollectionEquality().equals(other.sources, _sources)&&const DeepCollectionEquality().equals(other.glossary, _glossary)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.creditLine, creditLine) || other.creditLine == creditLine)&&(identical(other.sourceId, sourceId) || other.sourceId == sourceId)&&(identical(other.when, when) || other.when == when)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.connections, _connections));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,categoryId,summary,juniorSummary,contentType,subtitle,missingLanguage,readingMinutes,hero,const DeepCollectionEquality().hash(_sections),const DeepCollectionEquality().hash(_keyFacts),const DeepCollectionEquality().hash(_relatedIds),const DeepCollectionEquality().hash(_sources),const DeepCollectionEquality().hash(_glossary),publishedAt,reviewedAt,updatedAt,reviewedBy,creditLine,sourceId,when,place,const DeepCollectionEquality().hash(_connections)]);
}

@override
String toString() {
    return 'Article(id: $id, title: $title, categoryId: $categoryId, summary: $summary, juniorSummary: $juniorSummary, contentType: $contentType, subtitle: $subtitle, missingLanguage: $missingLanguage, readingMinutes: $readingMinutes, hero: $hero, sections: $sections, keyFacts: $keyFacts, relatedIds: $relatedIds, sources: $sources, glossary: $glossary, publishedAt: $publishedAt, reviewedAt: $reviewedAt, updatedAt: $updatedAt, reviewedBy: $reviewedBy, creditLine: $creditLine, sourceId: $sourceId, when: $when, place: $place, connections: $connections)';
}


}

/// @nodoc
abstract mixin class _$ArticleCopyWith<$Res> implements $ArticleCopyWith<$Res> {
  factory _$ArticleCopyWith(_Article value, $Res Function(_Article) _then) = __$ArticleCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String categoryId, String summary, String? juniorSummary, ContentType contentType, String? subtitle, String? missingLanguage, int readingMinutes, Illustration? hero, List<ArticleSection> sections, List<KeyFact> keyFacts, List<String> relatedIds, List<Source> sources, List<GlossaryTerm> glossary, DateTime? publishedAt, DateTime? reviewedAt, DateTime? updatedAt, String? reviewedBy, String? creditLine, String? sourceId, ArticleWhen? when, ArticlePlace? place, List<ArticleConnection> connections
});


@override $IllustrationCopyWith<$Res>? get hero;

}
/// @nodoc
class __$ArticleCopyWithImpl<$Res>
    implements _$ArticleCopyWith<$Res> {
  __$ArticleCopyWithImpl(this._self, this._then);

  final _Article _self;
  final $Res Function(_Article) _then;

/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? categoryId = null,Object? summary = null,Object? juniorSummary = freezed,Object? contentType = null,Object? subtitle = freezed,Object? missingLanguage = freezed,Object? readingMinutes = null,Object? hero = freezed,Object? sections = null,Object? keyFacts = null,Object? relatedIds = null,Object? sources = null,Object? glossary = null,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? updatedAt = freezed,Object? reviewedBy = freezed,Object? creditLine = freezed,Object? sourceId = freezed,Object? when = freezed,Object? place = freezed,Object? connections = null,}) {
  return _then(_Article(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,juniorSummary: freezed == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as String?,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as ContentType,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,missingLanguage: freezed == missingLanguage ? _self.missingLanguage : missingLanguage // ignore: cast_nullable_to_non_nullable
as String?,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: freezed == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as Illustration?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<ArticleSection>,keyFacts: null == keyFacts ? _self._keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFact>,relatedIds: null == relatedIds ? _self._relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,glossary: null == glossary ? _self._glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryTerm>,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,creditLine: freezed == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String?,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as ArticleWhen?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ArticlePlace?,connections: null == connections ? _self._connections : connections // ignore: cast_nullable_to_non_nullable
as List<ArticleConnection>,
  ));
}

/// Create a copy of Article
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IllustrationCopyWith<$Res>? get hero {
    if (_self.hero == null) {
    return null;
  }

  return $IllustrationCopyWith<$Res>(_self.hero!, (value) {
    return _then(_self.copyWith(hero: value));
  });
}
}

/// @nodoc
mixin _$Illustration {

 String? get imageUrl; String get altText; String? get credit; List<ImageLabel> get labels;
/// Create a copy of Illustration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IllustrationCopyWith<Illustration> get copyWith => _$IllustrationCopyWithImpl<Illustration>(this as Illustration, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Illustration;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Illustration&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.altText, _this.altText) || other.altText == _this.altText)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&const DeepCollectionEquality().equals(other.labels, _this.labels));
}


@override
int get hashCode {
  final _this = this as Illustration;
  return Object.hash(runtimeType,_this.imageUrl,_this.altText,_this.credit,const DeepCollectionEquality().hash(_this.labels));
}

@override
String toString() {
  final _this = this as Illustration;
  return 'Illustration(imageUrl: ${_this.imageUrl}, altText: ${_this.altText}, credit: ${_this.credit}, labels: ${_this.labels})';
}


}

/// @nodoc
abstract mixin class $IllustrationCopyWith<$Res>  {
  factory $IllustrationCopyWith(Illustration value, $Res Function(Illustration) _then) = _$IllustrationCopyWithImpl;
@useResult
$Res call({
 String? imageUrl, String altText, String? credit, List<ImageLabel> labels
});




}
/// @nodoc
class _$IllustrationCopyWithImpl<$Res>
    implements $IllustrationCopyWith<$Res> {
  _$IllustrationCopyWithImpl(this._self, this._then);

  final Illustration _self;
  final $Res Function(Illustration) _then;

/// Create a copy of Illustration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = freezed,Object? labels = null,}) {
  return _then(Illustration(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as String,credit: freezed == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as String?,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<ImageLabel>,
  ));
}

}


/// Adds pattern-matching-related methods to [Illustration].
extension IllustrationPatterns on Illustration {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Illustration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Illustration() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Illustration value)  $default,){
final _that = this;
switch (_that) {
case _Illustration():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Illustration value)?  $default,){
final _that = this;
switch (_that) {
case _Illustration() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabel> labels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Illustration() when $default != null:
return $default(_that.imageUrl,_that.altText,_that.credit,_that.labels);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabel> labels)  $default,) {final _that = this;
switch (_that) {
case _Illustration():
return $default(_that.imageUrl,_that.altText,_that.credit,_that.labels);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabel> labels)?  $default,) {final _that = this;
switch (_that) {
case _Illustration() when $default != null:
return $default(_that.imageUrl,_that.altText,_that.credit,_that.labels);case _:
  return null;

}
}

}

/// @nodoc


class _Illustration implements Illustration {
  const _Illustration({this.imageUrl, required this.altText, this.credit,  List<ImageLabel> labels = const []}): _labels = labels;
  

@override final  String? imageUrl;
@override final  String altText;
@override final  String? credit;
 final  List<ImageLabel> _labels;
@override@JsonKey() List<ImageLabel> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}


/// Create a copy of Illustration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IllustrationCopyWith<_Illustration> get copyWith => __$IllustrationCopyWithImpl<_Illustration>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Illustration&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.altText, altText) || other.altText == altText)&&(identical(other.credit, credit) || other.credit == credit)&&const DeepCollectionEquality().equals(other.labels, _labels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,imageUrl,altText,credit,const DeepCollectionEquality().hash(_labels));
}

@override
String toString() {
    return 'Illustration(imageUrl: $imageUrl, altText: $altText, credit: $credit, labels: $labels)';
}


}

/// @nodoc
abstract mixin class _$IllustrationCopyWith<$Res> implements $IllustrationCopyWith<$Res> {
  factory _$IllustrationCopyWith(_Illustration value, $Res Function(_Illustration) _then) = __$IllustrationCopyWithImpl;
@override @useResult
$Res call({
 String? imageUrl, String altText, String? credit, List<ImageLabel> labels
});




}
/// @nodoc
class __$IllustrationCopyWithImpl<$Res>
    implements _$IllustrationCopyWith<$Res> {
  __$IllustrationCopyWithImpl(this._self, this._then);

  final _Illustration _self;
  final $Res Function(_Illustration) _then;

/// Create a copy of Illustration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = freezed,Object? labels = null,}) {
  return _then(_Illustration(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as String,credit: freezed == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as String?,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<ImageLabel>,
  ));
}


}

/// @nodoc
mixin _$ImageLabel {

 String get text; double get x; double get y; String? get detail;
/// Create a copy of ImageLabel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageLabelCopyWith<ImageLabel> get copyWith => _$ImageLabelCopyWithImpl<ImageLabel>(this as ImageLabel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImageLabel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageLabel&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}


@override
int get hashCode {
  final _this = this as ImageLabel;
  return Object.hash(runtimeType,_this.text,_this.x,_this.y,_this.detail);
}

@override
String toString() {
  final _this = this as ImageLabel;
  return 'ImageLabel(text: ${_this.text}, x: ${_this.x}, y: ${_this.y}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $ImageLabelCopyWith<$Res>  {
  factory $ImageLabelCopyWith(ImageLabel value, $Res Function(ImageLabel) _then) = _$ImageLabelCopyWithImpl;
@useResult
$Res call({
 String text, double x, double y, String? detail
});




}
/// @nodoc
class _$ImageLabelCopyWithImpl<$Res>
    implements $ImageLabelCopyWith<$Res> {
  _$ImageLabelCopyWithImpl(this._self, this._then);

  final ImageLabel _self;
  final $Res Function(ImageLabel) _then;

/// Create a copy of ImageLabel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = freezed,}) {
  return _then(ImageLabel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageLabel].
extension ImageLabelPatterns on ImageLabel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageLabel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageLabel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageLabel value)  $default,){
final _that = this;
switch (_that) {
case _ImageLabel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageLabel value)?  $default,){
final _that = this;
switch (_that) {
case _ImageLabel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  double x,  double y,  String? detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageLabel() when $default != null:
return $default(_that.text,_that.x,_that.y,_that.detail);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  double x,  double y,  String? detail)  $default,) {final _that = this;
switch (_that) {
case _ImageLabel():
return $default(_that.text,_that.x,_that.y,_that.detail);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  double x,  double y,  String? detail)?  $default,) {final _that = this;
switch (_that) {
case _ImageLabel() when $default != null:
return $default(_that.text,_that.x,_that.y,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class _ImageLabel implements ImageLabel {
  const _ImageLabel({required this.text, required this.x, required this.y, this.detail});
  

@override final  String text;
@override final  double x;
@override final  double y;
@override final  String? detail;

/// Create a copy of ImageLabel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageLabelCopyWith<_ImageLabel> get copyWith => __$ImageLabelCopyWithImpl<_ImageLabel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageLabel&&(identical(other.text, text) || other.text == text)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,x,y,detail);
}

@override
String toString() {
    return 'ImageLabel(text: $text, x: $x, y: $y, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$ImageLabelCopyWith<$Res> implements $ImageLabelCopyWith<$Res> {
  factory _$ImageLabelCopyWith(_ImageLabel value, $Res Function(_ImageLabel) _then) = __$ImageLabelCopyWithImpl;
@override @useResult
$Res call({
 String text, double x, double y, String? detail
});




}
/// @nodoc
class __$ImageLabelCopyWithImpl<$Res>
    implements _$ImageLabelCopyWith<$Res> {
  __$ImageLabelCopyWithImpl(this._self, this._then);

  final _ImageLabel _self;
  final $Res Function(_ImageLabel) _then;

/// Create a copy of ImageLabel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = freezed,}) {
  return _then(_ImageLabel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ArticleSection {

 String get heading; String get body;/// Simpler text for younger readers; falls back to [body].
 String? get juniorBody;/// Numbered source markers in [body] / [juniorBody].
 List<Citation> get citations; List<Citation> get juniorCitations;/// Quotes, lists, tables, callouts, infoboxes and timelines after the text.
 List<ArticleBlock> get blocks;
/// Create a copy of ArticleSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleSectionCopyWith<ArticleSection> get copyWith => _$ArticleSectionCopyWithImpl<ArticleSection>(this as ArticleSection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ArticleSection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticleSection&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.juniorBody, _this.juniorBody) || other.juniorBody == _this.juniorBody)&&const DeepCollectionEquality().equals(other.citations, _this.citations)&&const DeepCollectionEquality().equals(other.juniorCitations, _this.juniorCitations)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks));
}


@override
int get hashCode {
  final _this = this as ArticleSection;
  return Object.hash(runtimeType,_this.heading,_this.body,_this.juniorBody,const DeepCollectionEquality().hash(_this.citations),const DeepCollectionEquality().hash(_this.juniorCitations),const DeepCollectionEquality().hash(_this.blocks));
}

@override
String toString() {
  final _this = this as ArticleSection;
  return 'ArticleSection(heading: ${_this.heading}, body: ${_this.body}, juniorBody: ${_this.juniorBody}, citations: ${_this.citations}, juniorCitations: ${_this.juniorCitations}, blocks: ${_this.blocks})';
}


}

/// @nodoc
abstract mixin class $ArticleSectionCopyWith<$Res>  {
  factory $ArticleSectionCopyWith(ArticleSection value, $Res Function(ArticleSection) _then) = _$ArticleSectionCopyWithImpl;
@useResult
$Res call({
 String heading, String body, String? juniorBody, List<Citation> citations, List<Citation> juniorCitations, List<ArticleBlock> blocks
});




}
/// @nodoc
class _$ArticleSectionCopyWithImpl<$Res>
    implements $ArticleSectionCopyWith<$Res> {
  _$ArticleSectionCopyWithImpl(this._self, this._then);

  final ArticleSection _self;
  final $Res Function(ArticleSection) _then;

/// Create a copy of ArticleSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heading = null,Object? body = null,Object? juniorBody = freezed,Object? citations = null,Object? juniorCitations = null,Object? blocks = null,}) {
  return _then(ArticleSection(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,juniorBody: freezed == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as String?,citations: null == citations ? _self.citations : citations // ignore: cast_nullable_to_non_nullable
as List<Citation>,juniorCitations: null == juniorCitations ? _self.juniorCitations : juniorCitations // ignore: cast_nullable_to_non_nullable
as List<Citation>,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<ArticleBlock>,
  ));
}

}


/// Adds pattern-matching-related methods to [ArticleSection].
extension ArticleSectionPatterns on ArticleSection {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArticleSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticleSection() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArticleSection value)  $default,){
final _that = this;
switch (_that) {
case _ArticleSection():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArticleSection value)?  $default,){
final _that = this;
switch (_that) {
case _ArticleSection() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String heading,  String body,  String? juniorBody,  List<Citation> citations,  List<Citation> juniorCitations,  List<ArticleBlock> blocks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticleSection() when $default != null:
return $default(_that.heading,_that.body,_that.juniorBody,_that.citations,_that.juniorCitations,_that.blocks);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String heading,  String body,  String? juniorBody,  List<Citation> citations,  List<Citation> juniorCitations,  List<ArticleBlock> blocks)  $default,) {final _that = this;
switch (_that) {
case _ArticleSection():
return $default(_that.heading,_that.body,_that.juniorBody,_that.citations,_that.juniorCitations,_that.blocks);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String heading,  String body,  String? juniorBody,  List<Citation> citations,  List<Citation> juniorCitations,  List<ArticleBlock> blocks)?  $default,) {final _that = this;
switch (_that) {
case _ArticleSection() when $default != null:
return $default(_that.heading,_that.body,_that.juniorBody,_that.citations,_that.juniorCitations,_that.blocks);case _:
  return null;

}
}

}

/// @nodoc


class _ArticleSection extends ArticleSection {
  const _ArticleSection({required this.heading, required this.body, this.juniorBody,  List<Citation> citations = const [],  List<Citation> juniorCitations = const [],  List<ArticleBlock> blocks = const []}): _citations = citations,_juniorCitations = juniorCitations,_blocks = blocks,super._();
  

@override final  String heading;
@override final  String body;
/// Simpler text for younger readers; falls back to [body].
@override final  String? juniorBody;
/// Numbered source markers in [body] / [juniorBody].
 final  List<Citation> _citations;
/// Numbered source markers in [body] / [juniorBody].
@override@JsonKey() List<Citation> get citations {
  if (_citations is EqualUnmodifiableListView) return _citations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_citations);
}

 final  List<Citation> _juniorCitations;
@override@JsonKey() List<Citation> get juniorCitations {
  if (_juniorCitations is EqualUnmodifiableListView) return _juniorCitations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_juniorCitations);
}

/// Quotes, lists, tables, callouts, infoboxes and timelines after the text.
 final  List<ArticleBlock> _blocks;
/// Quotes, lists, tables, callouts, infoboxes and timelines after the text.
@override@JsonKey() List<ArticleBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}


/// Create a copy of ArticleSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleSectionCopyWith<_ArticleSection> get copyWith => __$ArticleSectionCopyWithImpl<_ArticleSection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticleSection&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.body, body) || other.body == body)&&(identical(other.juniorBody, juniorBody) || other.juniorBody == juniorBody)&&const DeepCollectionEquality().equals(other.citations, _citations)&&const DeepCollectionEquality().equals(other.juniorCitations, _juniorCitations)&&const DeepCollectionEquality().equals(other.blocks, _blocks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,heading,body,juniorBody,const DeepCollectionEquality().hash(_citations),const DeepCollectionEquality().hash(_juniorCitations),const DeepCollectionEquality().hash(_blocks));
}

@override
String toString() {
    return 'ArticleSection(heading: $heading, body: $body, juniorBody: $juniorBody, citations: $citations, juniorCitations: $juniorCitations, blocks: $blocks)';
}


}

/// @nodoc
abstract mixin class _$ArticleSectionCopyWith<$Res> implements $ArticleSectionCopyWith<$Res> {
  factory _$ArticleSectionCopyWith(_ArticleSection value, $Res Function(_ArticleSection) _then) = __$ArticleSectionCopyWithImpl;
@override @useResult
$Res call({
 String heading, String body, String? juniorBody, List<Citation> citations, List<Citation> juniorCitations, List<ArticleBlock> blocks
});




}
/// @nodoc
class __$ArticleSectionCopyWithImpl<$Res>
    implements _$ArticleSectionCopyWith<$Res> {
  __$ArticleSectionCopyWithImpl(this._self, this._then);

  final _ArticleSection _self;
  final $Res Function(_ArticleSection) _then;

/// Create a copy of ArticleSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heading = null,Object? body = null,Object? juniorBody = freezed,Object? citations = null,Object? juniorCitations = null,Object? blocks = null,}) {
  return _then(_ArticleSection(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,juniorBody: freezed == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as String?,citations: null == citations ? _self._citations : citations // ignore: cast_nullable_to_non_nullable
as List<Citation>,juniorCitations: null == juniorCitations ? _self._juniorCitations : juniorCitations // ignore: cast_nullable_to_non_nullable
as List<Citation>,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<ArticleBlock>,
  ));
}


}

/// @nodoc
mixin _$GlossaryTerm {

 String get term; String get definition;
/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlossaryTermCopyWith<GlossaryTerm> get copyWith => _$GlossaryTermCopyWithImpl<GlossaryTerm>(this as GlossaryTerm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GlossaryTerm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlossaryTerm&&(identical(other.term, _this.term) || other.term == _this.term)&&(identical(other.definition, _this.definition) || other.definition == _this.definition));
}


@override
int get hashCode {
  final _this = this as GlossaryTerm;
  return Object.hash(runtimeType,_this.term,_this.definition);
}

@override
String toString() {
  final _this = this as GlossaryTerm;
  return 'GlossaryTerm(term: ${_this.term}, definition: ${_this.definition})';
}


}

/// @nodoc
abstract mixin class $GlossaryTermCopyWith<$Res>  {
  factory $GlossaryTermCopyWith(GlossaryTerm value, $Res Function(GlossaryTerm) _then) = _$GlossaryTermCopyWithImpl;
@useResult
$Res call({
 String term, String definition
});




}
/// @nodoc
class _$GlossaryTermCopyWithImpl<$Res>
    implements $GlossaryTermCopyWith<$Res> {
  _$GlossaryTermCopyWithImpl(this._self, this._then);

  final GlossaryTerm _self;
  final $Res Function(GlossaryTerm) _then;

/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? term = null,Object? definition = null,}) {
  return _then(GlossaryTerm(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GlossaryTerm].
extension GlossaryTermPatterns on GlossaryTerm {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlossaryTerm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlossaryTerm value)  $default,){
final _that = this;
switch (_that) {
case _GlossaryTerm():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlossaryTerm value)?  $default,){
final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String term,  String definition)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that.term,_that.definition);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String term,  String definition)  $default,) {final _that = this;
switch (_that) {
case _GlossaryTerm():
return $default(_that.term,_that.definition);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String term,  String definition)?  $default,) {final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that.term,_that.definition);case _:
  return null;

}
}

}

/// @nodoc


class _GlossaryTerm implements GlossaryTerm {
  const _GlossaryTerm({required this.term, required this.definition});
  

@override final  String term;
@override final  String definition;

/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlossaryTermCopyWith<_GlossaryTerm> get copyWith => __$GlossaryTermCopyWithImpl<_GlossaryTerm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlossaryTerm&&(identical(other.term, term) || other.term == term)&&(identical(other.definition, definition) || other.definition == definition));
}


@override
int get hashCode {
    return Object.hash(runtimeType,term,definition);
}

@override
String toString() {
    return 'GlossaryTerm(term: $term, definition: $definition)';
}


}

/// @nodoc
abstract mixin class _$GlossaryTermCopyWith<$Res> implements $GlossaryTermCopyWith<$Res> {
  factory _$GlossaryTermCopyWith(_GlossaryTerm value, $Res Function(_GlossaryTerm) _then) = __$GlossaryTermCopyWithImpl;
@override @useResult
$Res call({
 String term, String definition
});




}
/// @nodoc
class __$GlossaryTermCopyWithImpl<$Res>
    implements _$GlossaryTermCopyWith<$Res> {
  __$GlossaryTermCopyWithImpl(this._self, this._then);

  final _GlossaryTerm _self;
  final $Res Function(_GlossaryTerm) _then;

/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? term = null,Object? definition = null,}) {
  return _then(_GlossaryTerm(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$KeyFact {

 String get label; String get value;
/// Create a copy of KeyFact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyFactCopyWith<KeyFact> get copyWith => _$KeyFactCopyWithImpl<KeyFact>(this as KeyFact, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KeyFact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyFact&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value));
}


@override
int get hashCode {
  final _this = this as KeyFact;
  return Object.hash(runtimeType,_this.label,_this.value);
}

@override
String toString() {
  final _this = this as KeyFact;
  return 'KeyFact(label: ${_this.label}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $KeyFactCopyWith<$Res>  {
  factory $KeyFactCopyWith(KeyFact value, $Res Function(KeyFact) _then) = _$KeyFactCopyWithImpl;
@useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class _$KeyFactCopyWithImpl<$Res>
    implements $KeyFactCopyWith<$Res> {
  _$KeyFactCopyWithImpl(this._self, this._then);

  final KeyFact _self;
  final $Res Function(KeyFact) _then;

/// Create a copy of KeyFact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,}) {
  return _then(KeyFact(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [KeyFact].
extension KeyFactPatterns on KeyFact {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyFact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyFact() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyFact value)  $default,){
final _that = this;
switch (_that) {
case _KeyFact():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyFact value)?  $default,){
final _that = this;
switch (_that) {
case _KeyFact() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeyFact() when $default != null:
return $default(_that.label,_that.value);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String value)  $default,) {final _that = this;
switch (_that) {
case _KeyFact():
return $default(_that.label,_that.value);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String value)?  $default,) {final _that = this;
switch (_that) {
case _KeyFact() when $default != null:
return $default(_that.label,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _KeyFact implements KeyFact {
  const _KeyFact({required this.label, required this.value});
  

@override final  String label;
@override final  String value;

/// Create a copy of KeyFact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyFactCopyWith<_KeyFact> get copyWith => __$KeyFactCopyWithImpl<_KeyFact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyFact&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,value);
}

@override
String toString() {
    return 'KeyFact(label: $label, value: $value)';
}


}

/// @nodoc
abstract mixin class _$KeyFactCopyWith<$Res> implements $KeyFactCopyWith<$Res> {
  factory _$KeyFactCopyWith(_KeyFact value, $Res Function(_KeyFact) _then) = __$KeyFactCopyWithImpl;
@override @useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class __$KeyFactCopyWithImpl<$Res>
    implements _$KeyFactCopyWith<$Res> {
  __$KeyFactCopyWithImpl(this._self, this._then);

  final _KeyFact _self;
  final $Res Function(_KeyFact) _then;

/// Create a copy of KeyFact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,}) {
  return _then(_KeyFact(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Source {

 String get title; String? get url; String? get id;
/// Create a copy of Source
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceCopyWith<Source> get copyWith => _$SourceCopyWithImpl<Source>(this as Source, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Source;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Source&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as Source;
  return Object.hash(runtimeType,_this.title,_this.url,_this.id);
}

@override
String toString() {
  final _this = this as Source;
  return 'Source(title: ${_this.title}, url: ${_this.url}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SourceCopyWith<$Res>  {
  factory $SourceCopyWith(Source value, $Res Function(Source) _then) = _$SourceCopyWithImpl;
@useResult
$Res call({
 String title, String? url, String? id
});




}
/// @nodoc
class _$SourceCopyWithImpl<$Res>
    implements $SourceCopyWith<$Res> {
  _$SourceCopyWithImpl(this._self, this._then);

  final Source _self;
  final $Res Function(Source) _then;

/// Create a copy of Source
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? url = freezed,Object? id = freezed,}) {
  return _then(Source(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Source].
extension SourcePatterns on Source {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Source value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Source() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Source value)  $default,){
final _that = this;
switch (_that) {
case _Source():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Source value)?  $default,){
final _that = this;
switch (_that) {
case _Source() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? url,  String? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Source() when $default != null:
return $default(_that.title,_that.url,_that.id);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? url,  String? id)  $default,) {final _that = this;
switch (_that) {
case _Source():
return $default(_that.title,_that.url,_that.id);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? url,  String? id)?  $default,) {final _that = this;
switch (_that) {
case _Source() when $default != null:
return $default(_that.title,_that.url,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _Source implements Source {
  const _Source({required this.title, this.url, this.id});
  

@override final  String title;
@override final  String? url;
@override final  String? id;

/// Create a copy of Source
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceCopyWith<_Source> get copyWith => __$SourceCopyWithImpl<_Source>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Source&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,url,id);
}

@override
String toString() {
    return 'Source(title: $title, url: $url, id: $id)';
}


}

/// @nodoc
abstract mixin class _$SourceCopyWith<$Res> implements $SourceCopyWith<$Res> {
  factory _$SourceCopyWith(_Source value, $Res Function(_Source) _then) = __$SourceCopyWithImpl;
@override @useResult
$Res call({
 String title, String? url, String? id
});




}
/// @nodoc
class __$SourceCopyWithImpl<$Res>
    implements _$SourceCopyWith<$Res> {
  __$SourceCopyWithImpl(this._self, this._then);

  final _Source _self;
  final $Res Function(_Source) _then;

/// Create a copy of Source
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? url = freezed,Object? id = freezed,}) {
  return _then(_Source(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
