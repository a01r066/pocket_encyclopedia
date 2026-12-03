// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_schedule_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyScheduleModel {

 String? get articleId; String? get hook; String? get quizId; int? get questionIndex;
/// Create a copy of DailyScheduleModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyScheduleModelCopyWith<DailyScheduleModel> get copyWith => _$DailyScheduleModelCopyWithImpl<DailyScheduleModel>(this as DailyScheduleModel, _$identity);

  /// Serializes this DailyScheduleModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyScheduleModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyScheduleModel&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId)&&(identical(other.hook, _this.hook) || other.hook == _this.hook)&&(identical(other.quizId, _this.quizId) || other.quizId == _this.quizId)&&(identical(other.questionIndex, _this.questionIndex) || other.questionIndex == _this.questionIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyScheduleModel;
  return Object.hash(runtimeType,_this.articleId,_this.hook,_this.quizId,_this.questionIndex);
}

@override
String toString() {
  final _this = this as DailyScheduleModel;
  return 'DailyScheduleModel(articleId: ${_this.articleId}, hook: ${_this.hook}, quizId: ${_this.quizId}, questionIndex: ${_this.questionIndex})';
}


}

/// @nodoc
abstract mixin class $DailyScheduleModelCopyWith<$Res>  {
  factory $DailyScheduleModelCopyWith(DailyScheduleModel value, $Res Function(DailyScheduleModel) _then) = _$DailyScheduleModelCopyWithImpl;
@useResult
$Res call({
 String? articleId, String? hook, String? quizId, int? questionIndex
});




}
/// @nodoc
class _$DailyScheduleModelCopyWithImpl<$Res>
    implements $DailyScheduleModelCopyWith<$Res> {
  _$DailyScheduleModelCopyWithImpl(this._self, this._then);

  final DailyScheduleModel _self;
  final $Res Function(DailyScheduleModel) _then;

/// Create a copy of DailyScheduleModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? articleId = freezed,Object? hook = freezed,Object? quizId = freezed,Object? questionIndex = freezed,}) {
  return _then(DailyScheduleModel(
articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,hook: freezed == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String?,quizId: freezed == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String?,questionIndex: freezed == questionIndex ? _self.questionIndex : questionIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyScheduleModel].
extension DailyScheduleModelPatterns on DailyScheduleModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyScheduleModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyScheduleModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyScheduleModel value)  $default,){
final _that = this;
switch (_that) {
case _DailyScheduleModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyScheduleModel value)?  $default,){
final _that = this;
switch (_that) {
case _DailyScheduleModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? articleId,  String? hook,  String? quizId,  int? questionIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyScheduleModel() when $default != null:
return $default(_that.articleId,_that.hook,_that.quizId,_that.questionIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? articleId,  String? hook,  String? quizId,  int? questionIndex)  $default,) {final _that = this;
switch (_that) {
case _DailyScheduleModel():
return $default(_that.articleId,_that.hook,_that.quizId,_that.questionIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? articleId,  String? hook,  String? quizId,  int? questionIndex)?  $default,) {final _that = this;
switch (_that) {
case _DailyScheduleModel() when $default != null:
return $default(_that.articleId,_that.hook,_that.quizId,_that.questionIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyScheduleModel implements DailyScheduleModel {
  const _DailyScheduleModel({this.articleId, this.hook, this.quizId, this.questionIndex});
  factory _DailyScheduleModel.fromJson(Map<String, dynamic> json) => _$DailyScheduleModelFromJson(json);

@override final  String? articleId;
@override final  String? hook;
@override final  String? quizId;
@override final  int? questionIndex;

/// Create a copy of DailyScheduleModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyScheduleModelCopyWith<_DailyScheduleModel> get copyWith => __$DailyScheduleModelCopyWithImpl<_DailyScheduleModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyScheduleModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyScheduleModel&&(identical(other.articleId, articleId) || other.articleId == articleId)&&(identical(other.hook, hook) || other.hook == hook)&&(identical(other.quizId, quizId) || other.quizId == quizId)&&(identical(other.questionIndex, questionIndex) || other.questionIndex == questionIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,articleId,hook,quizId,questionIndex);
}

@override
String toString() {
    return 'DailyScheduleModel(articleId: $articleId, hook: $hook, quizId: $quizId, questionIndex: $questionIndex)';
}


}

/// @nodoc
abstract mixin class _$DailyScheduleModelCopyWith<$Res> implements $DailyScheduleModelCopyWith<$Res> {
  factory _$DailyScheduleModelCopyWith(_DailyScheduleModel value, $Res Function(_DailyScheduleModel) _then) = __$DailyScheduleModelCopyWithImpl;
@override @useResult
$Res call({
 String? articleId, String? hook, String? quizId, int? questionIndex
});




}
/// @nodoc
class __$DailyScheduleModelCopyWithImpl<$Res>
    implements _$DailyScheduleModelCopyWith<$Res> {
  __$DailyScheduleModelCopyWithImpl(this._self, this._then);

  final _DailyScheduleModel _self;
  final $Res Function(_DailyScheduleModel) _then;

/// Create a copy of DailyScheduleModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? articleId = freezed,Object? hook = freezed,Object? quizId = freezed,Object? questionIndex = freezed,}) {
  return _then(_DailyScheduleModel(
articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,hook: freezed == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String?,quizId: freezed == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String?,questionIndex: freezed == questionIndex ? _self.questionIndex : questionIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
