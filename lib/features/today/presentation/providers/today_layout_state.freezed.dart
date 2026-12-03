// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_layout_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodayLayoutState {

/// Hidden until the date changes.
 Set<TodayCard> get hiddenToday;/// Turned off until switched back on in Customise.
 Set<TodayCard> get disabled;
/// Create a copy of TodayLayoutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayLayoutStateCopyWith<TodayLayoutState> get copyWith => _$TodayLayoutStateCopyWithImpl<TodayLayoutState>(this as TodayLayoutState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TodayLayoutState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayLayoutState&&const DeepCollectionEquality().equals(other.hiddenToday, _this.hiddenToday)&&const DeepCollectionEquality().equals(other.disabled, _this.disabled));
}


@override
int get hashCode {
  final _this = this as TodayLayoutState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.hiddenToday),const DeepCollectionEquality().hash(_this.disabled));
}

@override
String toString() {
  final _this = this as TodayLayoutState;
  return 'TodayLayoutState(hiddenToday: ${_this.hiddenToday}, disabled: ${_this.disabled})';
}


}

/// @nodoc
abstract mixin class $TodayLayoutStateCopyWith<$Res>  {
  factory $TodayLayoutStateCopyWith(TodayLayoutState value, $Res Function(TodayLayoutState) _then) = _$TodayLayoutStateCopyWithImpl;
@useResult
$Res call({
 Set<TodayCard> hiddenToday, Set<TodayCard> disabled
});




}
/// @nodoc
class _$TodayLayoutStateCopyWithImpl<$Res>
    implements $TodayLayoutStateCopyWith<$Res> {
  _$TodayLayoutStateCopyWithImpl(this._self, this._then);

  final TodayLayoutState _self;
  final $Res Function(TodayLayoutState) _then;

/// Create a copy of TodayLayoutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hiddenToday = null,Object? disabled = null,}) {
  return _then(TodayLayoutState(
hiddenToday: null == hiddenToday ? _self.hiddenToday : hiddenToday // ignore: cast_nullable_to_non_nullable
as Set<TodayCard>,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as Set<TodayCard>,
  ));
}

}


/// Adds pattern-matching-related methods to [TodayLayoutState].
extension TodayLayoutStatePatterns on TodayLayoutState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayLayoutState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayLayoutState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayLayoutState value)  $default,){
final _that = this;
switch (_that) {
case _TodayLayoutState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayLayoutState value)?  $default,){
final _that = this;
switch (_that) {
case _TodayLayoutState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<TodayCard> hiddenToday,  Set<TodayCard> disabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayLayoutState() when $default != null:
return $default(_that.hiddenToday,_that.disabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<TodayCard> hiddenToday,  Set<TodayCard> disabled)  $default,) {final _that = this;
switch (_that) {
case _TodayLayoutState():
return $default(_that.hiddenToday,_that.disabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<TodayCard> hiddenToday,  Set<TodayCard> disabled)?  $default,) {final _that = this;
switch (_that) {
case _TodayLayoutState() when $default != null:
return $default(_that.hiddenToday,_that.disabled);case _:
  return null;

}
}

}

/// @nodoc


class _TodayLayoutState extends TodayLayoutState {
  const _TodayLayoutState({ Set<TodayCard> hiddenToday = const {},  Set<TodayCard> disabled = const {}}): _hiddenToday = hiddenToday,_disabled = disabled,super._();
  

/// Hidden until the date changes.
 final  Set<TodayCard> _hiddenToday;
/// Hidden until the date changes.
@override@JsonKey() Set<TodayCard> get hiddenToday {
  if (_hiddenToday is EqualUnmodifiableSetView) return _hiddenToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_hiddenToday);
}

/// Turned off until switched back on in Customise.
 final  Set<TodayCard> _disabled;
/// Turned off until switched back on in Customise.
@override@JsonKey() Set<TodayCard> get disabled {
  if (_disabled is EqualUnmodifiableSetView) return _disabled;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_disabled);
}


/// Create a copy of TodayLayoutState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayLayoutStateCopyWith<_TodayLayoutState> get copyWith => __$TodayLayoutStateCopyWithImpl<_TodayLayoutState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayLayoutState&&const DeepCollectionEquality().equals(other.hiddenToday, _hiddenToday)&&const DeepCollectionEquality().equals(other.disabled, _disabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_hiddenToday),const DeepCollectionEquality().hash(_disabled));
}

@override
String toString() {
    return 'TodayLayoutState(hiddenToday: $hiddenToday, disabled: $disabled)';
}


}

/// @nodoc
abstract mixin class _$TodayLayoutStateCopyWith<$Res> implements $TodayLayoutStateCopyWith<$Res> {
  factory _$TodayLayoutStateCopyWith(_TodayLayoutState value, $Res Function(_TodayLayoutState) _then) = __$TodayLayoutStateCopyWithImpl;
@override @useResult
$Res call({
 Set<TodayCard> hiddenToday, Set<TodayCard> disabled
});




}
/// @nodoc
class __$TodayLayoutStateCopyWithImpl<$Res>
    implements _$TodayLayoutStateCopyWith<$Res> {
  __$TodayLayoutStateCopyWithImpl(this._self, this._then);

  final _TodayLayoutState _self;
  final $Res Function(_TodayLayoutState) _then;

/// Create a copy of TodayLayoutState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hiddenToday = null,Object? disabled = null,}) {
  return _then(_TodayLayoutState(
hiddenToday: null == hiddenToday ? _self._hiddenToday : hiddenToday // ignore: cast_nullable_to_non_nullable
as Set<TodayCard>,disabled: null == disabled ? _self._disabled : disabled // ignore: cast_nullable_to_non_nullable
as Set<TodayCard>,
  ));
}


}

// dart format on
