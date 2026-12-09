// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DailyEntry {

 String get dateKey; String? get articleId;/// A one-line teaser shown on the Curiosity card.
 LocalizedText get hook; String? get quizId; int? get questionIndex; Timestamp? get updatedAt; String? get updatedBy;
/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyEntryCopyWith<DailyEntry> get copyWith => _$DailyEntryCopyWithImpl<DailyEntry>(this as DailyEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyEntry&&(identical(other.dateKey, _this.dateKey) || other.dateKey == _this.dateKey)&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId)&&(identical(other.hook, _this.hook) || other.hook == _this.hook)&&(identical(other.quizId, _this.quizId) || other.quizId == _this.quizId)&&(identical(other.questionIndex, _this.questionIndex) || other.questionIndex == _this.questionIndex)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy));
}


@override
int get hashCode {
  final _this = this as DailyEntry;
  return Object.hash(runtimeType,_this.dateKey,_this.articleId,_this.hook,_this.quizId,_this.questionIndex,_this.updatedAt,_this.updatedBy);
}

@override
String toString() {
  final _this = this as DailyEntry;
  return 'DailyEntry(dateKey: ${_this.dateKey}, articleId: ${_this.articleId}, hook: ${_this.hook}, quizId: ${_this.quizId}, questionIndex: ${_this.questionIndex}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy})';
}


}

/// @nodoc
abstract mixin class $DailyEntryCopyWith<$Res>  {
  factory $DailyEntryCopyWith(DailyEntry value, $Res Function(DailyEntry) _then) = _$DailyEntryCopyWithImpl;
@useResult
$Res call({
 String dateKey, String? articleId, LocalizedText hook, String? quizId, int? questionIndex, Timestamp? updatedAt, String? updatedBy
});


$LocalizedTextCopyWith<$Res> get hook;

}
/// @nodoc
class _$DailyEntryCopyWithImpl<$Res>
    implements $DailyEntryCopyWith<$Res> {
  _$DailyEntryCopyWithImpl(this._self, this._then);

  final DailyEntry _self;
  final $Res Function(DailyEntry) _then;

/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateKey = null,Object? articleId = freezed,Object? hook = null,Object? quizId = freezed,Object? questionIndex = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,}) {
  return _then(DailyEntry(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as LocalizedText,quizId: freezed == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String?,questionIndex: freezed == questionIndex ? _self.questionIndex : questionIndex // ignore: cast_nullable_to_non_nullable
as int?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get hook {
  
  return $LocalizedTextCopyWith<$Res>(_self.hook, (value) {
    return _then(_self.copyWith(hook: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyEntry].
extension DailyEntryPatterns on DailyEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyEntry value)  $default,){
final _that = this;
switch (_that) {
case _DailyEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DailyEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dateKey,  String? articleId,  LocalizedText hook,  String? quizId,  int? questionIndex,  Timestamp? updatedAt,  String? updatedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyEntry() when $default != null:
return $default(_that.dateKey,_that.articleId,_that.hook,_that.quizId,_that.questionIndex,_that.updatedAt,_that.updatedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dateKey,  String? articleId,  LocalizedText hook,  String? quizId,  int? questionIndex,  Timestamp? updatedAt,  String? updatedBy)  $default,) {final _that = this;
switch (_that) {
case _DailyEntry():
return $default(_that.dateKey,_that.articleId,_that.hook,_that.quizId,_that.questionIndex,_that.updatedAt,_that.updatedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dateKey,  String? articleId,  LocalizedText hook,  String? quizId,  int? questionIndex,  Timestamp? updatedAt,  String? updatedBy)?  $default,) {final _that = this;
switch (_that) {
case _DailyEntry() when $default != null:
return $default(_that.dateKey,_that.articleId,_that.hook,_that.quizId,_that.questionIndex,_that.updatedAt,_that.updatedBy);case _:
  return null;

}
}

}

/// @nodoc


class _DailyEntry implements DailyEntry {
  const _DailyEntry({required this.dateKey, this.articleId, this.hook = LocalizedText.empty, this.quizId, this.questionIndex, this.updatedAt, this.updatedBy});
  

@override final  String dateKey;
@override final  String? articleId;
/// A one-line teaser shown on the Curiosity card.
@override@JsonKey() final  LocalizedText hook;
@override final  String? quizId;
@override final  int? questionIndex;
@override final  Timestamp? updatedAt;
@override final  String? updatedBy;

/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyEntryCopyWith<_DailyEntry> get copyWith => __$DailyEntryCopyWithImpl<_DailyEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyEntry&&(identical(other.dateKey, dateKey) || other.dateKey == dateKey)&&(identical(other.articleId, articleId) || other.articleId == articleId)&&(identical(other.hook, hook) || other.hook == hook)&&(identical(other.quizId, quizId) || other.quizId == quizId)&&(identical(other.questionIndex, questionIndex) || other.questionIndex == questionIndex)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dateKey,articleId,hook,quizId,questionIndex,updatedAt,updatedBy);
}

@override
String toString() {
    return 'DailyEntry(dateKey: $dateKey, articleId: $articleId, hook: $hook, quizId: $quizId, questionIndex: $questionIndex, updatedAt: $updatedAt, updatedBy: $updatedBy)';
}


}

/// @nodoc
abstract mixin class _$DailyEntryCopyWith<$Res> implements $DailyEntryCopyWith<$Res> {
  factory _$DailyEntryCopyWith(_DailyEntry value, $Res Function(_DailyEntry) _then) = __$DailyEntryCopyWithImpl;
@override @useResult
$Res call({
 String dateKey, String? articleId, LocalizedText hook, String? quizId, int? questionIndex, Timestamp? updatedAt, String? updatedBy
});


@override $LocalizedTextCopyWith<$Res> get hook;

}
/// @nodoc
class __$DailyEntryCopyWithImpl<$Res>
    implements _$DailyEntryCopyWith<$Res> {
  __$DailyEntryCopyWithImpl(this._self, this._then);

  final _DailyEntry _self;
  final $Res Function(_DailyEntry) _then;

/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateKey = null,Object? articleId = freezed,Object? hook = null,Object? quizId = freezed,Object? questionIndex = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,}) {
  return _then(_DailyEntry(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as LocalizedText,quizId: freezed == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String?,questionIndex: freezed == questionIndex ? _self.questionIndex : questionIndex // ignore: cast_nullable_to_non_nullable
as int?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of DailyEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get hook {
  
  return $LocalizedTextCopyWith<$Res>(_self.hook, (value) {
    return _then(_self.copyWith(hook: value));
  });
}
}

// dart format on
