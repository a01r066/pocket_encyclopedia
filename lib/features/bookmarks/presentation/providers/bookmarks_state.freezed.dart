// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bookmarks_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookmarkToggleState {

/// Optimistic values (articleId → saved?) for writes still in flight.
 Map<String, bool> get pending;/// Last failed toggle, for a one-shot snackbar.
 Failure? get lastFailure;
/// Create a copy of BookmarkToggleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookmarkToggleStateCopyWith<BookmarkToggleState> get copyWith => _$BookmarkToggleStateCopyWithImpl<BookmarkToggleState>(this as BookmarkToggleState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookmarkToggleState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookmarkToggleState&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.lastFailure, _this.lastFailure) || other.lastFailure == _this.lastFailure));
}


@override
int get hashCode {
  final _this = this as BookmarkToggleState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pending),_this.lastFailure);
}

@override
String toString() {
  final _this = this as BookmarkToggleState;
  return 'BookmarkToggleState(pending: ${_this.pending}, lastFailure: ${_this.lastFailure})';
}


}

/// @nodoc
abstract mixin class $BookmarkToggleStateCopyWith<$Res>  {
  factory $BookmarkToggleStateCopyWith(BookmarkToggleState value, $Res Function(BookmarkToggleState) _then) = _$BookmarkToggleStateCopyWithImpl;
@useResult
$Res call({
 Map<String, bool> pending, Failure? lastFailure
});




}
/// @nodoc
class _$BookmarkToggleStateCopyWithImpl<$Res>
    implements $BookmarkToggleStateCopyWith<$Res> {
  _$BookmarkToggleStateCopyWithImpl(this._self, this._then);

  final BookmarkToggleState _self;
  final $Res Function(BookmarkToggleState) _then;

/// Create a copy of BookmarkToggleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pending = null,Object? lastFailure = freezed,}) {
  return _then(BookmarkToggleState(
pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,lastFailure: freezed == lastFailure ? _self.lastFailure : lastFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookmarkToggleState].
extension BookmarkToggleStatePatterns on BookmarkToggleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookmarkToggleState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookmarkToggleState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookmarkToggleState value)  $default,){
final _that = this;
switch (_that) {
case _BookmarkToggleState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookmarkToggleState value)?  $default,){
final _that = this;
switch (_that) {
case _BookmarkToggleState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, bool> pending,  Failure? lastFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookmarkToggleState() when $default != null:
return $default(_that.pending,_that.lastFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, bool> pending,  Failure? lastFailure)  $default,) {final _that = this;
switch (_that) {
case _BookmarkToggleState():
return $default(_that.pending,_that.lastFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, bool> pending,  Failure? lastFailure)?  $default,) {final _that = this;
switch (_that) {
case _BookmarkToggleState() when $default != null:
return $default(_that.pending,_that.lastFailure);case _:
  return null;

}
}

}

/// @nodoc


class _BookmarkToggleState implements BookmarkToggleState {
  const _BookmarkToggleState({ Map<String, bool> pending = const {}, this.lastFailure}): _pending = pending;
  

/// Optimistic values (articleId → saved?) for writes still in flight.
 final  Map<String, bool> _pending;
/// Optimistic values (articleId → saved?) for writes still in flight.
@override@JsonKey() Map<String, bool> get pending {
  if (_pending is EqualUnmodifiableMapView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pending);
}

/// Last failed toggle, for a one-shot snackbar.
@override final  Failure? lastFailure;

/// Create a copy of BookmarkToggleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookmarkToggleStateCopyWith<_BookmarkToggleState> get copyWith => __$BookmarkToggleStateCopyWithImpl<_BookmarkToggleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookmarkToggleState&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.lastFailure, lastFailure) || other.lastFailure == lastFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pending),lastFailure);
}

@override
String toString() {
    return 'BookmarkToggleState(pending: $pending, lastFailure: $lastFailure)';
}


}

/// @nodoc
abstract mixin class _$BookmarkToggleStateCopyWith<$Res> implements $BookmarkToggleStateCopyWith<$Res> {
  factory _$BookmarkToggleStateCopyWith(_BookmarkToggleState value, $Res Function(_BookmarkToggleState) _then) = __$BookmarkToggleStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, bool> pending, Failure? lastFailure
});




}
/// @nodoc
class __$BookmarkToggleStateCopyWithImpl<$Res>
    implements _$BookmarkToggleStateCopyWith<$Res> {
  __$BookmarkToggleStateCopyWithImpl(this._self, this._then);

  final _BookmarkToggleState _self;
  final $Res Function(_BookmarkToggleState) _then;

/// Create a copy of BookmarkToggleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pending = null,Object? lastFailure = freezed,}) {
  return _then(_BookmarkToggleState(
pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,lastFailure: freezed == lastFailure ? _self.lastFailure : lastFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
