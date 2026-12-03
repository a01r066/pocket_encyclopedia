// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quiz_session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuizSessionState {

 Quiz get quiz; int get index;/// Option chosen for the current question; null until answered.
 int? get selected;/// One chosen option index per answered question.
 List<int> get answers; bool get finished;
/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuizSessionStateCopyWith<QuizSessionState> get copyWith => _$QuizSessionStateCopyWithImpl<QuizSessionState>(this as QuizSessionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuizSessionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuizSessionState&&(identical(other.quiz, _this.quiz) || other.quiz == _this.quiz)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.selected, _this.selected) || other.selected == _this.selected)&&const DeepCollectionEquality().equals(other.answers, _this.answers)&&(identical(other.finished, _this.finished) || other.finished == _this.finished));
}


@override
int get hashCode {
  final _this = this as QuizSessionState;
  return Object.hash(runtimeType,_this.quiz,_this.index,_this.selected,const DeepCollectionEquality().hash(_this.answers),_this.finished);
}

@override
String toString() {
  final _this = this as QuizSessionState;
  return 'QuizSessionState(quiz: ${_this.quiz}, index: ${_this.index}, selected: ${_this.selected}, answers: ${_this.answers}, finished: ${_this.finished})';
}


}

/// @nodoc
abstract mixin class $QuizSessionStateCopyWith<$Res>  {
  factory $QuizSessionStateCopyWith(QuizSessionState value, $Res Function(QuizSessionState) _then) = _$QuizSessionStateCopyWithImpl;
@useResult
$Res call({
 Quiz quiz, int index, int? selected, List<int> answers, bool finished
});


$QuizCopyWith<$Res> get quiz;

}
/// @nodoc
class _$QuizSessionStateCopyWithImpl<$Res>
    implements $QuizSessionStateCopyWith<$Res> {
  _$QuizSessionStateCopyWithImpl(this._self, this._then);

  final QuizSessionState _self;
  final $Res Function(QuizSessionState) _then;

/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quiz = null,Object? index = null,Object? selected = freezed,Object? answers = null,Object? finished = null,}) {
  return _then(QuizSessionState(
quiz: null == quiz ? _self.quiz : quiz // ignore: cast_nullable_to_non_nullable
as Quiz,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as List<int>,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuizCopyWith<$Res> get quiz {
  
  return $QuizCopyWith<$Res>(_self.quiz, (value) {
    return _then(_self.copyWith(quiz: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuizSessionState].
extension QuizSessionStatePatterns on QuizSessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuizSessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuizSessionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuizSessionState value)  $default,){
final _that = this;
switch (_that) {
case _QuizSessionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuizSessionState value)?  $default,){
final _that = this;
switch (_that) {
case _QuizSessionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Quiz quiz,  int index,  int? selected,  List<int> answers,  bool finished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuizSessionState() when $default != null:
return $default(_that.quiz,_that.index,_that.selected,_that.answers,_that.finished);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Quiz quiz,  int index,  int? selected,  List<int> answers,  bool finished)  $default,) {final _that = this;
switch (_that) {
case _QuizSessionState():
return $default(_that.quiz,_that.index,_that.selected,_that.answers,_that.finished);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Quiz quiz,  int index,  int? selected,  List<int> answers,  bool finished)?  $default,) {final _that = this;
switch (_that) {
case _QuizSessionState() when $default != null:
return $default(_that.quiz,_that.index,_that.selected,_that.answers,_that.finished);case _:
  return null;

}
}

}

/// @nodoc


class _QuizSessionState extends QuizSessionState {
  const _QuizSessionState({required this.quiz, this.index = 0, this.selected,  List<int> answers = const [], this.finished = false}): _answers = answers,super._();
  

@override final  Quiz quiz;
@override@JsonKey() final  int index;
/// Option chosen for the current question; null until answered.
@override final  int? selected;
/// One chosen option index per answered question.
 final  List<int> _answers;
/// One chosen option index per answered question.
@override@JsonKey() List<int> get answers {
  if (_answers is EqualUnmodifiableListView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_answers);
}

@override@JsonKey() final  bool finished;

/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuizSessionStateCopyWith<_QuizSessionState> get copyWith => __$QuizSessionStateCopyWithImpl<_QuizSessionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuizSessionState&&(identical(other.quiz, quiz) || other.quiz == quiz)&&(identical(other.index, index) || other.index == index)&&(identical(other.selected, selected) || other.selected == selected)&&const DeepCollectionEquality().equals(other.answers, _answers)&&(identical(other.finished, finished) || other.finished == finished));
}


@override
int get hashCode {
    return Object.hash(runtimeType,quiz,index,selected,const DeepCollectionEquality().hash(_answers),finished);
}

@override
String toString() {
    return 'QuizSessionState(quiz: $quiz, index: $index, selected: $selected, answers: $answers, finished: $finished)';
}


}

/// @nodoc
abstract mixin class _$QuizSessionStateCopyWith<$Res> implements $QuizSessionStateCopyWith<$Res> {
  factory _$QuizSessionStateCopyWith(_QuizSessionState value, $Res Function(_QuizSessionState) _then) = __$QuizSessionStateCopyWithImpl;
@override @useResult
$Res call({
 Quiz quiz, int index, int? selected, List<int> answers, bool finished
});


@override $QuizCopyWith<$Res> get quiz;

}
/// @nodoc
class __$QuizSessionStateCopyWithImpl<$Res>
    implements _$QuizSessionStateCopyWith<$Res> {
  __$QuizSessionStateCopyWithImpl(this._self, this._then);

  final _QuizSessionState _self;
  final $Res Function(_QuizSessionState) _then;

/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quiz = null,Object? index = null,Object? selected = freezed,Object? answers = null,Object? finished = null,}) {
  return _then(_QuizSessionState(
quiz: null == quiz ? _self.quiz : quiz // ignore: cast_nullable_to_non_nullable
as Quiz,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,selected: freezed == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as int?,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as List<int>,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of QuizSessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuizCopyWith<$Res> get quiz {
  
  return $QuizCopyWith<$Res>(_self.quiz, (value) {
    return _then(_self.copyWith(quiz: value));
  });
}
}

// dart format on
