// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoryDraft {

 String get id; LocalizedText get title; LocalizedText get description; String get icon; String get accent; int get order;/// The subject this one sits under (one level only); null at the top.
 String? get parentId; String? get packageId; Timestamp? get updatedAt; String? get updatedBy; Map<String, dynamic> get otherI18n; Map<String, dynamic> get passthrough;
/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryDraftCopyWith<CategoryDraft> get copyWith => _$CategoryDraftCopyWithImpl<CategoryDraft>(this as CategoryDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategoryDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.packageId, _this.packageId) || other.packageId == _this.packageId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _this.otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _this.passthrough));
}


@override
int get hashCode {
  final _this = this as CategoryDraft;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.icon,_this.accent,_this.order,_this.parentId,_this.packageId,_this.updatedAt,_this.updatedBy,const DeepCollectionEquality().hash(_this.otherI18n),const DeepCollectionEquality().hash(_this.passthrough));
}

@override
String toString() {
  final _this = this as CategoryDraft;
  return 'CategoryDraft(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, icon: ${_this.icon}, accent: ${_this.accent}, order: ${_this.order}, parentId: ${_this.parentId}, packageId: ${_this.packageId}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy}, otherI18n: ${_this.otherI18n}, passthrough: ${_this.passthrough})';
}


}

/// @nodoc
abstract mixin class $CategoryDraftCopyWith<$Res>  {
  factory $CategoryDraftCopyWith(CategoryDraft value, $Res Function(CategoryDraft) _then) = _$CategoryDraftCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedText title, LocalizedText description, String icon, String accent, int order, String? parentId, String? packageId, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


$LocalizedTextCopyWith<$Res> get title;$LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class _$CategoryDraftCopyWithImpl<$Res>
    implements $CategoryDraftCopyWith<$Res> {
  _$CategoryDraftCopyWithImpl(this._self, this._then);

  final CategoryDraft _self;
  final $Res Function(CategoryDraft) _then;

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? icon = null,Object? accent = null,Object? order = null,Object? parentId = freezed,Object? packageId = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(CategoryDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self.otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self.passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryDraft].
extension CategoryDraftPatterns on CategoryDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryDraft value)  $default,){
final _that = this;
switch (_that) {
case _CategoryDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryDraft value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedText title,  LocalizedText description,  String icon,  String accent,  int order,  String? parentId,  String? packageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.icon,_that.accent,_that.order,_that.parentId,_that.packageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedText title,  LocalizedText description,  String icon,  String accent,  int order,  String? parentId,  String? packageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)  $default,) {final _that = this;
switch (_that) {
case _CategoryDraft():
return $default(_that.id,_that.title,_that.description,_that.icon,_that.accent,_that.order,_that.parentId,_that.packageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedText title,  LocalizedText description,  String icon,  String accent,  int order,  String? parentId,  String? packageId,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,) {final _that = this;
switch (_that) {
case _CategoryDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.icon,_that.accent,_that.order,_that.parentId,_that.packageId,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryDraft implements CategoryDraft {
  const _CategoryDraft({required this.id, this.title = LocalizedText.empty, this.description = LocalizedText.empty, this.icon = 'other', this.accent = '#3D6B7D', this.order = 0, this.parentId, this.packageId, this.updatedAt, this.updatedBy,  Map<String, dynamic> otherI18n = const {},  Map<String, dynamic> passthrough = const {}}): _otherI18n = otherI18n,_passthrough = passthrough;
  

@override final  String id;
@override@JsonKey() final  LocalizedText title;
@override@JsonKey() final  LocalizedText description;
@override@JsonKey() final  String icon;
@override@JsonKey() final  String accent;
@override@JsonKey() final  int order;
/// The subject this one sits under (one level only); null at the top.
@override final  String? parentId;
@override final  String? packageId;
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


/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryDraftCopyWith<_CategoryDraft> get copyWith => __$CategoryDraftCopyWithImpl<_CategoryDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.accent, accent) || other.accent == accent)&&(identical(other.order, order) || other.order == order)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.packageId, packageId) || other.packageId == packageId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _passthrough));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,icon,accent,order,parentId,packageId,updatedAt,updatedBy,const DeepCollectionEquality().hash(_otherI18n),const DeepCollectionEquality().hash(_passthrough));
}

@override
String toString() {
    return 'CategoryDraft(id: $id, title: $title, description: $description, icon: $icon, accent: $accent, order: $order, parentId: $parentId, packageId: $packageId, updatedAt: $updatedAt, updatedBy: $updatedBy, otherI18n: $otherI18n, passthrough: $passthrough)';
}


}

/// @nodoc
abstract mixin class _$CategoryDraftCopyWith<$Res> implements $CategoryDraftCopyWith<$Res> {
  factory _$CategoryDraftCopyWith(_CategoryDraft value, $Res Function(_CategoryDraft) _then) = __$CategoryDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedText title, LocalizedText description, String icon, String accent, int order, String? parentId, String? packageId, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


@override $LocalizedTextCopyWith<$Res> get title;@override $LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class __$CategoryDraftCopyWithImpl<$Res>
    implements _$CategoryDraftCopyWith<$Res> {
  __$CategoryDraftCopyWithImpl(this._self, this._then);

  final _CategoryDraft _self;
  final $Res Function(_CategoryDraft) _then;

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? icon = null,Object? accent = null,Object? order = null,Object? parentId = freezed,Object? packageId = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(_CategoryDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self._otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self._passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of CategoryDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}

// dart format on
