// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_source_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentSourceModel {

 String get id; String get name; String get creditLine; String? get url;
/// Create a copy of ContentSourceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentSourceModelCopyWith<ContentSourceModel> get copyWith => _$ContentSourceModelCopyWithImpl<ContentSourceModel>(this as ContentSourceModel, _$identity);

  /// Serializes this ContentSourceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentSourceModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentSourceModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.creditLine, _this.creditLine) || other.creditLine == _this.creditLine)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentSourceModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.creditLine,_this.url);
}

@override
String toString() {
  final _this = this as ContentSourceModel;
  return 'ContentSourceModel(id: ${_this.id}, name: ${_this.name}, creditLine: ${_this.creditLine}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $ContentSourceModelCopyWith<$Res>  {
  factory $ContentSourceModelCopyWith(ContentSourceModel value, $Res Function(ContentSourceModel) _then) = _$ContentSourceModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String creditLine, String? url
});




}
/// @nodoc
class _$ContentSourceModelCopyWithImpl<$Res>
    implements $ContentSourceModelCopyWith<$Res> {
  _$ContentSourceModelCopyWithImpl(this._self, this._then);

  final ContentSourceModel _self;
  final $Res Function(ContentSourceModel) _then;

/// Create a copy of ContentSourceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? creditLine = null,Object? url = freezed,}) {
  return _then(ContentSourceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentSourceModel].
extension ContentSourceModelPatterns on ContentSourceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentSourceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentSourceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentSourceModel value)  $default,){
final _that = this;
switch (_that) {
case _ContentSourceModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentSourceModel value)?  $default,){
final _that = this;
switch (_that) {
case _ContentSourceModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String creditLine,  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentSourceModel() when $default != null:
return $default(_that.id,_that.name,_that.creditLine,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String creditLine,  String? url)  $default,) {final _that = this;
switch (_that) {
case _ContentSourceModel():
return $default(_that.id,_that.name,_that.creditLine,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String creditLine,  String? url)?  $default,) {final _that = this;
switch (_that) {
case _ContentSourceModel() when $default != null:
return $default(_that.id,_that.name,_that.creditLine,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentSourceModel extends ContentSourceModel {
  const _ContentSourceModel({required this.id, this.name = '', this.creditLine = '', this.url}): super._();
  factory _ContentSourceModel.fromJson(Map<String, dynamic> json) => _$ContentSourceModelFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@JsonKey() final  String creditLine;
@override final  String? url;

/// Create a copy of ContentSourceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentSourceModelCopyWith<_ContentSourceModel> get copyWith => __$ContentSourceModelCopyWithImpl<_ContentSourceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentSourceModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentSourceModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.creditLine, creditLine) || other.creditLine == creditLine)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,creditLine,url);
}

@override
String toString() {
    return 'ContentSourceModel(id: $id, name: $name, creditLine: $creditLine, url: $url)';
}


}

/// @nodoc
abstract mixin class _$ContentSourceModelCopyWith<$Res> implements $ContentSourceModelCopyWith<$Res> {
  factory _$ContentSourceModelCopyWith(_ContentSourceModel value, $Res Function(_ContentSourceModel) _then) = __$ContentSourceModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String creditLine, String? url
});




}
/// @nodoc
class __$ContentSourceModelCopyWithImpl<$Res>
    implements _$ContentSourceModelCopyWith<$Res> {
  __$ContentSourceModelCopyWithImpl(this._self, this._then);

  final _ContentSourceModel _self;
  final $Res Function(_ContentSourceModel) _then;

/// Create a copy of ContentSourceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? creditLine = null,Object? url = freezed,}) {
  return _then(_ContentSourceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,creditLine: null == creditLine ? _self.creditLine : creditLine // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
