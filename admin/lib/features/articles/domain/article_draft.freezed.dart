// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'article_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArticleDraft {

 String get id; String get categoryId; ContentStatus get status; LocalizedText get title; LocalizedText get summary; LocalizedText get juniorSummary;/// article, person, place, event, concept, organization or species.
 String get contentType;/// One line under the title ("Built about 4,500 years ago in Egypt").
 LocalizedText get subtitle; int get readingMinutes; HeroDraft get hero; List<SectionDraft> get sections; List<KeyFactDraft> get keyFacts; List<GlossaryDraft> get glossary; List<String> get relatedIds;/// Typed links (app: How it connects). The other article shows the
/// inverse, so set each link once.
 List<ConnectionDraft> get connections; List<SourceRef> get sources;/// Extra search words beyond the title (the title's words are added
/// automatically when saving).
 List<String> get keywords; LocalizedText get creditLine;/// Timeline: years, negative for BCE; the label is optional wording
/// ("About 2560 BCE") shown instead of the years.
 int? get whenStart; int? get whenEnd; LocalizedText get whenLabel;/// Map: degrees; the label names the place ("Giza, Egypt").
 double? get lat; double? get lng; LocalizedText get placeLabel; String? get sourceId;/// Set by the content-package importer; re-importing overwrites edits.
 String? get packageId; Timestamp? get publishedAt; Timestamp? get reviewedAt; String? get reviewedBy; Timestamp? get updatedAt; String? get updatedBy;/// Languages under `i18n` other than Vietnamese, kept unchanged.
 Map<String, dynamic> get otherI18n;/// Fields the portal doesn't edit, kept unchanged.
 Map<String, dynamic> get passthrough;
/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticleDraftCopyWith<ArticleDraft> get copyWith => _$ArticleDraftCopyWithImpl<ArticleDraft>(this as ArticleDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ArticleDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticleDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.juniorSummary, _this.juniorSummary) || other.juniorSummary == _this.juniorSummary)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.readingMinutes, _this.readingMinutes) || other.readingMinutes == _this.readingMinutes)&&(identical(other.hero, _this.hero) || other.hero == _this.hero)&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.keyFacts, _this.keyFacts)&&const DeepCollectionEquality().equals(other.glossary, _this.glossary)&&const DeepCollectionEquality().equals(other.relatedIds, _this.relatedIds)&&const DeepCollectionEquality().equals(other.connections, _this.connections)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&const DeepCollectionEquality().equals(other.keywords, _this.keywords)&&(identical(other.creditLine, _this.creditLine) || other.creditLine == _this.creditLine)&&(identical(other.whenStart, _this.whenStart) || other.whenStart == _this.whenStart)&&(identical(other.whenEnd, _this.whenEnd) || other.whenEnd == _this.whenEnd)&&(identical(other.whenLabel, _this.whenLabel) || other.whenLabel == _this.whenLabel)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.placeLabel, _this.placeLabel) || other.placeLabel == _this.placeLabel)&&(identical(other.sourceId, _this.sourceId) || other.sourceId == _this.sourceId)&&(identical(other.packageId, _this.packageId) || other.packageId == _this.packageId)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt)&&(identical(other.reviewedBy, _this.reviewedBy) || other.reviewedBy == _this.reviewedBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _this.otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _this.passthrough));
}


@override
int get hashCode {
  final _this = this as ArticleDraft;
  return Object.hashAll([runtimeType,_this.id,_this.categoryId,_this.status,_this.title,_this.summary,_this.juniorSummary,_this.contentType,_this.subtitle,_this.readingMinutes,_this.hero,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.keyFacts),const DeepCollectionEquality().hash(_this.glossary),const DeepCollectionEquality().hash(_this.relatedIds),const DeepCollectionEquality().hash(_this.connections),const DeepCollectionEquality().hash(_this.sources),const DeepCollectionEquality().hash(_this.keywords),_this.creditLine,_this.whenStart,_this.whenEnd,_this.whenLabel,_this.lat,_this.lng,_this.placeLabel,_this.sourceId,_this.packageId,_this.publishedAt,_this.reviewedAt,_this.reviewedBy,_this.updatedAt,_this.updatedBy,const DeepCollectionEquality().hash(_this.otherI18n),const DeepCollectionEquality().hash(_this.passthrough)]);
}

@override
String toString() {
  final _this = this as ArticleDraft;
  return 'ArticleDraft(id: ${_this.id}, categoryId: ${_this.categoryId}, status: ${_this.status}, title: ${_this.title}, summary: ${_this.summary}, juniorSummary: ${_this.juniorSummary}, contentType: ${_this.contentType}, subtitle: ${_this.subtitle}, readingMinutes: ${_this.readingMinutes}, hero: ${_this.hero}, sections: ${_this.sections}, keyFacts: ${_this.keyFacts}, glossary: ${_this.glossary}, relatedIds: ${_this.relatedIds}, connections: ${_this.connections}, sources: ${_this.sources}, keywords: ${_this.keywords}, creditLine: ${_this.creditLine}, whenStart: ${_this.whenStart}, whenEnd: ${_this.whenEnd}, whenLabel: ${_this.whenLabel}, lat: ${_this.lat}, lng: ${_this.lng}, placeLabel: ${_this.placeLabel}, sourceId: ${_this.sourceId}, packageId: ${_this.packageId}, publishedAt: ${_this.publishedAt}, reviewedAt: ${_this.reviewedAt}, reviewedBy: ${_this.reviewedBy}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy}, otherI18n: ${_this.otherI18n}, passthrough: ${_this.passthrough})';
}


}

/// @nodoc
abstract mixin class $ArticleDraftCopyWith<$Res>  {
  factory $ArticleDraftCopyWith(ArticleDraft value, $Res Function(ArticleDraft) _then) = _$ArticleDraftCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, ContentStatus status, LocalizedText title, LocalizedText summary, LocalizedText juniorSummary, String contentType, LocalizedText subtitle, int readingMinutes, HeroDraft hero, List<SectionDraft> sections, List<KeyFactDraft> keyFacts, List<GlossaryDraft> glossary, List<String> relatedIds, List<ConnectionDraft> connections, List<SourceRef> sources, List<String> keywords, LocalizedText creditLine, int? whenStart, int? whenEnd, LocalizedText whenLabel, double? lat, double? lng, LocalizedText placeLabel, String? sourceId, String? packageId, Timestamp? publishedAt, Timestamp? reviewedAt, String? reviewedBy, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


$LocalizedTextCopyWith<$Res> get title;$LocalizedTextCopyWith<$Res> get summary;$LocalizedTextCopyWith<$Res> get juniorSummary;$LocalizedTextCopyWith<$Res> get subtitle;$HeroDraftCopyWith<$Res> get hero;$LocalizedTextCopyWith<$Res> get creditLine;$LocalizedTextCopyWith<$Res> get whenLabel;$LocalizedTextCopyWith<$Res> get placeLabel;

}
/// @nodoc
class _$ArticleDraftCopyWithImpl<$Res>
    implements $ArticleDraftCopyWith<$Res> {
  _$ArticleDraftCopyWithImpl(this._self, this._then);

  final ArticleDraft _self;
  final $Res Function(ArticleDraft) _then;

/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? status = null,Object? title = null,Object? summary = null,Object? juniorSummary = null,Object? contentType = null,Object? subtitle = null,Object? readingMinutes = null,Object? hero = null,Object? sections = null,Object? keyFacts = null,Object? glossary = null,Object? relatedIds = null,Object? connections = null,Object? sources = null,Object? keywords = null,Object? creditLine = null,Object? whenStart = freezed,Object? whenEnd = freezed,Object? whenLabel = null,Object? lat = freezed,Object? lng = freezed,Object? placeLabel = null,Object? sourceId = freezed,Object? packageId = freezed,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? reviewedBy = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(ArticleDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ContentStatus,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as LocalizedText,juniorSummary: null == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as LocalizedText,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as LocalizedText,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: null == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as HeroDraft,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<SectionDraft>,keyFacts: null == keyFacts ? _self.keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFactDraft>,glossary: null == glossary ? _self.glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryDraft>,relatedIds: null == relatedIds ? _self.relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as List<ConnectionDraft>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceRef>,keywords: null == keywords ? _self.keywords : keywords // ignore: cast_nullable_to_non_nullable
as List<String>,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as LocalizedText,whenStart: freezed == whenStart ? _self.whenStart : whenStart // ignore: cast_nullable_to_non_nullable
as int?,whenEnd: freezed == whenEnd ? _self.whenEnd : whenEnd // ignore: cast_nullable_to_non_nullable
as int?,whenLabel: null == whenLabel ? _self.whenLabel : whenLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,placeLabel: null == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self.otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self.passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get summary {
  
  return $LocalizedTextCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get juniorSummary {
  
  return $LocalizedTextCopyWith<$Res>(_self.juniorSummary, (value) {
    return _then(_self.copyWith(juniorSummary: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get subtitle {
  
  return $LocalizedTextCopyWith<$Res>(_self.subtitle, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HeroDraftCopyWith<$Res> get hero {
  
  return $HeroDraftCopyWith<$Res>(_self.hero, (value) {
    return _then(_self.copyWith(hero: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get creditLine {
  
  return $LocalizedTextCopyWith<$Res>(_self.creditLine, (value) {
    return _then(_self.copyWith(creditLine: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get whenLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.whenLabel, (value) {
    return _then(_self.copyWith(whenLabel: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get placeLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.placeLabel, (value) {
    return _then(_self.copyWith(placeLabel: value));
  });
}
}


/// Adds pattern-matching-related methods to [ArticleDraft].
extension ArticleDraftPatterns on ArticleDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ArticleDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticleDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ArticleDraft value)  $default,){
final _that = this;
switch (_that) {
case _ArticleDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ArticleDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ArticleDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  ContentStatus status,  LocalizedText title,  LocalizedText summary,  LocalizedText juniorSummary,  String contentType,  LocalizedText subtitle,  int readingMinutes,  HeroDraft hero,  List<SectionDraft> sections,  List<KeyFactDraft> keyFacts,  List<GlossaryDraft> glossary,  List<String> relatedIds,  List<ConnectionDraft> connections,  List<SourceRef> sources,  List<String> keywords,  LocalizedText creditLine,  int? whenStart,  int? whenEnd,  LocalizedText whenLabel,  double? lat,  double? lng,  LocalizedText placeLabel,  String? sourceId,  String? packageId,  Timestamp? publishedAt,  Timestamp? reviewedAt,  String? reviewedBy,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticleDraft() when $default != null:
return $default(_that.id,_that.categoryId,_that.status,_that.title,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.glossary,_that.relatedIds,_that.connections,_that.sources,_that.keywords,_that.creditLine,_that.whenStart,_that.whenEnd,_that.whenLabel,_that.lat,_that.lng,_that.placeLabel,_that.sourceId,_that.packageId,_that.publishedAt,_that.reviewedAt,_that.reviewedBy,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  ContentStatus status,  LocalizedText title,  LocalizedText summary,  LocalizedText juniorSummary,  String contentType,  LocalizedText subtitle,  int readingMinutes,  HeroDraft hero,  List<SectionDraft> sections,  List<KeyFactDraft> keyFacts,  List<GlossaryDraft> glossary,  List<String> relatedIds,  List<ConnectionDraft> connections,  List<SourceRef> sources,  List<String> keywords,  LocalizedText creditLine,  int? whenStart,  int? whenEnd,  LocalizedText whenLabel,  double? lat,  double? lng,  LocalizedText placeLabel,  String? sourceId,  String? packageId,  Timestamp? publishedAt,  Timestamp? reviewedAt,  String? reviewedBy,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)  $default,) {final _that = this;
switch (_that) {
case _ArticleDraft():
return $default(_that.id,_that.categoryId,_that.status,_that.title,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.glossary,_that.relatedIds,_that.connections,_that.sources,_that.keywords,_that.creditLine,_that.whenStart,_that.whenEnd,_that.whenLabel,_that.lat,_that.lng,_that.placeLabel,_that.sourceId,_that.packageId,_that.publishedAt,_that.reviewedAt,_that.reviewedBy,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  ContentStatus status,  LocalizedText title,  LocalizedText summary,  LocalizedText juniorSummary,  String contentType,  LocalizedText subtitle,  int readingMinutes,  HeroDraft hero,  List<SectionDraft> sections,  List<KeyFactDraft> keyFacts,  List<GlossaryDraft> glossary,  List<String> relatedIds,  List<ConnectionDraft> connections,  List<SourceRef> sources,  List<String> keywords,  LocalizedText creditLine,  int? whenStart,  int? whenEnd,  LocalizedText whenLabel,  double? lat,  double? lng,  LocalizedText placeLabel,  String? sourceId,  String? packageId,  Timestamp? publishedAt,  Timestamp? reviewedAt,  String? reviewedBy,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,) {final _that = this;
switch (_that) {
case _ArticleDraft() when $default != null:
return $default(_that.id,_that.categoryId,_that.status,_that.title,_that.summary,_that.juniorSummary,_that.contentType,_that.subtitle,_that.readingMinutes,_that.hero,_that.sections,_that.keyFacts,_that.glossary,_that.relatedIds,_that.connections,_that.sources,_that.keywords,_that.creditLine,_that.whenStart,_that.whenEnd,_that.whenLabel,_that.lat,_that.lng,_that.placeLabel,_that.sourceId,_that.packageId,_that.publishedAt,_that.reviewedAt,_that.reviewedBy,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
  return null;

}
}

}

/// @nodoc


class _ArticleDraft extends ArticleDraft {
  const _ArticleDraft({required this.id, this.categoryId = '', this.status = ContentStatus.draft, this.title = LocalizedText.empty, this.summary = LocalizedText.empty, this.juniorSummary = LocalizedText.empty, this.contentType = 'article', this.subtitle = LocalizedText.empty, this.readingMinutes = 3, this.hero = const HeroDraft(),  List<SectionDraft> sections = const [],  List<KeyFactDraft> keyFacts = const [],  List<GlossaryDraft> glossary = const [],  List<String> relatedIds = const [],  List<ConnectionDraft> connections = const [],  List<SourceRef> sources = const [],  List<String> keywords = const [], this.creditLine = LocalizedText.empty, this.whenStart, this.whenEnd, this.whenLabel = LocalizedText.empty, this.lat, this.lng, this.placeLabel = LocalizedText.empty, this.sourceId, this.packageId, this.publishedAt, this.reviewedAt, this.reviewedBy, this.updatedAt, this.updatedBy,  Map<String, dynamic> otherI18n = const {},  Map<String, dynamic> passthrough = const {}}): _sections = sections,_keyFacts = keyFacts,_glossary = glossary,_relatedIds = relatedIds,_connections = connections,_sources = sources,_keywords = keywords,_otherI18n = otherI18n,_passthrough = passthrough,super._();
  

@override final  String id;
@override@JsonKey() final  String categoryId;
@override@JsonKey() final  ContentStatus status;
@override@JsonKey() final  LocalizedText title;
@override@JsonKey() final  LocalizedText summary;
@override@JsonKey() final  LocalizedText juniorSummary;
/// article, person, place, event, concept, organization or species.
@override@JsonKey() final  String contentType;
/// One line under the title ("Built about 4,500 years ago in Egypt").
@override@JsonKey() final  LocalizedText subtitle;
@override@JsonKey() final  int readingMinutes;
@override@JsonKey() final  HeroDraft hero;
 final  List<SectionDraft> _sections;
@override@JsonKey() List<SectionDraft> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  List<KeyFactDraft> _keyFacts;
@override@JsonKey() List<KeyFactDraft> get keyFacts {
  if (_keyFacts is EqualUnmodifiableListView) return _keyFacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keyFacts);
}

 final  List<GlossaryDraft> _glossary;
@override@JsonKey() List<GlossaryDraft> get glossary {
  if (_glossary is EqualUnmodifiableListView) return _glossary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_glossary);
}

 final  List<String> _relatedIds;
@override@JsonKey() List<String> get relatedIds {
  if (_relatedIds is EqualUnmodifiableListView) return _relatedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relatedIds);
}

/// Typed links (app: How it connects). The other article shows the
/// inverse, so set each link once.
 final  List<ConnectionDraft> _connections;
/// Typed links (app: How it connects). The other article shows the
/// inverse, so set each link once.
@override@JsonKey() List<ConnectionDraft> get connections {
  if (_connections is EqualUnmodifiableListView) return _connections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_connections);
}

 final  List<SourceRef> _sources;
@override@JsonKey() List<SourceRef> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

/// Extra search words beyond the title (the title's words are added
/// automatically when saving).
 final  List<String> _keywords;
/// Extra search words beyond the title (the title's words are added
/// automatically when saving).
@override@JsonKey() List<String> get keywords {
  if (_keywords is EqualUnmodifiableListView) return _keywords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keywords);
}

@override@JsonKey() final  LocalizedText creditLine;
/// Timeline: years, negative for BCE; the label is optional wording
/// ("About 2560 BCE") shown instead of the years.
@override final  int? whenStart;
@override final  int? whenEnd;
@override@JsonKey() final  LocalizedText whenLabel;
/// Map: degrees; the label names the place ("Giza, Egypt").
@override final  double? lat;
@override final  double? lng;
@override@JsonKey() final  LocalizedText placeLabel;
@override final  String? sourceId;
/// Set by the content-package importer; re-importing overwrites edits.
@override final  String? packageId;
@override final  Timestamp? publishedAt;
@override final  Timestamp? reviewedAt;
@override final  String? reviewedBy;
@override final  Timestamp? updatedAt;
@override final  String? updatedBy;
/// Languages under `i18n` other than Vietnamese, kept unchanged.
 final  Map<String, dynamic> _otherI18n;
/// Languages under `i18n` other than Vietnamese, kept unchanged.
@override@JsonKey() Map<String, dynamic> get otherI18n {
  if (_otherI18n is EqualUnmodifiableMapView) return _otherI18n;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_otherI18n);
}

/// Fields the portal doesn't edit, kept unchanged.
 final  Map<String, dynamic> _passthrough;
/// Fields the portal doesn't edit, kept unchanged.
@override@JsonKey() Map<String, dynamic> get passthrough {
  if (_passthrough is EqualUnmodifiableMapView) return _passthrough;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_passthrough);
}


/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticleDraftCopyWith<_ArticleDraft> get copyWith => __$ArticleDraftCopyWithImpl<_ArticleDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticleDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.status, status) || other.status == status)&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.juniorSummary, juniorSummary) || other.juniorSummary == juniorSummary)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.readingMinutes, readingMinutes) || other.readingMinutes == readingMinutes)&&(identical(other.hero, hero) || other.hero == hero)&&const DeepCollectionEquality().equals(other.sections, _sections)&&const DeepCollectionEquality().equals(other.keyFacts, _keyFacts)&&const DeepCollectionEquality().equals(other.glossary, _glossary)&&const DeepCollectionEquality().equals(other.relatedIds, _relatedIds)&&const DeepCollectionEquality().equals(other.connections, _connections)&&const DeepCollectionEquality().equals(other.sources, _sources)&&const DeepCollectionEquality().equals(other.keywords, _keywords)&&(identical(other.creditLine, creditLine) || other.creditLine == creditLine)&&(identical(other.whenStart, whenStart) || other.whenStart == whenStart)&&(identical(other.whenEnd, whenEnd) || other.whenEnd == whenEnd)&&(identical(other.whenLabel, whenLabel) || other.whenLabel == whenLabel)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.placeLabel, placeLabel) || other.placeLabel == placeLabel)&&(identical(other.sourceId, sourceId) || other.sourceId == sourceId)&&(identical(other.packageId, packageId) || other.packageId == packageId)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _passthrough));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,categoryId,status,title,summary,juniorSummary,contentType,subtitle,readingMinutes,hero,const DeepCollectionEquality().hash(_sections),const DeepCollectionEquality().hash(_keyFacts),const DeepCollectionEquality().hash(_glossary),const DeepCollectionEquality().hash(_relatedIds),const DeepCollectionEquality().hash(_connections),const DeepCollectionEquality().hash(_sources),const DeepCollectionEquality().hash(_keywords),creditLine,whenStart,whenEnd,whenLabel,lat,lng,placeLabel,sourceId,packageId,publishedAt,reviewedAt,reviewedBy,updatedAt,updatedBy,const DeepCollectionEquality().hash(_otherI18n),const DeepCollectionEquality().hash(_passthrough)]);
}

@override
String toString() {
    return 'ArticleDraft(id: $id, categoryId: $categoryId, status: $status, title: $title, summary: $summary, juniorSummary: $juniorSummary, contentType: $contentType, subtitle: $subtitle, readingMinutes: $readingMinutes, hero: $hero, sections: $sections, keyFacts: $keyFacts, glossary: $glossary, relatedIds: $relatedIds, connections: $connections, sources: $sources, keywords: $keywords, creditLine: $creditLine, whenStart: $whenStart, whenEnd: $whenEnd, whenLabel: $whenLabel, lat: $lat, lng: $lng, placeLabel: $placeLabel, sourceId: $sourceId, packageId: $packageId, publishedAt: $publishedAt, reviewedAt: $reviewedAt, reviewedBy: $reviewedBy, updatedAt: $updatedAt, updatedBy: $updatedBy, otherI18n: $otherI18n, passthrough: $passthrough)';
}


}

/// @nodoc
abstract mixin class _$ArticleDraftCopyWith<$Res> implements $ArticleDraftCopyWith<$Res> {
  factory _$ArticleDraftCopyWith(_ArticleDraft value, $Res Function(_ArticleDraft) _then) = __$ArticleDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, ContentStatus status, LocalizedText title, LocalizedText summary, LocalizedText juniorSummary, String contentType, LocalizedText subtitle, int readingMinutes, HeroDraft hero, List<SectionDraft> sections, List<KeyFactDraft> keyFacts, List<GlossaryDraft> glossary, List<String> relatedIds, List<ConnectionDraft> connections, List<SourceRef> sources, List<String> keywords, LocalizedText creditLine, int? whenStart, int? whenEnd, LocalizedText whenLabel, double? lat, double? lng, LocalizedText placeLabel, String? sourceId, String? packageId, Timestamp? publishedAt, Timestamp? reviewedAt, String? reviewedBy, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


@override $LocalizedTextCopyWith<$Res> get title;@override $LocalizedTextCopyWith<$Res> get summary;@override $LocalizedTextCopyWith<$Res> get juniorSummary;@override $LocalizedTextCopyWith<$Res> get subtitle;@override $HeroDraftCopyWith<$Res> get hero;@override $LocalizedTextCopyWith<$Res> get creditLine;@override $LocalizedTextCopyWith<$Res> get whenLabel;@override $LocalizedTextCopyWith<$Res> get placeLabel;

}
/// @nodoc
class __$ArticleDraftCopyWithImpl<$Res>
    implements _$ArticleDraftCopyWith<$Res> {
  __$ArticleDraftCopyWithImpl(this._self, this._then);

  final _ArticleDraft _self;
  final $Res Function(_ArticleDraft) _then;

/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? status = null,Object? title = null,Object? summary = null,Object? juniorSummary = null,Object? contentType = null,Object? subtitle = null,Object? readingMinutes = null,Object? hero = null,Object? sections = null,Object? keyFacts = null,Object? glossary = null,Object? relatedIds = null,Object? connections = null,Object? sources = null,Object? keywords = null,Object? creditLine = null,Object? whenStart = freezed,Object? whenEnd = freezed,Object? whenLabel = null,Object? lat = freezed,Object? lng = freezed,Object? placeLabel = null,Object? sourceId = freezed,Object? packageId = freezed,Object? publishedAt = freezed,Object? reviewedAt = freezed,Object? reviewedBy = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(_ArticleDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ContentStatus,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as LocalizedText,juniorSummary: null == juniorSummary ? _self.juniorSummary : juniorSummary // ignore: cast_nullable_to_non_nullable
as LocalizedText,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as LocalizedText,readingMinutes: null == readingMinutes ? _self.readingMinutes : readingMinutes // ignore: cast_nullable_to_non_nullable
as int,hero: null == hero ? _self.hero : hero // ignore: cast_nullable_to_non_nullable
as HeroDraft,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<SectionDraft>,keyFacts: null == keyFacts ? _self._keyFacts : keyFacts // ignore: cast_nullable_to_non_nullable
as List<KeyFactDraft>,glossary: null == glossary ? _self._glossary : glossary // ignore: cast_nullable_to_non_nullable
as List<GlossaryDraft>,relatedIds: null == relatedIds ? _self._relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,connections: null == connections ? _self._connections : connections // ignore: cast_nullable_to_non_nullable
as List<ConnectionDraft>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceRef>,keywords: null == keywords ? _self._keywords : keywords // ignore: cast_nullable_to_non_nullable
as List<String>,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as LocalizedText,whenStart: freezed == whenStart ? _self.whenStart : whenStart // ignore: cast_nullable_to_non_nullable
as int?,whenEnd: freezed == whenEnd ? _self.whenEnd : whenEnd // ignore: cast_nullable_to_non_nullable
as int?,whenLabel: null == whenLabel ? _self.whenLabel : whenLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,placeLabel: null == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self._otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self._passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get summary {
  
  return $LocalizedTextCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get juniorSummary {
  
  return $LocalizedTextCopyWith<$Res>(_self.juniorSummary, (value) {
    return _then(_self.copyWith(juniorSummary: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get subtitle {
  
  return $LocalizedTextCopyWith<$Res>(_self.subtitle, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HeroDraftCopyWith<$Res> get hero {
  
  return $HeroDraftCopyWith<$Res>(_self.hero, (value) {
    return _then(_self.copyWith(hero: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get creditLine {
  
  return $LocalizedTextCopyWith<$Res>(_self.creditLine, (value) {
    return _then(_self.copyWith(creditLine: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get whenLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.whenLabel, (value) {
    return _then(_self.copyWith(whenLabel: value));
  });
}/// Create a copy of ArticleDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get placeLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.placeLabel, (value) {
    return _then(_self.copyWith(placeLabel: value));
  });
}
}

/// @nodoc
mixin _$HeroDraft {

 String? get imageUrl; LocalizedText get altText; LocalizedText get credit; List<LabelDraft> get labels;
/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeroDraftCopyWith<HeroDraft> get copyWith => _$HeroDraftCopyWithImpl<HeroDraft>(this as HeroDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HeroDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeroDraft&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.altText, _this.altText) || other.altText == _this.altText)&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&const DeepCollectionEquality().equals(other.labels, _this.labels));
}


@override
int get hashCode {
  final _this = this as HeroDraft;
  return Object.hash(runtimeType,_this.imageUrl,_this.altText,_this.credit,const DeepCollectionEquality().hash(_this.labels));
}

@override
String toString() {
  final _this = this as HeroDraft;
  return 'HeroDraft(imageUrl: ${_this.imageUrl}, altText: ${_this.altText}, credit: ${_this.credit}, labels: ${_this.labels})';
}


}

/// @nodoc
abstract mixin class $HeroDraftCopyWith<$Res>  {
  factory $HeroDraftCopyWith(HeroDraft value, $Res Function(HeroDraft) _then) = _$HeroDraftCopyWithImpl;
@useResult
$Res call({
 String? imageUrl, LocalizedText altText, LocalizedText credit, List<LabelDraft> labels
});


$LocalizedTextCopyWith<$Res> get altText;$LocalizedTextCopyWith<$Res> get credit;

}
/// @nodoc
class _$HeroDraftCopyWithImpl<$Res>
    implements $HeroDraftCopyWith<$Res> {
  _$HeroDraftCopyWithImpl(this._self, this._then);

  final HeroDraft _self;
  final $Res Function(HeroDraft) _then;

/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = null,Object? labels = null,}) {
  return _then(HeroDraft(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as LocalizedText,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as LocalizedText,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<LabelDraft>,
  ));
}
/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get altText {
  
  return $LocalizedTextCopyWith<$Res>(_self.altText, (value) {
    return _then(_self.copyWith(altText: value));
  });
}/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get credit {
  
  return $LocalizedTextCopyWith<$Res>(_self.credit, (value) {
    return _then(_self.copyWith(credit: value));
  });
}
}


/// Adds pattern-matching-related methods to [HeroDraft].
extension HeroDraftPatterns on HeroDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeroDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeroDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeroDraft value)  $default,){
final _that = this;
switch (_that) {
case _HeroDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeroDraft value)?  $default,){
final _that = this;
switch (_that) {
case _HeroDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? imageUrl,  LocalizedText altText,  LocalizedText credit,  List<LabelDraft> labels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeroDraft() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? imageUrl,  LocalizedText altText,  LocalizedText credit,  List<LabelDraft> labels)  $default,) {final _that = this;
switch (_that) {
case _HeroDraft():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? imageUrl,  LocalizedText altText,  LocalizedText credit,  List<LabelDraft> labels)?  $default,) {final _that = this;
switch (_that) {
case _HeroDraft() when $default != null:
return $default(_that.imageUrl,_that.altText,_that.credit,_that.labels);case _:
  return null;

}
}

}

/// @nodoc


class _HeroDraft extends HeroDraft {
  const _HeroDraft({this.imageUrl, this.altText = LocalizedText.empty, this.credit = LocalizedText.empty,  List<LabelDraft> labels = const []}): _labels = labels,super._();
  

@override final  String? imageUrl;
@override@JsonKey() final  LocalizedText altText;
@override@JsonKey() final  LocalizedText credit;
 final  List<LabelDraft> _labels;
@override@JsonKey() List<LabelDraft> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}


/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeroDraftCopyWith<_HeroDraft> get copyWith => __$HeroDraftCopyWithImpl<_HeroDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeroDraft&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.altText, altText) || other.altText == altText)&&(identical(other.credit, credit) || other.credit == credit)&&const DeepCollectionEquality().equals(other.labels, _labels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,imageUrl,altText,credit,const DeepCollectionEquality().hash(_labels));
}

@override
String toString() {
    return 'HeroDraft(imageUrl: $imageUrl, altText: $altText, credit: $credit, labels: $labels)';
}


}

/// @nodoc
abstract mixin class _$HeroDraftCopyWith<$Res> implements $HeroDraftCopyWith<$Res> {
  factory _$HeroDraftCopyWith(_HeroDraft value, $Res Function(_HeroDraft) _then) = __$HeroDraftCopyWithImpl;
@override @useResult
$Res call({
 String? imageUrl, LocalizedText altText, LocalizedText credit, List<LabelDraft> labels
});


@override $LocalizedTextCopyWith<$Res> get altText;@override $LocalizedTextCopyWith<$Res> get credit;

}
/// @nodoc
class __$HeroDraftCopyWithImpl<$Res>
    implements _$HeroDraftCopyWith<$Res> {
  __$HeroDraftCopyWithImpl(this._self, this._then);

  final _HeroDraft _self;
  final $Res Function(_HeroDraft) _then;

/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? imageUrl = freezed,Object? altText = null,Object? credit = null,Object? labels = null,}) {
  return _then(_HeroDraft(
imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,altText: null == altText ? _self.altText : altText // ignore: cast_nullable_to_non_nullable
as LocalizedText,credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as LocalizedText,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<LabelDraft>,
  ));
}

/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get altText {
  
  return $LocalizedTextCopyWith<$Res>(_self.altText, (value) {
    return _then(_self.copyWith(altText: value));
  });
}/// Create a copy of HeroDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get credit {
  
  return $LocalizedTextCopyWith<$Res>(_self.credit, (value) {
    return _then(_self.copyWith(credit: value));
  });
}
}

/// @nodoc
mixin _$LabelDraft {

 LocalizedText get text; double get x; double get y; LocalizedText get detail;
/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LabelDraftCopyWith<LabelDraft> get copyWith => _$LabelDraftCopyWithImpl<LabelDraft>(this as LabelDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LabelDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LabelDraft&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}


@override
int get hashCode {
  final _this = this as LabelDraft;
  return Object.hash(runtimeType,_this.text,_this.x,_this.y,_this.detail);
}

@override
String toString() {
  final _this = this as LabelDraft;
  return 'LabelDraft(text: ${_this.text}, x: ${_this.x}, y: ${_this.y}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $LabelDraftCopyWith<$Res>  {
  factory $LabelDraftCopyWith(LabelDraft value, $Res Function(LabelDraft) _then) = _$LabelDraftCopyWithImpl;
@useResult
$Res call({
 LocalizedText text, double x, double y, LocalizedText detail
});


$LocalizedTextCopyWith<$Res> get text;$LocalizedTextCopyWith<$Res> get detail;

}
/// @nodoc
class _$LabelDraftCopyWithImpl<$Res>
    implements $LabelDraftCopyWith<$Res> {
  _$LabelDraftCopyWithImpl(this._self, this._then);

  final LabelDraft _self;
  final $Res Function(LabelDraft) _then;

/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = null,}) {
  return _then(LabelDraft(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LocalizedText,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}
/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get text {
  
  return $LocalizedTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get detail {
  
  return $LocalizedTextCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}


/// Adds pattern-matching-related methods to [LabelDraft].
extension LabelDraftPatterns on LabelDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LabelDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LabelDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LabelDraft value)  $default,){
final _that = this;
switch (_that) {
case _LabelDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LabelDraft value)?  $default,){
final _that = this;
switch (_that) {
case _LabelDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedText text,  double x,  double y,  LocalizedText detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LabelDraft() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedText text,  double x,  double y,  LocalizedText detail)  $default,) {final _that = this;
switch (_that) {
case _LabelDraft():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedText text,  double x,  double y,  LocalizedText detail)?  $default,) {final _that = this;
switch (_that) {
case _LabelDraft() when $default != null:
return $default(_that.text,_that.x,_that.y,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class _LabelDraft implements LabelDraft {
  const _LabelDraft({this.text = LocalizedText.empty, this.x = 0.5, this.y = 0.5, this.detail = LocalizedText.empty});
  

@override@JsonKey() final  LocalizedText text;
@override@JsonKey() final  double x;
@override@JsonKey() final  double y;
@override@JsonKey() final  LocalizedText detail;

/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LabelDraftCopyWith<_LabelDraft> get copyWith => __$LabelDraftCopyWithImpl<_LabelDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LabelDraft&&(identical(other.text, text) || other.text == text)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,x,y,detail);
}

@override
String toString() {
    return 'LabelDraft(text: $text, x: $x, y: $y, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$LabelDraftCopyWith<$Res> implements $LabelDraftCopyWith<$Res> {
  factory _$LabelDraftCopyWith(_LabelDraft value, $Res Function(_LabelDraft) _then) = __$LabelDraftCopyWithImpl;
@override @useResult
$Res call({
 LocalizedText text, double x, double y, LocalizedText detail
});


@override $LocalizedTextCopyWith<$Res> get text;@override $LocalizedTextCopyWith<$Res> get detail;

}
/// @nodoc
class __$LabelDraftCopyWithImpl<$Res>
    implements _$LabelDraftCopyWith<$Res> {
  __$LabelDraftCopyWithImpl(this._self, this._then);

  final _LabelDraft _self;
  final $Res Function(_LabelDraft) _then;

/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? x = null,Object? y = null,Object? detail = null,}) {
  return _then(_LabelDraft(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LocalizedText,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}

/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get text {
  
  return $LocalizedTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of LabelDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get detail {
  
  return $LocalizedTextCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

/// @nodoc
mixin _$SectionDraft {

 LocalizedText get heading; LocalizedText get body;/// Simpler text for younger readers (optional).
 LocalizedText get juniorBody;/// Quotes, lists, tables … shown after the text (see block_codec.dart).
 List<BlockDraft> get blocks;
/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionDraftCopyWith<SectionDraft> get copyWith => _$SectionDraftCopyWithImpl<SectionDraft>(this as SectionDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SectionDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SectionDraft&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.juniorBody, _this.juniorBody) || other.juniorBody == _this.juniorBody)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks));
}


@override
int get hashCode {
  final _this = this as SectionDraft;
  return Object.hash(runtimeType,_this.heading,_this.body,_this.juniorBody,const DeepCollectionEquality().hash(_this.blocks));
}

@override
String toString() {
  final _this = this as SectionDraft;
  return 'SectionDraft(heading: ${_this.heading}, body: ${_this.body}, juniorBody: ${_this.juniorBody}, blocks: ${_this.blocks})';
}


}

/// @nodoc
abstract mixin class $SectionDraftCopyWith<$Res>  {
  factory $SectionDraftCopyWith(SectionDraft value, $Res Function(SectionDraft) _then) = _$SectionDraftCopyWithImpl;
@useResult
$Res call({
 LocalizedText heading, LocalizedText body, LocalizedText juniorBody, List<BlockDraft> blocks
});


$LocalizedTextCopyWith<$Res> get heading;$LocalizedTextCopyWith<$Res> get body;$LocalizedTextCopyWith<$Res> get juniorBody;

}
/// @nodoc
class _$SectionDraftCopyWithImpl<$Res>
    implements $SectionDraftCopyWith<$Res> {
  _$SectionDraftCopyWithImpl(this._self, this._then);

  final SectionDraft _self;
  final $Res Function(SectionDraft) _then;

/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heading = null,Object? body = null,Object? juniorBody = null,Object? blocks = null,}) {
  return _then(SectionDraft(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as LocalizedText,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as LocalizedText,juniorBody: null == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as LocalizedText,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<BlockDraft>,
  ));
}
/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get heading {
  
  return $LocalizedTextCopyWith<$Res>(_self.heading, (value) {
    return _then(_self.copyWith(heading: value));
  });
}/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get body {
  
  return $LocalizedTextCopyWith<$Res>(_self.body, (value) {
    return _then(_self.copyWith(body: value));
  });
}/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get juniorBody {
  
  return $LocalizedTextCopyWith<$Res>(_self.juniorBody, (value) {
    return _then(_self.copyWith(juniorBody: value));
  });
}
}


/// Adds pattern-matching-related methods to [SectionDraft].
extension SectionDraftPatterns on SectionDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SectionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SectionDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SectionDraft value)  $default,){
final _that = this;
switch (_that) {
case _SectionDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SectionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _SectionDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedText heading,  LocalizedText body,  LocalizedText juniorBody,  List<BlockDraft> blocks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SectionDraft() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedText heading,  LocalizedText body,  LocalizedText juniorBody,  List<BlockDraft> blocks)  $default,) {final _that = this;
switch (_that) {
case _SectionDraft():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedText heading,  LocalizedText body,  LocalizedText juniorBody,  List<BlockDraft> blocks)?  $default,) {final _that = this;
switch (_that) {
case _SectionDraft() when $default != null:
return $default(_that.heading,_that.body,_that.juniorBody,_that.blocks);case _:
  return null;

}
}

}

/// @nodoc


class _SectionDraft implements SectionDraft {
  const _SectionDraft({this.heading = LocalizedText.empty, this.body = LocalizedText.empty, this.juniorBody = LocalizedText.empty,  List<BlockDraft> blocks = const []}): _blocks = blocks;
  

@override@JsonKey() final  LocalizedText heading;
@override@JsonKey() final  LocalizedText body;
/// Simpler text for younger readers (optional).
@override@JsonKey() final  LocalizedText juniorBody;
/// Quotes, lists, tables … shown after the text (see block_codec.dart).
 final  List<BlockDraft> _blocks;
/// Quotes, lists, tables … shown after the text (see block_codec.dart).
@override@JsonKey() List<BlockDraft> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}


/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SectionDraftCopyWith<_SectionDraft> get copyWith => __$SectionDraftCopyWithImpl<_SectionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SectionDraft&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.body, body) || other.body == body)&&(identical(other.juniorBody, juniorBody) || other.juniorBody == juniorBody)&&const DeepCollectionEquality().equals(other.blocks, _blocks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,heading,body,juniorBody,const DeepCollectionEquality().hash(_blocks));
}

@override
String toString() {
    return 'SectionDraft(heading: $heading, body: $body, juniorBody: $juniorBody, blocks: $blocks)';
}


}

/// @nodoc
abstract mixin class _$SectionDraftCopyWith<$Res> implements $SectionDraftCopyWith<$Res> {
  factory _$SectionDraftCopyWith(_SectionDraft value, $Res Function(_SectionDraft) _then) = __$SectionDraftCopyWithImpl;
@override @useResult
$Res call({
 LocalizedText heading, LocalizedText body, LocalizedText juniorBody, List<BlockDraft> blocks
});


@override $LocalizedTextCopyWith<$Res> get heading;@override $LocalizedTextCopyWith<$Res> get body;@override $LocalizedTextCopyWith<$Res> get juniorBody;

}
/// @nodoc
class __$SectionDraftCopyWithImpl<$Res>
    implements _$SectionDraftCopyWith<$Res> {
  __$SectionDraftCopyWithImpl(this._self, this._then);

  final _SectionDraft _self;
  final $Res Function(_SectionDraft) _then;

/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heading = null,Object? body = null,Object? juniorBody = null,Object? blocks = null,}) {
  return _then(_SectionDraft(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as LocalizedText,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as LocalizedText,juniorBody: null == juniorBody ? _self.juniorBody : juniorBody // ignore: cast_nullable_to_non_nullable
as LocalizedText,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<BlockDraft>,
  ));
}

/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get heading {
  
  return $LocalizedTextCopyWith<$Res>(_self.heading, (value) {
    return _then(_self.copyWith(heading: value));
  });
}/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get body {
  
  return $LocalizedTextCopyWith<$Res>(_self.body, (value) {
    return _then(_self.copyWith(body: value));
  });
}/// Create a copy of SectionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get juniorBody {
  
  return $LocalizedTextCopyWith<$Res>(_self.juniorBody, (value) {
    return _then(_self.copyWith(juniorBody: value));
  });
}
}

/// @nodoc
mixin _$BlockDraft {

 String get id; String get type;/// Callout tone: info, tip or warning.
 String get tone;/// Numbered list instead of bullets.
 bool get ordered;/// Callout or infobox title, table caption.
 LocalizedText get title;/// Quote or callout text.
 LocalizedText get text;/// Who said the quote.
 LocalizedText get attribution;/// Items, one per line.
 LocalizedText get lines;
/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockDraftCopyWith<BlockDraft> get copyWith => _$BlockDraftCopyWithImpl<BlockDraft>(this as BlockDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BlockDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.tone, _this.tone) || other.tone == _this.tone)&&(identical(other.ordered, _this.ordered) || other.ordered == _this.ordered)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.attribution, _this.attribution) || other.attribution == _this.attribution)&&(identical(other.lines, _this.lines) || other.lines == _this.lines));
}


@override
int get hashCode {
  final _this = this as BlockDraft;
  return Object.hash(runtimeType,_this.id,_this.type,_this.tone,_this.ordered,_this.title,_this.text,_this.attribution,_this.lines);
}

@override
String toString() {
  final _this = this as BlockDraft;
  return 'BlockDraft(id: ${_this.id}, type: ${_this.type}, tone: ${_this.tone}, ordered: ${_this.ordered}, title: ${_this.title}, text: ${_this.text}, attribution: ${_this.attribution}, lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $BlockDraftCopyWith<$Res>  {
  factory $BlockDraftCopyWith(BlockDraft value, $Res Function(BlockDraft) _then) = _$BlockDraftCopyWithImpl;
@useResult
$Res call({
 String id, String type, String tone, bool ordered, LocalizedText title, LocalizedText text, LocalizedText attribution, LocalizedText lines
});


$LocalizedTextCopyWith<$Res> get title;$LocalizedTextCopyWith<$Res> get text;$LocalizedTextCopyWith<$Res> get attribution;$LocalizedTextCopyWith<$Res> get lines;

}
/// @nodoc
class _$BlockDraftCopyWithImpl<$Res>
    implements $BlockDraftCopyWith<$Res> {
  _$BlockDraftCopyWithImpl(this._self, this._then);

  final BlockDraft _self;
  final $Res Function(BlockDraft) _then;

/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? tone = null,Object? ordered = null,Object? title = null,Object? text = null,Object? attribution = null,Object? lines = null,}) {
  return _then(BlockDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,ordered: null == ordered ? _self.ordered : ordered // ignore: cast_nullable_to_non_nullable
as bool,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LocalizedText,attribution: null == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as LocalizedText,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}
/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get text {
  
  return $LocalizedTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get attribution {
  
  return $LocalizedTextCopyWith<$Res>(_self.attribution, (value) {
    return _then(_self.copyWith(attribution: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get lines {
  
  return $LocalizedTextCopyWith<$Res>(_self.lines, (value) {
    return _then(_self.copyWith(lines: value));
  });
}
}


/// Adds pattern-matching-related methods to [BlockDraft].
extension BlockDraftPatterns on BlockDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BlockDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BlockDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BlockDraft value)  $default,){
final _that = this;
switch (_that) {
case _BlockDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BlockDraft value)?  $default,){
final _that = this;
switch (_that) {
case _BlockDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String tone,  bool ordered,  LocalizedText title,  LocalizedText text,  LocalizedText attribution,  LocalizedText lines)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BlockDraft() when $default != null:
return $default(_that.id,_that.type,_that.tone,_that.ordered,_that.title,_that.text,_that.attribution,_that.lines);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String tone,  bool ordered,  LocalizedText title,  LocalizedText text,  LocalizedText attribution,  LocalizedText lines)  $default,) {final _that = this;
switch (_that) {
case _BlockDraft():
return $default(_that.id,_that.type,_that.tone,_that.ordered,_that.title,_that.text,_that.attribution,_that.lines);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String tone,  bool ordered,  LocalizedText title,  LocalizedText text,  LocalizedText attribution,  LocalizedText lines)?  $default,) {final _that = this;
switch (_that) {
case _BlockDraft() when $default != null:
return $default(_that.id,_that.type,_that.tone,_that.ordered,_that.title,_that.text,_that.attribution,_that.lines);case _:
  return null;

}
}

}

/// @nodoc


class _BlockDraft implements BlockDraft {
  const _BlockDraft({this.id = '', this.type = 'callout', this.tone = 'info', this.ordered = false, this.title = LocalizedText.empty, this.text = LocalizedText.empty, this.attribution = LocalizedText.empty, this.lines = LocalizedText.empty});
  

@override@JsonKey() final  String id;
@override@JsonKey() final  String type;
/// Callout tone: info, tip or warning.
@override@JsonKey() final  String tone;
/// Numbered list instead of bullets.
@override@JsonKey() final  bool ordered;
/// Callout or infobox title, table caption.
@override@JsonKey() final  LocalizedText title;
/// Quote or callout text.
@override@JsonKey() final  LocalizedText text;
/// Who said the quote.
@override@JsonKey() final  LocalizedText attribution;
/// Items, one per line.
@override@JsonKey() final  LocalizedText lines;

/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockDraftCopyWith<_BlockDraft> get copyWith => __$BlockDraftCopyWithImpl<_BlockDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.ordered, ordered) || other.ordered == ordered)&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text)&&(identical(other.attribution, attribution) || other.attribution == attribution)&&(identical(other.lines, lines) || other.lines == lines));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,tone,ordered,title,text,attribution,lines);
}

@override
String toString() {
    return 'BlockDraft(id: $id, type: $type, tone: $tone, ordered: $ordered, title: $title, text: $text, attribution: $attribution, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$BlockDraftCopyWith<$Res> implements $BlockDraftCopyWith<$Res> {
  factory _$BlockDraftCopyWith(_BlockDraft value, $Res Function(_BlockDraft) _then) = __$BlockDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String tone, bool ordered, LocalizedText title, LocalizedText text, LocalizedText attribution, LocalizedText lines
});


@override $LocalizedTextCopyWith<$Res> get title;@override $LocalizedTextCopyWith<$Res> get text;@override $LocalizedTextCopyWith<$Res> get attribution;@override $LocalizedTextCopyWith<$Res> get lines;

}
/// @nodoc
class __$BlockDraftCopyWithImpl<$Res>
    implements _$BlockDraftCopyWith<$Res> {
  __$BlockDraftCopyWithImpl(this._self, this._then);

  final _BlockDraft _self;
  final $Res Function(_BlockDraft) _then;

/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? tone = null,Object? ordered = null,Object? title = null,Object? text = null,Object? attribution = null,Object? lines = null,}) {
  return _then(_BlockDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,ordered: null == ordered ? _self.ordered : ordered // ignore: cast_nullable_to_non_nullable
as bool,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as LocalizedText,attribution: null == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as LocalizedText,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}

/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get text {
  
  return $LocalizedTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get attribution {
  
  return $LocalizedTextCopyWith<$Res>(_self.attribution, (value) {
    return _then(_self.copyWith(attribution: value));
  });
}/// Create a copy of BlockDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get lines {
  
  return $LocalizedTextCopyWith<$Res>(_self.lines, (value) {
    return _then(_self.copyWith(lines: value));
  });
}
}

/// @nodoc
mixin _$KeyFactDraft {

 LocalizedText get label; LocalizedText get value;
/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyFactDraftCopyWith<KeyFactDraft> get copyWith => _$KeyFactDraftCopyWithImpl<KeyFactDraft>(this as KeyFactDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KeyFactDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyFactDraft&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value));
}


@override
int get hashCode {
  final _this = this as KeyFactDraft;
  return Object.hash(runtimeType,_this.label,_this.value);
}

@override
String toString() {
  final _this = this as KeyFactDraft;
  return 'KeyFactDraft(label: ${_this.label}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $KeyFactDraftCopyWith<$Res>  {
  factory $KeyFactDraftCopyWith(KeyFactDraft value, $Res Function(KeyFactDraft) _then) = _$KeyFactDraftCopyWithImpl;
@useResult
$Res call({
 LocalizedText label, LocalizedText value
});


$LocalizedTextCopyWith<$Res> get label;$LocalizedTextCopyWith<$Res> get value;

}
/// @nodoc
class _$KeyFactDraftCopyWithImpl<$Res>
    implements $KeyFactDraftCopyWith<$Res> {
  _$KeyFactDraftCopyWithImpl(this._self, this._then);

  final KeyFactDraft _self;
  final $Res Function(KeyFactDraft) _then;

/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,}) {
  return _then(KeyFactDraft(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}
/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get value {
  
  return $LocalizedTextCopyWith<$Res>(_self.value, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}


/// Adds pattern-matching-related methods to [KeyFactDraft].
extension KeyFactDraftPatterns on KeyFactDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyFactDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyFactDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyFactDraft value)  $default,){
final _that = this;
switch (_that) {
case _KeyFactDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyFactDraft value)?  $default,){
final _that = this;
switch (_that) {
case _KeyFactDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedText label,  LocalizedText value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeyFactDraft() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedText label,  LocalizedText value)  $default,) {final _that = this;
switch (_that) {
case _KeyFactDraft():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedText label,  LocalizedText value)?  $default,) {final _that = this;
switch (_that) {
case _KeyFactDraft() when $default != null:
return $default(_that.label,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _KeyFactDraft implements KeyFactDraft {
  const _KeyFactDraft({this.label = LocalizedText.empty, this.value = LocalizedText.empty});
  

@override@JsonKey() final  LocalizedText label;
@override@JsonKey() final  LocalizedText value;

/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyFactDraftCopyWith<_KeyFactDraft> get copyWith => __$KeyFactDraftCopyWithImpl<_KeyFactDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyFactDraft&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,value);
}

@override
String toString() {
    return 'KeyFactDraft(label: $label, value: $value)';
}


}

/// @nodoc
abstract mixin class _$KeyFactDraftCopyWith<$Res> implements $KeyFactDraftCopyWith<$Res> {
  factory _$KeyFactDraftCopyWith(_KeyFactDraft value, $Res Function(_KeyFactDraft) _then) = __$KeyFactDraftCopyWithImpl;
@override @useResult
$Res call({
 LocalizedText label, LocalizedText value
});


@override $LocalizedTextCopyWith<$Res> get label;@override $LocalizedTextCopyWith<$Res> get value;

}
/// @nodoc
class __$KeyFactDraftCopyWithImpl<$Res>
    implements _$KeyFactDraftCopyWith<$Res> {
  __$KeyFactDraftCopyWithImpl(this._self, this._then);

  final _KeyFactDraft _self;
  final $Res Function(_KeyFactDraft) _then;

/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,}) {
  return _then(_KeyFactDraft(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}

/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of KeyFactDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get value {
  
  return $LocalizedTextCopyWith<$Res>(_self.value, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}

/// @nodoc
mixin _$GlossaryDraft {

 LocalizedText get term; LocalizedText get definition;
/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlossaryDraftCopyWith<GlossaryDraft> get copyWith => _$GlossaryDraftCopyWithImpl<GlossaryDraft>(this as GlossaryDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GlossaryDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlossaryDraft&&(identical(other.term, _this.term) || other.term == _this.term)&&(identical(other.definition, _this.definition) || other.definition == _this.definition));
}


@override
int get hashCode {
  final _this = this as GlossaryDraft;
  return Object.hash(runtimeType,_this.term,_this.definition);
}

@override
String toString() {
  final _this = this as GlossaryDraft;
  return 'GlossaryDraft(term: ${_this.term}, definition: ${_this.definition})';
}


}

/// @nodoc
abstract mixin class $GlossaryDraftCopyWith<$Res>  {
  factory $GlossaryDraftCopyWith(GlossaryDraft value, $Res Function(GlossaryDraft) _then) = _$GlossaryDraftCopyWithImpl;
@useResult
$Res call({
 LocalizedText term, LocalizedText definition
});


$LocalizedTextCopyWith<$Res> get term;$LocalizedTextCopyWith<$Res> get definition;

}
/// @nodoc
class _$GlossaryDraftCopyWithImpl<$Res>
    implements $GlossaryDraftCopyWith<$Res> {
  _$GlossaryDraftCopyWithImpl(this._self, this._then);

  final GlossaryDraft _self;
  final $Res Function(GlossaryDraft) _then;

/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? term = null,Object? definition = null,}) {
  return _then(GlossaryDraft(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as LocalizedText,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}
/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get term {
  
  return $LocalizedTextCopyWith<$Res>(_self.term, (value) {
    return _then(_self.copyWith(term: value));
  });
}/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get definition {
  
  return $LocalizedTextCopyWith<$Res>(_self.definition, (value) {
    return _then(_self.copyWith(definition: value));
  });
}
}


/// Adds pattern-matching-related methods to [GlossaryDraft].
extension GlossaryDraftPatterns on GlossaryDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlossaryDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlossaryDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlossaryDraft value)  $default,){
final _that = this;
switch (_that) {
case _GlossaryDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlossaryDraft value)?  $default,){
final _that = this;
switch (_that) {
case _GlossaryDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedText term,  LocalizedText definition)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlossaryDraft() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedText term,  LocalizedText definition)  $default,) {final _that = this;
switch (_that) {
case _GlossaryDraft():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedText term,  LocalizedText definition)?  $default,) {final _that = this;
switch (_that) {
case _GlossaryDraft() when $default != null:
return $default(_that.term,_that.definition);case _:
  return null;

}
}

}

/// @nodoc


class _GlossaryDraft implements GlossaryDraft {
  const _GlossaryDraft({this.term = LocalizedText.empty, this.definition = LocalizedText.empty});
  

@override@JsonKey() final  LocalizedText term;
@override@JsonKey() final  LocalizedText definition;

/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlossaryDraftCopyWith<_GlossaryDraft> get copyWith => __$GlossaryDraftCopyWithImpl<_GlossaryDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlossaryDraft&&(identical(other.term, term) || other.term == term)&&(identical(other.definition, definition) || other.definition == definition));
}


@override
int get hashCode {
    return Object.hash(runtimeType,term,definition);
}

@override
String toString() {
    return 'GlossaryDraft(term: $term, definition: $definition)';
}


}

/// @nodoc
abstract mixin class _$GlossaryDraftCopyWith<$Res> implements $GlossaryDraftCopyWith<$Res> {
  factory _$GlossaryDraftCopyWith(_GlossaryDraft value, $Res Function(_GlossaryDraft) _then) = __$GlossaryDraftCopyWithImpl;
@override @useResult
$Res call({
 LocalizedText term, LocalizedText definition
});


@override $LocalizedTextCopyWith<$Res> get term;@override $LocalizedTextCopyWith<$Res> get definition;

}
/// @nodoc
class __$GlossaryDraftCopyWithImpl<$Res>
    implements _$GlossaryDraftCopyWith<$Res> {
  __$GlossaryDraftCopyWithImpl(this._self, this._then);

  final _GlossaryDraft _self;
  final $Res Function(_GlossaryDraft) _then;

/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? term = null,Object? definition = null,}) {
  return _then(_GlossaryDraft(
term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as LocalizedText,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}

/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get term {
  
  return $LocalizedTextCopyWith<$Res>(_self.term, (value) {
    return _then(_self.copyWith(term: value));
  });
}/// Create a copy of GlossaryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get definition {
  
  return $LocalizedTextCopyWith<$Res>(_self.definition, (value) {
    return _then(_self.copyWith(definition: value));
  });
}
}

/// @nodoc
mixin _$SourceRef {

 String get title; String get url;/// What `[^id]` citation markers in the text point to (optional).
 String get id;
/// Create a copy of SourceRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceRefCopyWith<SourceRef> get copyWith => _$SourceRefCopyWithImpl<SourceRef>(this as SourceRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SourceRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceRef&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as SourceRef;
  return Object.hash(runtimeType,_this.title,_this.url,_this.id);
}

@override
String toString() {
  final _this = this as SourceRef;
  return 'SourceRef(title: ${_this.title}, url: ${_this.url}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SourceRefCopyWith<$Res>  {
  factory $SourceRefCopyWith(SourceRef value, $Res Function(SourceRef) _then) = _$SourceRefCopyWithImpl;
@useResult
$Res call({
 String title, String url, String id
});




}
/// @nodoc
class _$SourceRefCopyWithImpl<$Res>
    implements $SourceRefCopyWith<$Res> {
  _$SourceRefCopyWithImpl(this._self, this._then);

  final SourceRef _self;
  final $Res Function(SourceRef) _then;

/// Create a copy of SourceRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? url = null,Object? id = null,}) {
  return _then(SourceRef(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SourceRef].
extension SourceRefPatterns on SourceRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SourceRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SourceRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SourceRef value)  $default,){
final _that = this;
switch (_that) {
case _SourceRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SourceRef value)?  $default,){
final _that = this;
switch (_that) {
case _SourceRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String url,  String id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SourceRef() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String url,  String id)  $default,) {final _that = this;
switch (_that) {
case _SourceRef():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String url,  String id)?  $default,) {final _that = this;
switch (_that) {
case _SourceRef() when $default != null:
return $default(_that.title,_that.url,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _SourceRef implements SourceRef {
  const _SourceRef({this.title = '', this.url = '', this.id = ''});
  

@override@JsonKey() final  String title;
@override@JsonKey() final  String url;
/// What `[^id]` citation markers in the text point to (optional).
@override@JsonKey() final  String id;

/// Create a copy of SourceRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceRefCopyWith<_SourceRef> get copyWith => __$SourceRefCopyWithImpl<_SourceRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceRef&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,url,id);
}

@override
String toString() {
    return 'SourceRef(title: $title, url: $url, id: $id)';
}


}

/// @nodoc
abstract mixin class _$SourceRefCopyWith<$Res> implements $SourceRefCopyWith<$Res> {
  factory _$SourceRefCopyWith(_SourceRef value, $Res Function(_SourceRef) _then) = __$SourceRefCopyWithImpl;
@override @useResult
$Res call({
 String title, String url, String id
});




}
/// @nodoc
class __$SourceRefCopyWithImpl<$Res>
    implements _$SourceRefCopyWith<$Res> {
  __$SourceRefCopyWithImpl(this._self, this._then);

  final _SourceRef _self;
  final $Res Function(_SourceRef) _then;

/// Create a copy of SourceRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? url = null,Object? id = null,}) {
  return _then(_SourceRef(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ConnectionDraft {

 String get type; String get articleId;
/// Create a copy of ConnectionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectionDraftCopyWith<ConnectionDraft> get copyWith => _$ConnectionDraftCopyWithImpl<ConnectionDraft>(this as ConnectionDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConnectionDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectionDraft&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId));
}


@override
int get hashCode {
  final _this = this as ConnectionDraft;
  return Object.hash(runtimeType,_this.type,_this.articleId);
}

@override
String toString() {
  final _this = this as ConnectionDraft;
  return 'ConnectionDraft(type: ${_this.type}, articleId: ${_this.articleId})';
}


}

/// @nodoc
abstract mixin class $ConnectionDraftCopyWith<$Res>  {
  factory $ConnectionDraftCopyWith(ConnectionDraft value, $Res Function(ConnectionDraft) _then) = _$ConnectionDraftCopyWithImpl;
@useResult
$Res call({
 String type, String articleId
});




}
/// @nodoc
class _$ConnectionDraftCopyWithImpl<$Res>
    implements $ConnectionDraftCopyWith<$Res> {
  _$ConnectionDraftCopyWithImpl(this._self, this._then);

  final ConnectionDraft _self;
  final $Res Function(ConnectionDraft) _then;

/// Create a copy of ConnectionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? articleId = null,}) {
  return _then(ConnectionDraft(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,articleId: null == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectionDraft].
extension ConnectionDraftPatterns on ConnectionDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectionDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectionDraft value)  $default,){
final _that = this;
switch (_that) {
case _ConnectionDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectionDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String articleId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectionDraft() when $default != null:
return $default(_that.type,_that.articleId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String articleId)  $default,) {final _that = this;
switch (_that) {
case _ConnectionDraft():
return $default(_that.type,_that.articleId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String articleId)?  $default,) {final _that = this;
switch (_that) {
case _ConnectionDraft() when $default != null:
return $default(_that.type,_that.articleId);case _:
  return null;

}
}

}

/// @nodoc


class _ConnectionDraft implements ConnectionDraft {
  const _ConnectionDraft({required this.type, required this.articleId});
  

@override final  String type;
@override final  String articleId;

/// Create a copy of ConnectionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectionDraftCopyWith<_ConnectionDraft> get copyWith => __$ConnectionDraftCopyWithImpl<_ConnectionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectionDraft&&(identical(other.type, type) || other.type == type)&&(identical(other.articleId, articleId) || other.articleId == articleId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,articleId);
}

@override
String toString() {
    return 'ConnectionDraft(type: $type, articleId: $articleId)';
}


}

/// @nodoc
abstract mixin class _$ConnectionDraftCopyWith<$Res> implements $ConnectionDraftCopyWith<$Res> {
  factory _$ConnectionDraftCopyWith(_ConnectionDraft value, $Res Function(_ConnectionDraft) _then) = __$ConnectionDraftCopyWithImpl;
@override @useResult
$Res call({
 String type, String articleId
});




}
/// @nodoc
class __$ConnectionDraftCopyWithImpl<$Res>
    implements _$ConnectionDraftCopyWith<$Res> {
  __$ConnectionDraftCopyWithImpl(this._self, this._then);

  final _ConnectionDraft _self;
  final $Res Function(_ConnectionDraft) _then;

/// Create a copy of ConnectionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? articleId = null,}) {
  return _then(_ConnectionDraft(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,articleId: null == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
