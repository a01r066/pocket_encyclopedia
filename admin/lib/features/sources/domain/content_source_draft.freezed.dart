// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_source_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContentSourceDraft {

 String get id; LocalizedText get name; LocalizedText get creditLine; String get url; String? get lastPackageId; Timestamp? get updatedAt; String? get updatedBy; Map<String, dynamic> get otherI18n; Map<String, dynamic> get passthrough;
/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentSourceDraftCopyWith<ContentSourceDraft> get copyWith => _$ContentSourceDraftCopyWithImpl<ContentSourceDraft>(this as ContentSourceDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContentSourceDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentSourceDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.creditLine, _this.creditLine) || other.creditLine == _this.creditLine)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.lastPackageId, _this.lastPackageId) || other.lastPackageId == _this.lastPackageId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _this.otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _this.passthrough));
}


@override
int get hashCode {
  final _this = this as ContentSourceDraft;
  return Object.hash(runtimeType,_this.id,_this.name,_this.creditLine,_this.url,_this.lastPackageId,_this.updatedAt,_this.updatedBy,const DeepCollectionEquality().hash(_this.otherI18n),const DeepCollectionEquality().hash(_this.passthrough));
}

@override
String toString() {
  final _this = this as ContentSourceDraft;
  return 'ContentSourceDraft(id: ${_this.id}, name: ${_this.name}, creditLine: ${_this.creditLine}, url: ${_this.url}, lastPackageId: ${_this.lastPackageId}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy}, otherI18n: ${_this.otherI18n}, passthrough: ${_this.passthrough})';
}


}

/// @nodoc
abstract mixin class $ContentSourceDraftCopyWith<$Res>  {
  factory $ContentSourceDraftCopyWith(ContentSourceDraft value, $Res Function(ContentSourceDraft) _then) = _$ContentSourceDraftCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedText name, LocalizedText creditLine, String url, String? lastPackageId, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


$LocalizedTextCopyWith<$Res> get name;$LocalizedTextCopyWith<$Res> get creditLine;

}
/// @nodoc
class _$ContentSourceDraftCopyWithImpl<$Res>
    implements $ContentSourceDraftCopyWith<$Res> {
  _$ContentSourceDraftCopyWithImpl(this._self, this._then);

  final ContentSourceDraft _self;
  final $Res Function(ContentSourceDraft) _then;

/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? creditLine = null,Object? url = null,Object? lastPackageId = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(ContentSourceDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as LocalizedText,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,lastPackageId: freezed == lastPackageId ? _self.lastPackageId : lastPackageId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self.otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self.passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get creditLine {
  
  return $LocalizedTextCopyWith<$Res>(_self.creditLine, (value) {
    return _then(_self.copyWith(creditLine: value));
  });
}
}


/// Adds pattern-matching-related methods to [ContentSourceDraft].
extension ContentSourceDraftPatterns on ContentSourceDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentSourceDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentSourceDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentSourceDraft value)  $default,){
final _that = this;
switch (_that) {
case _ContentSourceDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentSourceDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ContentSourceDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedText name,  LocalizedText creditLine,  String url,  String? lastPackageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentSourceDraft() when $default != null:
return $default(_that.id,_that.name,_that.creditLine,_that.url,_that.lastPackageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedText name,  LocalizedText creditLine,  String url,  String? lastPackageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)  $default,) {final _that = this;
switch (_that) {
case _ContentSourceDraft():
return $default(_that.id,_that.name,_that.creditLine,_that.url,_that.lastPackageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedText name,  LocalizedText creditLine,  String url,  String? lastPackageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,) {final _that = this;
switch (_that) {
case _ContentSourceDraft() when $default != null:
return $default(_that.id,_that.name,_that.creditLine,_that.url,_that.lastPackageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
  return null;

}
}

}

/// @nodoc


class _ContentSourceDraft implements ContentSourceDraft {
  const _ContentSourceDraft({required this.id, this.name = LocalizedText.empty, this.creditLine = LocalizedText.empty, this.url = '', this.lastPackageId, this.updatedAt, this.updatedBy,  Map<String, dynamic> otherI18n = const {},  Map<String, dynamic> passthrough = const {}}): _otherI18n = otherI18n,_passthrough = passthrough;
  

@override final  String id;
@override@JsonKey() final  LocalizedText name;
@override@JsonKey() final  LocalizedText creditLine;
@override@JsonKey() final  String url;
@override final  String? lastPackageId;
@override final  Timestamp? updatedAt;
@override final  String? updatedBy;
 final  Map<String, dynamic> _otherI18n;
@override@JsonKey() Map<String, dynamic> get otherI18n {
  if (_otherI18n is EqualUnmodifiableMapView) return _otherI18n;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_otherI18n);
}

 final  Map<String, dynamic> _passthrough;
@override@JsonKey() Map<String, dynamic> get passthrough {
  if (_passthrough is EqualUnmodifiableMapView) return _passthrough;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_passthrough);
}


/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentSourceDraftCopyWith<_ContentSourceDraft> get copyWith => __$ContentSourceDraftCopyWithImpl<_ContentSourceDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentSourceDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.creditLine, creditLine) || other.creditLine == creditLine)&&(identical(other.url, url) || other.url == url)&&(identical(other.lastPackageId, lastPackageId) || other.lastPackageId == lastPackageId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _passthrough));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,creditLine,url,lastPackageId,updatedAt,updatedBy,const DeepCollectionEquality().hash(_otherI18n),const DeepCollectionEquality().hash(_passthrough));
}

@override
String toString() {
    return 'ContentSourceDraft(id: $id, name: $name, creditLine: $creditLine, url: $url, lastPackageId: $lastPackageId, updatedAt: $updatedAt, updatedBy: $updatedBy, otherI18n: $otherI18n, passthrough: $passthrough)';
}


}

/// @nodoc
abstract mixin class _$ContentSourceDraftCopyWith<$Res> implements $ContentSourceDraftCopyWith<$Res> {
  factory _$ContentSourceDraftCopyWith(_ContentSourceDraft value, $Res Function(_ContentSourceDraft) _then) = __$ContentSourceDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedText name, LocalizedText creditLine, String url, String? lastPackageId, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


@override $LocalizedTextCopyWith<$Res> get name;@override $LocalizedTextCopyWith<$Res> get creditLine;

}
/// @nodoc
class __$ContentSourceDraftCopyWithImpl<$Res>
    implements _$ContentSourceDraftCopyWith<$Res> {
  __$ContentSourceDraftCopyWithImpl(this._self, this._then);

  final _ContentSourceDraft _self;
  final $Res Function(_ContentSourceDraft) _then;

/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? creditLine = null,Object? url = null,Object? lastPackageId = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(_ContentSourceDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as LocalizedText,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,lastPackageId: freezed == lastPackageId ? _self.lastPackageId : lastPackageId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self._otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self._passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of ContentSourceDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get creditLine {
  
  return $LocalizedTextCopyWith<$Res>(_self.creditLine, (value) {
    return _then(_self.copyWith(creditLine: value));
  });
}
}

/// @nodoc
mixin _$ContentPackage {

 String get packageId; String get version; String get sourceId; String get sourceName; List<String> get languages; Map<String, int> get counts; bool get published; DateTime? get importedAt;
/// Create a copy of ContentPackage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentPackageCopyWith<ContentPackage> get copyWith => _$ContentPackageCopyWithImpl<ContentPackage>(this as ContentPackage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContentPackage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentPackage&&(identical(other.packageId, _this.packageId) || other.packageId == _this.packageId)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.sourceId, _this.sourceId) || other.sourceId == _this.sourceId)&&(identical(other.sourceName, _this.sourceName) || other.sourceName == _this.sourceName)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&const DeepCollectionEquality().equals(other.counts, _this.counts)&&(identical(other.published, _this.published) || other.published == _this.published)&&(identical(other.importedAt, _this.importedAt) || other.importedAt == _this.importedAt));
}


@override
int get hashCode {
  final _this = this as ContentPackage;
  return Object.hash(runtimeType,_this.packageId,_this.version,_this.sourceId,_this.sourceName,const DeepCollectionEquality().hash(_this.languages),const DeepCollectionEquality().hash(_this.counts),_this.published,_this.importedAt);
}

@override
String toString() {
  final _this = this as ContentPackage;
  return 'ContentPackage(packageId: ${_this.packageId}, version: ${_this.version}, sourceId: ${_this.sourceId}, sourceName: ${_this.sourceName}, languages: ${_this.languages}, counts: ${_this.counts}, published: ${_this.published}, importedAt: ${_this.importedAt})';
}


}

/// @nodoc
abstract mixin class $ContentPackageCopyWith<$Res>  {
  factory $ContentPackageCopyWith(ContentPackage value, $Res Function(ContentPackage) _then) = _$ContentPackageCopyWithImpl;
@useResult
$Res call({
 String packageId, String version, String sourceId, String sourceName, List<String> languages, Map<String, int> counts, bool published, DateTime? importedAt
});




}
/// @nodoc
class _$ContentPackageCopyWithImpl<$Res>
    implements $ContentPackageCopyWith<$Res> {
  _$ContentPackageCopyWithImpl(this._self, this._then);

  final ContentPackage _self;
  final $Res Function(ContentPackage) _then;

/// Create a copy of ContentPackage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packageId = null,Object? version = null,Object? sourceId = null,Object? sourceName = null,Object? languages = null,Object? counts = null,Object? published = null,Object? importedAt = freezed,}) {
  return _then(ContentPackage(
packageId: null == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,sourceId: null == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String,sourceName: null == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,published: null == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as bool,importedAt: freezed == importedAt ? _self.importedAt : importedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentPackage].
extension ContentPackagePatterns on ContentPackage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentPackage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentPackage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentPackage value)  $default,){
final _that = this;
switch (_that) {
case _ContentPackage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentPackage value)?  $default,){
final _that = this;
switch (_that) {
case _ContentPackage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packageId,  String version,  String sourceId,  String sourceName,  List<String> languages,  Map<String, int> counts,  bool published,  DateTime? importedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentPackage() when $default != null:
return $default(_that.packageId,_that.version,_that.sourceId,_that.sourceName,_that.languages,_that.counts,_that.published,_that.importedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packageId,  String version,  String sourceId,  String sourceName,  List<String> languages,  Map<String, int> counts,  bool published,  DateTime? importedAt)  $default,) {final _that = this;
switch (_that) {
case _ContentPackage():
return $default(_that.packageId,_that.version,_that.sourceId,_that.sourceName,_that.languages,_that.counts,_that.published,_that.importedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packageId,  String version,  String sourceId,  String sourceName,  List<String> languages,  Map<String, int> counts,  bool published,  DateTime? importedAt)?  $default,) {final _that = this;
switch (_that) {
case _ContentPackage() when $default != null:
return $default(_that.packageId,_that.version,_that.sourceId,_that.sourceName,_that.languages,_that.counts,_that.published,_that.importedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ContentPackage implements ContentPackage {
  const _ContentPackage({required this.packageId, this.version = '', this.sourceId = '', this.sourceName = '',  List<String> languages = const [],  Map<String, int> counts = const {}, this.published = false, this.importedAt}): _languages = languages,_counts = counts;
  

@override final  String packageId;
@override@JsonKey() final  String version;
@override@JsonKey() final  String sourceId;
@override@JsonKey() final  String sourceName;
 final  List<String> _languages;
@override@JsonKey() List<String> get languages {
  if (_languages is EqualUnmodifiableListView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_languages);
}

 final  Map<String, int> _counts;
@override@JsonKey() Map<String, int> get counts {
  if (_counts is EqualUnmodifiableMapView) return _counts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_counts);
}

@override@JsonKey() final  bool published;
@override final  DateTime? importedAt;

/// Create a copy of ContentPackage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentPackageCopyWith<_ContentPackage> get copyWith => __$ContentPackageCopyWithImpl<_ContentPackage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentPackage&&(identical(other.packageId, packageId) || other.packageId == packageId)&&(identical(other.version, version) || other.version == version)&&(identical(other.sourceId, sourceId) || other.sourceId == sourceId)&&(identical(other.sourceName, sourceName) || other.sourceName == sourceName)&&const DeepCollectionEquality().equals(other.languages, _languages)&&const DeepCollectionEquality().equals(other.counts, _counts)&&(identical(other.published, published) || other.published == published)&&(identical(other.importedAt, importedAt) || other.importedAt == importedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,packageId,version,sourceId,sourceName,const DeepCollectionEquality().hash(_languages),const DeepCollectionEquality().hash(_counts),published,importedAt);
}

@override
String toString() {
    return 'ContentPackage(packageId: $packageId, version: $version, sourceId: $sourceId, sourceName: $sourceName, languages: $languages, counts: $counts, published: $published, importedAt: $importedAt)';
}


}

/// @nodoc
abstract mixin class _$ContentPackageCopyWith<$Res> implements $ContentPackageCopyWith<$Res> {
  factory _$ContentPackageCopyWith(_ContentPackage value, $Res Function(_ContentPackage) _then) = __$ContentPackageCopyWithImpl;
@override @useResult
$Res call({
 String packageId, String version, String sourceId, String sourceName, List<String> languages, Map<String, int> counts, bool published, DateTime? importedAt
});




}
/// @nodoc
class __$ContentPackageCopyWithImpl<$Res>
    implements _$ContentPackageCopyWith<$Res> {
  __$ContentPackageCopyWithImpl(this._self, this._then);

  final _ContentPackage _self;
  final $Res Function(_ContentPackage) _then;

/// Create a copy of ContentPackage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packageId = null,Object? version = null,Object? sourceId = null,Object? sourceName = null,Object? languages = null,Object? counts = null,Object? published = null,Object? importedAt = freezed,}) {
  return _then(_ContentPackage(
packageId: null == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,sourceId: null == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String,sourceName: null == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,counts: null == counts ? _self._counts : counts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,published: null == published ? _self.published : published // ignore: cast_nullable_to_non_nullable
as bool,importedAt: freezed == importedAt ? _self.importedAt : importedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
