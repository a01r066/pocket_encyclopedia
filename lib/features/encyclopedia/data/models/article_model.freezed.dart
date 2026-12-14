// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'article_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ArticleModel {

 String get id; String get title; String get categoryId; String get summary; String? get juniorSummary;/// article, person, place, event, concept, organization or species.
 String get contentType;/// One line under the title ("Built about 4,500 years ago in Egypt").
 String? get subtitle;/// Set when the reader's language was asked for but the article isn't
/// fully translated, so this is the English version.
 String? get missingLanguage; String get status; int get readingMinutes; IllustrationModel? get hero; List<ArticleSectionModel> get sections; List<KeyFactModel> get keyFacts; List<String> get relatedIds; List<SourceModel> get sources; List<GlossaryTermModel> get glossary;/// Lower-case, singular keywords used by search (see SearchQuery).
 List<String> get searchTerms;@TimestampConverter() DateTime? get publishedAt;@TimestampConverter() DateTime? get reviewedAt;/// Last staff or import write (Explore → Recently updated).
@TimestampConverter() DateTime? get updatedAt; String? get reviewedBy;/// Who to credit for the text and pictures (from the content package).
 String? get creditLine;/// `contentSources/{sourceId}` this article was imported from.
 String? get sourceId;/// {start, end?, label?}: years, negative for BCE (Timeline).
 Map<String, dynamic>? get when;/// {lat, lng, label?} (Map).
 Map<String, dynamic>? get place;/// [{type, articleId}] (How it connects). The portal also writes
/// `connectionIds` so the other side can find the link.
 List<Map<String, dynamic>> get connections;
/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleModelCopyWith<ArticleModel> get copyWith => _$ArticleModelCopyWithImpl<ArticleModel>(this as ArticleModel, _$identity);

  /// Serializes this ArticleModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ArticleModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticleModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.juniorSummary, _this.juniorSummary) || other.juniorSummary == _this.juniorSummary)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.missingLanguage, _this.missingLanguage) || other.missingLanguage == _this.missingLanguage)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.readingMinutes, _this.readingMinutes) || other.readingMinutes == _this.readingMinutes)&&(identical(other.hero, _this.hero) || other.hero == _this.hero)&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.keyFacts, _this.keyFacts)&&const DeepCollectionEquality().equals(other.relatedIds, _this.relatedIds)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&const DeepCollectionEquality().equals(other.glossary, _this.glossary)&&const DeepCollectionEquality().equals(other.searchTerms, _this.searchTerms)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.reviewedBy, _this.reviewedBy) || other.reviewedBy == _this.reviewedBy)&&(identical(other.creditLine, _this.creditLine) || other.creditLine == _this.creditLine)&&(identical(other.sourceId, _this.sourceId) || other.sourceId == _this.sourceId)&&const DeepCollectionEquality().equals(other.when, _this.when)&&const DeepCollectionEquality().equals(other.place, _this.place)&&const DeepCollectionEquality().equals(other.connections, _this.connections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ArticleModel;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.categoryId,_this.summary,_this.juniorSummary,_this.contentType,_this.subtitle,_this.missingLanguage,_this.status,_this.readingMinutes,_this.hero,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.keyFacts),const DeepCollectionEquality().hash(_this.relatedIds),const DeepCollectionEquality().hash(_this.sources),const DeepCollectionEquality().hash(_this.glossary),const DeepCollectionEquality().hash(_this.searchTerms),_this.publishedAt,_this.reviewedAt,_this.updatedAt,_this.reviewedBy,_this.creditLine,_this.sourceId,const DeepCollectionEquality().hash(_this.when),const DeepCollectionEquality().hash(_this.place),const DeepCollectionEquality().hash(_this.connections)]);
}

@override
String toString() {
  final _this = this as ArticleModel;
  return 'ArticleModel(id: ${_this.id}, title: ${_this.title}, categoryId: ${_this.categoryId}, summary: ${_this.summary}, juniorSummary: ${_this.juniorSummary}, contentType: ${_this.contentType}, subtitle: ${_this.subtitle}, missingLanguage: ${_this.missingLanguage}, status: ${_this.status}, readingMinutes: ${_this.readingMinutes}, hero: ${_this.hero}, sections: ${_this.sections}, keyFacts: ${_this.keyFacts}, relatedIds: ${_this.relatedIds}, sources: ${_this.sources}, glossary: ${_this.glossary}, searchTerms: ${_this.searchTerms}, publishedAt: ${_this.publishedAt}, reviewedAt: ${_this.reviewedAt}, updatedAt: ${_this.updatedAt}, reviewedBy: ${_this.reviewedBy}, creditLine: ${_this.creditLine}, sourceId: ${_this.sourceId}, when: ${_this.when}, place: ${_this.place}, connections: ${_this.connections})';
}


}

/// @nodoc
abstract mixin class $ArticleModelCopyWith<$Res>  {
  factory $ArticleModelCopyWith(ArticleModel value, $Res Function(ArticleModel) _then) = _$ArticleModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String categoryId, String summary, String? juniorSummary, String contentType, String? subtitle, String? missingLanguage, String status, int readingMinutes, IllustrationModel? hero, List<ArticleSectionModel> sections, List<KeyFactModel> keyFacts, List<String> relatedIds, List<SourceModel> sources, List<GlossaryTermModel> glossary, List<String> searchTerms,@TimestampConverter() DateTime? publishedAt,@TimestampConverter() DateTime? reviewedAt,@TimestampConverter() DateTime? updatedAt, String? reviewedBy, String? creditLine, String? sourceId, Map<String, dynamic>? when, Map<String, dynamic>? place, List<Map<String, dynamic>> connections
});


$IllustrationModelCopyWith<$Res>? get hero;

}
/// @nodoc
class _$ArticleModelCopyWithImpl<$Res>
    implements $ArticleModelCopyWith<$Res> {
  _$ArticleModelCopyWithImpl(this._self, this._then);

  final ArticleModel _self;
  final $Res Function(ArticleModel) _then;

/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? categoryId = null,Object? summary = null,Object? juniorSummary = freezed,Object? contentType = null,Object? subtitle = freezed,Object? missingLanguage = freezed,Object? status = null,Object? readingMinutes = null,Object? hero = freezed,Object? sections = null,Object? keyFacts = null,Object? relatedIds = null,Object? sources = null,Object? glossary = null,Object? searchTerms = null,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? updatedAt = freezed,Object? reviewedBy = freezed,Object? creditLine = freezed,Object? sourceId = freezed,Object? when = freezed,Object? place = freezed,Object? connections = null,}) {
  return _then(ArticleModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,juniorSummary: freezed == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as String?,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,missingLanguage: freezed == missingLanguage ? _self.missingLanguage : missingLanguage // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: freezed == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as IllustrationModel?,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<ArticleSectionModel>,keyFacts: null == keyFacts ? _self.keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFactModel>,relatedIds: null == relatedIds ? _self.relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceModel>,glossary: null == glossary ? _self.glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryTermModel>,searchTerms: null == searchTerms ? _self.searchTerms : searchTerms // ignore: cast_nullable_to_non_nullable
as List<String>,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,creditLine: freezed == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String?,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}
/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IllustrationModelCopyWith<$Res>? get hero {
    if (_self.hero == null) {
    return null;
  }

  return $IllustrationModelCopyWith<$Res>(_self.hero!, (value) {
    return _then(_self.copyWith(hero: value));
  });
}
}


/// Adds pattern-matching-related methods to [ArticleModel].
extension ArticleModelPatterns on ArticleModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArticleModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticleModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArticleModel value)  $default,){
final _that = this;
switch (_that) {
case _ArticleModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArticleModel value)?  $default,){
final _that = this;
switch (_that) {
case _ArticleModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  String contentType,  String? subtitle,  String? missingLanguage,  String status,  int readingMinutes,  IllustrationModel? hero,  List<ArticleSectionModel> sections,  List<KeyFactModel> keyFacts,  List<String> relatedIds,  List<SourceModel> sources,  List<GlossaryTermModel> glossary,  List<String> searchTerms, @TimestampConverter()  DateTime? publishedAt, @TimestampConverter()  DateTime? reviewedAt, @TimestampConverter()  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  Map<String, dynamic>? when,  Map<String, dynamic>? place,  List<Map<String, dynamic>> connections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticleModel() when $default != null:
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.status,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.searchTerms,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  String contentType,  String? subtitle,  String? missingLanguage,  String status,  int readingMinutes,  IllustrationModel? hero,  List<ArticleSectionModel> sections,  List<KeyFactModel> keyFacts,  List<String> relatedIds,  List<SourceModel> sources,  List<GlossaryTermModel> glossary,  List<String> searchTerms, @TimestampConverter()  DateTime? publishedAt, @TimestampConverter()  DateTime? reviewedAt, @TimestampConverter()  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  Map<String, dynamic>? when,  Map<String, dynamic>? place,  List<Map<String, dynamic>> connections)  $default,) {final _that = this;
switch (_that) {
case _ArticleModel():
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.status,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.searchTerms,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String categoryId,  String summary,  String? juniorSummary,  String contentType,  String? subtitle,  String? missingLanguage,  String status,  int readingMinutes,  IllustrationModel? hero,  List<ArticleSectionModel> sections,  List<KeyFactModel> keyFacts,  List<String> relatedIds,  List<SourceModel> sources,  List<GlossaryTermModel> glossary,  List<String> searchTerms, @TimestampConverter()  DateTime? publishedAt, @TimestampConverter()  DateTime? reviewedAt, @TimestampConverter()  DateTime? updatedAt,  String? reviewedBy,  String? creditLine,  String? sourceId,  Map<String, dynamic>? when,  Map<String, dynamic>? place,  List<Map<String, dynamic>> connections)?  $default,) {final _that = this;
switch (_that) {
case _ArticleModel() when $default != null:
return $default(_that.id,_that.title,_that.categoryId,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.missingLanguage,_that.status,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.relatedIds,_that.sources,_that.glossary,_that.searchTerms,_that.publishedAt,_that.reviewedAt,_that.updatedAt,_that.reviewedBy,_that.creditLine,_that.sourceId,_that.when,_that.place,_that.connections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ArticleModel extends ArticleModel {
  const _ArticleModel({required this.id, required this.title, required this.categoryId, this.summary = '', this.juniorSummary, this.contentType = 'article', this.subtitle, this.missingLanguage, this.status = 'draft', this.readingMinutes = 3, this.hero,  List<ArticleSectionModel> sections = const [],  List<KeyFactModel> keyFacts = const [],  List<String> relatedIds = const [],  List<SourceModel> sources = const [],  List<GlossaryTermModel> glossary = const [],  List<String> searchTerms = const [], @TimestampConverter() this.publishedAt, @TimestampConverter() this.reviewedAt, @TimestampConverter() this.updatedAt, this.reviewedBy, this.creditLine, this.sourceId,  Map<String, dynamic>? when,  Map<String, dynamic>? place,  List<Map<String, dynamic>> connections = const []}): _sections = sections,_keyFacts = keyFacts,_relatedIds = relatedIds,_sources = sources,_glossary = glossary,_searchTerms = searchTerms,_when = when,_place = place,_connections = connections,super._();
  factory _ArticleModel.fromJson(Map<String, dynamic> json) => _$ArticleModelFromJson(json);

@override final  String id;
@override final  String title;
@override final  String categoryId;
@override@JsonKey() final  String summary;
@override final  String? juniorSummary;
/// article, person, place, event, concept, organization or species.
@override@JsonKey() final  String contentType;
/// One line under the title ("Built about 4,500 years ago in Egypt").
@override final  String? subtitle;
/// Set when the reader's language was asked for but the article isn't
/// fully translated, so this is the English version.
@override final  String? missingLanguage;
@override@JsonKey() final  String status;
@override@JsonKey() final  int readingMinutes;
@override final  IllustrationModel? hero;
 final  List<ArticleSectionModel> _sections;
@override@JsonKey() List<ArticleSectionModel> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  List<KeyFactModel> _keyFacts;
@override@JsonKey() List<KeyFactModel> get keyFacts {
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

 final  List<SourceModel> _sources;
@override@JsonKey() List<SourceModel> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

 final  List<GlossaryTermModel> _glossary;
@override@JsonKey() List<GlossaryTermModel> get glossary {
  if (_glossary is EqualUnmodifiableListView) return _glossary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_glossary);
}

/// Lower-case, singular keywords used by search (see SearchQuery).
 final  List<String> _searchTerms;
/// Lower-case, singular keywords used by search (see SearchQuery).
@override@JsonKey() List<String> get searchTerms {
  if (_searchTerms is EqualUnmodifiableListView) return _searchTerms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_searchTerms);
}

@override@TimestampConverter() final  DateTime? publishedAt;
@override@TimestampConverter() final  DateTime? reviewedAt;
/// Last staff or import write (Explore → Recently updated).
@override@TimestampConverter() final  DateTime? updatedAt;
@override final  String? reviewedBy;
/// Who to credit for the text and pictures (from the content package).
@override final  String? creditLine;
/// `contentSources/{sourceId}` this article was imported from.
@override final  String? sourceId;
/// {start, end?, label?}: years, negative for BCE (Timeline).
 final  Map<String, dynamic>? _when;
/// {start, end?, label?}: years, negative for BCE (Timeline).
@override Map<String, dynamic>? get when {
  final value = _when;
  if (value == null) return null;
  if (_when is EqualUnmodifiableMapView) return _when;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// {lat, lng, label?} (Map).
 final  Map<String, dynamic>? _place;
/// {lat, lng, label?} (Map).
@override Map<String, dynamic>? get place {
  final value = _place;
  if (value == null) return null;
  if (_place is EqualUnmodifiableMapView) return _place;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// [{type, articleId}] (How it connects). The portal also writes
/// `connectionIds` so the other side can find the link.
 final  List<Map<String, dynamic>> _connections;
/// [{type, articleId}] (How it connects). The portal also writes
/// `connectionIds` so the other side can find the link.
@override@JsonKey() List<Map<String, dynamic>> get connections {
  if (_connections is EqualUnmodifiableListView) return _connections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_connections);
}


/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleModelCopyWith<_ArticleModel> get copyWith => __$ArticleModelCopyWithImpl<_ArticleModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ArticleModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticleModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.juniorSummary, juniorSummary) || other.juniorSummary == juniorSummary)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.missingLanguage, missingLanguage) || other.missingLanguage == missingLanguage)&&(identical(other.status, status) || other.status == status)&&(identical(other.readingMinutes, readingMinutes) || other.readingMinutes == readingMinutes)&&(identical(other.hero, hero) || other.hero == hero)&&const DeepCollectionEquality().equals(other.sections, _sections)&&const DeepCollectionEquality().equals(other.keyFacts, _keyFacts)&&const DeepCollectionEquality().equals(other.relatedIds, _relatedIds)&&const DeepCollectionEquality().equals(other.sources, _sources)&&const DeepCollectionEquality().equals(other.glossary, _glossary)&&const DeepCollectionEquality().equals(other.searchTerms, _searchTerms)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.creditLine, creditLine) || other.creditLine == creditLine)&&(identical(other.sourceId, sourceId) || other.sourceId == sourceId)&&const DeepCollectionEquality().equals(other.when, _when)&&const DeepCollectionEquality().equals(other.place, _place)&&const DeepCollectionEquality().equals(other.connections, _connections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,categoryId,summary,juniorSummary,contentType,subtitle,missingLanguage,status,readingMinutes,hero,const DeepCollectionEquality().hash(_sections),const DeepCollectionEquality().hash(_keyFacts),const DeepCollectionEquality().hash(_relatedIds),const DeepCollectionEquality().hash(_sources),const DeepCollectionEquality().hash(_glossary),const DeepCollectionEquality().hash(_searchTerms),publishedAt,reviewedAt,updatedAt,reviewedBy,creditLine,sourceId,const DeepCollectionEquality().hash(_when),const DeepCollectionEquality().hash(_place),const DeepCollectionEquality().hash(_connections)]);
}

@override
String toString() {
    return 'ArticleModel(id: $id, title: $title, categoryId: $categoryId, summary: $summary, juniorSummary: $juniorSummary, contentType: $contentType, subtitle: $subtitle, missingLanguage: $missingLanguage, status: $status, readingMinutes: $readingMinutes, hero: $hero, sections: $sections, keyFacts: $keyFacts, relatedIds: $relatedIds, sources: $sources, glossary: $glossary, searchTerms: $searchTerms, publishedAt: $publishedAt, reviewedAt: $reviewedAt, updatedAt: $updatedAt, reviewedBy: $reviewedBy, creditLine: $creditLine, sourceId: $sourceId, when: $when, place: $place, connections: $connections)';
}


}

/// @nodoc
abstract mixin class _$ArticleModelCopyWith<$Res> implements $ArticleModelCopyWith<$Res> {
  factory _$ArticleModelCopyWith(_ArticleModel value, $Res Function(_ArticleModel) _then) = __$ArticleModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String categoryId, String summary, String? juniorSummary, String contentType, String? subtitle, String? missingLanguage, String status, int readingMinutes, IllustrationModel? hero, List<ArticleSectionModel> sections, List<KeyFactModel> keyFacts, List<String> relatedIds, List<SourceModel> sources, List<GlossaryTermModel> glossary, List<String> searchTerms,@TimestampConverter() DateTime? publishedAt,@TimestampConverter() DateTime? reviewedAt,@TimestampConverter() DateTime? updatedAt, String? reviewedBy, String? creditLine, String? sourceId, Map<String, dynamic>? when, Map<String, dynamic>? place, List<Map<String, dynamic>> connections
});


@override $IllustrationModelCopyWith<$Res>? get hero;

}
/// @nodoc
class __$ArticleModelCopyWithImpl<$Res>
    implements _$ArticleModelCopyWith<$Res> {
  __$ArticleModelCopyWithImpl(this._self, this._then);

  final _ArticleModel _self;
  final $Res Function(_ArticleModel) _then;

/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? categoryId = null,Object? summary = null,Object? juniorSummary = freezed,Object? contentType = null,Object? subtitle = freezed,Object? missingLanguage = freezed,Object? status = null,Object? readingMinutes = null,Object? hero = freezed,Object? sections = null,Object? keyFacts = null,Object? relatedIds = null,Object? sources = null,Object? glossary = null,Object? searchTerms = null,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? updatedAt = freezed,Object? reviewedBy = freezed,Object? creditLine = freezed,Object? sourceId = freezed,Object? when = freezed,Object? place = freezed,Object? connections = null,}) {
  return _then(_ArticleModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,juniorSummary: freezed == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as String?,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,missingLanguage: freezed == missingLanguage ? _self.missingLanguage : missingLanguage // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: freezed == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as IllustrationModel?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<ArticleSectionModel>,keyFacts: null == keyFacts ? _self._keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFactModel>,relatedIds: null == relatedIds ? _self._relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceModel>,glossary: null == glossary ? _self._glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryTermModel>,searchTerms: null == searchTerms ? _self._searchTerms : searchTerms // ignore: cast_nullable_to_non_nullable
as List<String>,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,creditLine: freezed == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String?,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,when: freezed == when ? _self._when : when // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,place: freezed == place ? _self._place : place // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,connections: null == connections ? _self._connections : connections // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

/// Create a copy of ArticleModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IllustrationModelCopyWith<$Res>? get hero {
    if (_self.hero == null) {
    return null;
  }

  return $IllustrationModelCopyWith<$Res>(_self.hero!, (value) {
    return _then(_self.copyWith(hero: value));
  });
}
}


/// @nodoc
mixin _$IllustrationModel {

 String? get imageUrl; String get altText; String? get credit; List<ImageLabelModel> get labels;
/// Create a copy of IllustrationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IllustrationModelCopyWith<IllustrationModel> get copyWith => _$IllustrationModelCopyWithImpl<IllustrationModel>(this as IllustrationModel, _$identity);

  /// Serializes this IllustrationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IllustrationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IllustrationModel&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.altText, _this.altText) || other.altText == _this.altText)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&const DeepCollectionEquality().equals(other.labels, _this.labels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IllustrationModel;
  return Object.hash(runtimeType,_this.imageUrl,_this.altText,_this.credit,const DeepCollectionEquality().hash(_this.labels));
}

@override
String toString() {
  final _this = this as IllustrationModel;
  return 'IllustrationModel(imageUrl: ${_this.imageUrl}, altText: ${_this.altText}, credit: ${_this.credit}, labels: ${_this.labels})';
}


}

/// @nodoc
abstract mixin class $IllustrationModelCopyWith<$Res>  {
  factory $IllustrationModelCopyWith(IllustrationModel value, $Res Function(IllustrationModel) _then) = _$IllustrationModelCopyWithImpl;
@useResult
$Res call({
 String? imageUrl, String altText, String? credit, List<ImageLabelModel> labels
});




}
/// @nodoc
class _$IllustrationModelCopyWithImpl<$Res>
    implements $IllustrationModelCopyWith<$Res> {
  _$IllustrationModelCopyWithImpl(this._self, this._then);

  final IllustrationModel _self;
  final $Res Function(IllustrationModel) _then;

/// Create a copy of IllustrationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = freezed,Object? labels = null,}) {
  return _then(IllustrationModel(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as String,credit: freezed == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as String?,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<ImageLabelModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [IllustrationModel].
extension IllustrationModelPatterns on IllustrationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IllustrationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IllustrationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IllustrationModel value)  $default,){
final _that = this;
switch (_that) {
case _IllustrationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IllustrationModel value)?  $default,){
final _that = this;
switch (_that) {
case _IllustrationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabelModel> labels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IllustrationModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabelModel> labels)  $default,) {final _that = this;
switch (_that) {
case _IllustrationModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? imageUrl,  String altText,  String? credit,  List<ImageLabelModel> labels)?  $default,) {final _that = this;
switch (_that) {
case _IllustrationModel() when $default != null:
return $default(_that.imageUrl,_that.altText,_that.credit,_that.labels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IllustrationModel extends IllustrationModel {
  const _IllustrationModel({this.imageUrl, this.altText = '', this.credit,  List<ImageLabelModel> labels = const []}): _labels = labels,super._();
  factory _IllustrationModel.fromJson(Map<String, dynamic> json) => _$IllustrationModelFromJson(json);

@override final  String? imageUrl;
@override@JsonKey() final  String altText;
@override final  String? credit;
 final  List<ImageLabelModel> _labels;
@override@JsonKey() List<ImageLabelModel> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}


/// Create a copy of IllustrationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IllustrationModelCopyWith<_IllustrationModel> get copyWith => __$IllustrationModelCopyWithImpl<_IllustrationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IllustrationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IllustrationModel&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.altText, altText) || other.altText == altText)&&(identical(other.credit, credit) || other.credit == credit)&&const DeepCollectionEquality().equals(other.labels, _labels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,imageUrl,altText,credit,const DeepCollectionEquality().hash(_labels));
}

@override
String toString() {
    return 'IllustrationModel(imageUrl: $imageUrl, altText: $altText, credit: $credit, labels: $labels)';
}


}

/// @nodoc
abstract mixin class _$IllustrationModelCopyWith<$Res> implements $IllustrationModelCopyWith<$Res> {
  factory _$IllustrationModelCopyWith(_IllustrationModel value, $Res Function(_IllustrationModel) _then) = __$IllustrationModelCopyWithImpl;
@override @useResult
$Res call({
 String? imageUrl, String altText, String? credit, List<ImageLabelModel> labels
});




}
/// @nodoc
class __$IllustrationModelCopyWithImpl<$Res>
    implements _$IllustrationModelCopyWith<$Res> {
  __$IllustrationModelCopyWithImpl(this._self, this._then);

  final _IllustrationModel _self;
  final $Res Function(_IllustrationModel) _then;

/// Create a copy of IllustrationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = freezed,Object? labels = null,}) {
  return _then(_IllustrationModel(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as String,credit: freezed == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as String?,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<ImageLabelModel>,
  ));
}


}


/// @nodoc
mixin _$ImageLabelModel {

 String get text; double get x; double get y; String? get detail;
/// Create a copy of ImageLabelModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageLabelModelCopyWith<ImageLabelModel> get copyWith => _$ImageLabelModelCopyWithImpl<ImageLabelModel>(this as ImageLabelModel, _$identity);

  /// Serializes this ImageLabelModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImageLabelModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageLabelModel&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageLabelModel;
  return Object.hash(runtimeType,_this.text,_this.x,_this.y,_this.detail);
}

@override
String toString() {
  final _this = this as ImageLabelModel;
  return 'ImageLabelModel(text: ${_this.text}, x: ${_this.x}, y: ${_this.y}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $ImageLabelModelCopyWith<$Res>  {
  factory $ImageLabelModelCopyWith(ImageLabelModel value, $Res Function(ImageLabelModel) _then) = _$ImageLabelModelCopyWithImpl;
@useResult
$Res call({
 String text, double x, double y, String? detail
});




}
/// @nodoc
class _$ImageLabelModelCopyWithImpl<$Res>
    implements $ImageLabelModelCopyWith<$Res> {
  _$ImageLabelModelCopyWithImpl(this._self, this._then);

  final ImageLabelModel _self;
  final $Res Function(ImageLabelModel) _then;

/// Create a copy of ImageLabelModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = freezed,}) {
  return _then(ImageLabelModel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageLabelModel].
extension ImageLabelModelPatterns on ImageLabelModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageLabelModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageLabelModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageLabelModel value)  $default,){
final _that = this;
switch (_that) {
case _ImageLabelModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageLabelModel value)?  $default,){
final _that = this;
switch (_that) {
case _ImageLabelModel() when $default != null:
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
case _ImageLabelModel() when $default != null:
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
case _ImageLabelModel():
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
case _ImageLabelModel() when $default != null:
return $default(_that.text,_that.x,_that.y,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImageLabelModel extends ImageLabelModel {
  const _ImageLabelModel({required this.text, required this.x, required this.y, this.detail}): super._();
  factory _ImageLabelModel.fromJson(Map<String, dynamic> json) => _$ImageLabelModelFromJson(json);

@override final  String text;
@override final  double x;
@override final  double y;
@override final  String? detail;

/// Create a copy of ImageLabelModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageLabelModelCopyWith<_ImageLabelModel> get copyWith => __$ImageLabelModelCopyWithImpl<_ImageLabelModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageLabelModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageLabelModel&&(identical(other.text, text) || other.text == text)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,x,y,detail);
}

@override
String toString() {
    return 'ImageLabelModel(text: $text, x: $x, y: $y, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$ImageLabelModelCopyWith<$Res> implements $ImageLabelModelCopyWith<$Res> {
  factory _$ImageLabelModelCopyWith(_ImageLabelModel value, $Res Function(_ImageLabelModel) _then) = __$ImageLabelModelCopyWithImpl;
@override @useResult
$Res call({
 String text, double x, double y, String? detail
});




}
/// @nodoc
class __$ImageLabelModelCopyWithImpl<$Res>
    implements _$ImageLabelModelCopyWith<$Res> {
  __$ImageLabelModelCopyWithImpl(this._self, this._then);

  final _ImageLabelModel _self;
  final $Res Function(_ImageLabelModel) _then;

/// Create a copy of ImageLabelModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = freezed,}) {
  return _then(_ImageLabelModel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ArticleSectionModel {

 String get heading; String get body; String? get juniorBody;/// Structured blocks after the text (see article_blocks.dart).
 List<dynamic> get blocks;
/// Create a copy of ArticleSectionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleSectionModelCopyWith<ArticleSectionModel> get copyWith => _$ArticleSectionModelCopyWithImpl<ArticleSectionModel>(this as ArticleSectionModel, _$identity);

  /// Serializes this ArticleSectionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ArticleSectionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticleSectionModel&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.juniorBody, _this.juniorBody) || other.juniorBody == _this.juniorBody)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ArticleSectionModel;
  return Object.hash(runtimeType,_this.heading,_this.body,_this.juniorBody,const DeepCollectionEquality().hash(_this.blocks));
}

@override
String toString() {
  final _this = this as ArticleSectionModel;
  return 'ArticleSectionModel(heading: ${_this.heading}, body: ${_this.body}, juniorBody: ${_this.juniorBody}, blocks: ${_this.blocks})';
}


}

/// @nodoc
abstract mixin class $ArticleSectionModelCopyWith<$Res>  {
  factory $ArticleSectionModelCopyWith(ArticleSectionModel value, $Res Function(ArticleSectionModel) _then) = _$ArticleSectionModelCopyWithImpl;
@useResult
$Res call({
 String heading, String body, String? juniorBody, List<dynamic> blocks
});




}
/// @nodoc
class _$ArticleSectionModelCopyWithImpl<$Res>
    implements $ArticleSectionModelCopyWith<$Res> {
  _$ArticleSectionModelCopyWithImpl(this._self, this._then);

  final ArticleSectionModel _self;
  final $Res Function(ArticleSectionModel) _then;

/// Create a copy of ArticleSectionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heading = null,Object? body = null,Object? juniorBody = freezed,Object? blocks = null,}) {
  return _then(ArticleSectionModel(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,juniorBody: freezed == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as String?,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [ArticleSectionModel].
extension ArticleSectionModelPatterns on ArticleSectionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArticleSectionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticleSectionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArticleSectionModel value)  $default,){
final _that = this;
switch (_that) {
case _ArticleSectionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArticleSectionModel value)?  $default,){
final _that = this;
switch (_that) {
case _ArticleSectionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String heading,  String body,  String? juniorBody,  List<dynamic> blocks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticleSectionModel() when $default != null:
return $default(_that.heading,_that.body,_that.juniorBody,_that.blocks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String heading,  String body,  String? juniorBody,  List<dynamic> blocks)  $default,) {final _that = this;
switch (_that) {
case _ArticleSectionModel():
return $default(_that.heading,_that.body,_that.juniorBody,_that.blocks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String heading,  String body,  String? juniorBody,  List<dynamic> blocks)?  $default,) {final _that = this;
switch (_that) {
case _ArticleSectionModel() when $default != null:
return $default(_that.heading,_that.body,_that.juniorBody,_that.blocks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ArticleSectionModel extends ArticleSectionModel {
  const _ArticleSectionModel({required this.heading, required this.body, this.juniorBody,  List<dynamic> blocks = const []}): _blocks = blocks,super._();
  factory _ArticleSectionModel.fromJson(Map<String, dynamic> json) => _$ArticleSectionModelFromJson(json);

@override final  String heading;
@override final  String body;
@override final  String? juniorBody;
/// Structured blocks after the text (see article_blocks.dart).
 final  List<dynamic> _blocks;
/// Structured blocks after the text (see article_blocks.dart).
@override@JsonKey() List<dynamic> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}


/// Create a copy of ArticleSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleSectionModelCopyWith<_ArticleSectionModel> get copyWith => __$ArticleSectionModelCopyWithImpl<_ArticleSectionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ArticleSectionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticleSectionModel&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.body, body) || other.body == body)&&(identical(other.juniorBody, juniorBody) || other.juniorBody == juniorBody)&&const DeepCollectionEquality().equals(other.blocks, _blocks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,heading,body,juniorBody,const DeepCollectionEquality().hash(_blocks));
}

@override
String toString() {
    return 'ArticleSectionModel(heading: $heading, body: $body, juniorBody: $juniorBody, blocks: $blocks)';
}


}

/// @nodoc
abstract mixin class _$ArticleSectionModelCopyWith<$Res> implements $ArticleSectionModelCopyWith<$Res> {
  factory _$ArticleSectionModelCopyWith(_ArticleSectionModel value, $Res Function(_ArticleSectionModel) _then) = __$ArticleSectionModelCopyWithImpl;
@override @useResult
$Res call({
 String heading, String body, String? juniorBody, List<dynamic> blocks
});




}
/// @nodoc
class __$ArticleSectionModelCopyWithImpl<$Res>
    implements _$ArticleSectionModelCopyWith<$Res> {
  __$ArticleSectionModelCopyWithImpl(this._self, this._then);

  final _ArticleSectionModel _self;
  final $Res Function(_ArticleSectionModel) _then;

/// Create a copy of ArticleSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heading = null,Object? body = null,Object? juniorBody = freezed,Object? blocks = null,}) {
  return _then(_ArticleSectionModel(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,juniorBody: freezed == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as String?,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<dynamic>,
  ));
}


}


/// @nodoc
mixin _$GlossaryTermModel {

 String get term; String get definition;
/// Create a copy of GlossaryTermModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlossaryTermModelCopyWith<GlossaryTermModel> get copyWith => _$GlossaryTermModelCopyWithImpl<GlossaryTermModel>(this as GlossaryTermModel, _$identity);

  /// Serializes this GlossaryTermModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GlossaryTermModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlossaryTermModel&&(identical(other.term, _this.term) || other.term == _this.term)&&(identical(other.definition, _this.definition) || other.definition == _this.definition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GlossaryTermModel;
  return Object.hash(runtimeType,_this.term,_this.definition);
}

@override
String toString() {
  final _this = this as GlossaryTermModel;
  return 'GlossaryTermModel(term: ${_this.term}, definition: ${_this.definition})';
}


}

/// @nodoc
abstract mixin class $GlossaryTermModelCopyWith<$Res>  {
  factory $GlossaryTermModelCopyWith(GlossaryTermModel value, $Res Function(GlossaryTermModel) _then) = _$GlossaryTermModelCopyWithImpl;
@useResult
$Res call({
 String term, String definition
});




}
/// @nodoc
class _$GlossaryTermModelCopyWithImpl<$Res>
    implements $GlossaryTermModelCopyWith<$Res> {
  _$GlossaryTermModelCopyWithImpl(this._self, this._then);

  final GlossaryTermModel _self;
  final $Res Function(GlossaryTermModel) _then;

/// Create a copy of GlossaryTermModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? term = null,Object? definition = null,}) {
  return _then(GlossaryTermModel(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GlossaryTermModel].
extension GlossaryTermModelPatterns on GlossaryTermModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlossaryTermModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlossaryTermModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlossaryTermModel value)  $default,){
final _that = this;
switch (_that) {
case _GlossaryTermModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlossaryTermModel value)?  $default,){
final _that = this;
switch (_that) {
case _GlossaryTermModel() when $default != null:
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
case _GlossaryTermModel() when $default != null:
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
case _GlossaryTermModel():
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
case _GlossaryTermModel() when $default != null:
return $default(_that.term,_that.definition);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlossaryTermModel extends GlossaryTermModel {
  const _GlossaryTermModel({required this.term, required this.definition}): super._();
  factory _GlossaryTermModel.fromJson(Map<String, dynamic> json) => _$GlossaryTermModelFromJson(json);

@override final  String term;
@override final  String definition;

/// Create a copy of GlossaryTermModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlossaryTermModelCopyWith<_GlossaryTermModel> get copyWith => __$GlossaryTermModelCopyWithImpl<_GlossaryTermModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlossaryTermModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlossaryTermModel&&(identical(other.term, term) || other.term == term)&&(identical(other.definition, definition) || other.definition == definition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,term,definition);
}

@override
String toString() {
    return 'GlossaryTermModel(term: $term, definition: $definition)';
}


}

/// @nodoc
abstract mixin class _$GlossaryTermModelCopyWith<$Res> implements $GlossaryTermModelCopyWith<$Res> {
  factory _$GlossaryTermModelCopyWith(_GlossaryTermModel value, $Res Function(_GlossaryTermModel) _then) = __$GlossaryTermModelCopyWithImpl;
@override @useResult
$Res call({
 String term, String definition
});




}
/// @nodoc
class __$GlossaryTermModelCopyWithImpl<$Res>
    implements _$GlossaryTermModelCopyWith<$Res> {
  __$GlossaryTermModelCopyWithImpl(this._self, this._then);

  final _GlossaryTermModel _self;
  final $Res Function(_GlossaryTermModel) _then;

/// Create a copy of GlossaryTermModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? term = null,Object? definition = null,}) {
  return _then(_GlossaryTermModel(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$KeyFactModel {

 String get label; String get value;
/// Create a copy of KeyFactModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyFactModelCopyWith<KeyFactModel> get copyWith => _$KeyFactModelCopyWithImpl<KeyFactModel>(this as KeyFactModel, _$identity);

  /// Serializes this KeyFactModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as KeyFactModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyFactModel&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as KeyFactModel;
  return Object.hash(runtimeType,_this.label,_this.value);
}

@override
String toString() {
  final _this = this as KeyFactModel;
  return 'KeyFactModel(label: ${_this.label}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $KeyFactModelCopyWith<$Res>  {
  factory $KeyFactModelCopyWith(KeyFactModel value, $Res Function(KeyFactModel) _then) = _$KeyFactModelCopyWithImpl;
@useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class _$KeyFactModelCopyWithImpl<$Res>
    implements $KeyFactModelCopyWith<$Res> {
  _$KeyFactModelCopyWithImpl(this._self, this._then);

  final KeyFactModel _self;
  final $Res Function(KeyFactModel) _then;

/// Create a copy of KeyFactModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,}) {
  return _then(KeyFactModel(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [KeyFactModel].
extension KeyFactModelPatterns on KeyFactModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyFactModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyFactModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyFactModel value)  $default,){
final _that = this;
switch (_that) {
case _KeyFactModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyFactModel value)?  $default,){
final _that = this;
switch (_that) {
case _KeyFactModel() when $default != null:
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
case _KeyFactModel() when $default != null:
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
case _KeyFactModel():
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
case _KeyFactModel() when $default != null:
return $default(_that.label,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _KeyFactModel extends KeyFactModel {
  const _KeyFactModel({required this.label, required this.value}): super._();
  factory _KeyFactModel.fromJson(Map<String, dynamic> json) => _$KeyFactModelFromJson(json);

@override final  String label;
@override final  String value;

/// Create a copy of KeyFactModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyFactModelCopyWith<_KeyFactModel> get copyWith => __$KeyFactModelCopyWithImpl<_KeyFactModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$KeyFactModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyFactModel&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,value);
}

@override
String toString() {
    return 'KeyFactModel(label: $label, value: $value)';
}


}

/// @nodoc
abstract mixin class _$KeyFactModelCopyWith<$Res> implements $KeyFactModelCopyWith<$Res> {
  factory _$KeyFactModelCopyWith(_KeyFactModel value, $Res Function(_KeyFactModel) _then) = __$KeyFactModelCopyWithImpl;
@override @useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class __$KeyFactModelCopyWithImpl<$Res>
    implements _$KeyFactModelCopyWith<$Res> {
  __$KeyFactModelCopyWithImpl(this._self, this._then);

  final _KeyFactModel _self;
  final $Res Function(_KeyFactModel) _then;

/// Create a copy of KeyFactModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,}) {
  return _then(_KeyFactModel(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SourceModel {

 String get title; String? get url;/// Stable id that `[^id]` markers in the text point to.
 String? get id;
/// Create a copy of SourceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceModelCopyWith<SourceModel> get copyWith => _$SourceModelCopyWithImpl<SourceModel>(this as SourceModel, _$identity);

  /// Serializes this SourceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SourceModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceModel&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SourceModel;
  return Object.hash(runtimeType,_this.title,_this.url,_this.id);
}

@override
String toString() {
  final _this = this as SourceModel;
  return 'SourceModel(title: ${_this.title}, url: ${_this.url}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SourceModelCopyWith<$Res>  {
  factory $SourceModelCopyWith(SourceModel value, $Res Function(SourceModel) _then) = _$SourceModelCopyWithImpl;
@useResult
$Res call({
 String title, String? url, String? id
});




}
/// @nodoc
class _$SourceModelCopyWithImpl<$Res>
    implements $SourceModelCopyWith<$Res> {
  _$SourceModelCopyWithImpl(this._self, this._then);

  final SourceModel _self;
  final $Res Function(SourceModel) _then;

/// Create a copy of SourceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? url = freezed,Object? id = freezed,}) {
  return _then(SourceModel(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SourceModel].
extension SourceModelPatterns on SourceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SourceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SourceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SourceModel value)  $default,){
final _that = this;
switch (_that) {
case _SourceModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SourceModel value)?  $default,){
final _that = this;
switch (_that) {
case _SourceModel() when $default != null:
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
case _SourceModel() when $default != null:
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
case _SourceModel():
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
case _SourceModel() when $default != null:
return $default(_that.title,_that.url,_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SourceModel extends SourceModel {
  const _SourceModel({required this.title, this.url, this.id}): super._();
  factory _SourceModel.fromJson(Map<String, dynamic> json) => _$SourceModelFromJson(json);

@override final  String title;
@override final  String? url;
/// Stable id that `[^id]` markers in the text point to.
@override final  String? id;

/// Create a copy of SourceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceModelCopyWith<_SourceModel> get copyWith => __$SourceModelCopyWithImpl<_SourceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SourceModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceModel&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,url,id);
}

@override
String toString() {
    return 'SourceModel(title: $title, url: $url, id: $id)';
}


}

/// @nodoc
abstract mixin class _$SourceModelCopyWith<$Res> implements $SourceModelCopyWith<$Res> {
  factory _$SourceModelCopyWith(_SourceModel value, $Res Function(_SourceModel) _then) = __$SourceModelCopyWithImpl;
@override @useResult
$Res call({
 String title, String? url, String? id
});




}
/// @nodoc
class __$SourceModelCopyWithImpl<$Res>
    implements _$SourceModelCopyWith<$Res> {
  __$SourceModelCopyWithImpl(this._self, this._then);

  final _SourceModel _self;
  final $Res Function(_SourceModel) _then;

/// Create a copy of SourceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? url = freezed,Object? id = freezed,}) {
  return _then(_SourceModel(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
