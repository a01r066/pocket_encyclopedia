// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_pick.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DailyPick {

/// "yyyy-MM-dd" in the reader's time zone.
 String get dateKey; Article get article;/// One-line "Did you know?" hook for the curiosity card.
 String get hook; DailyQuestion? get question;
/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyPickCopyWith<DailyPick> get copyWith => _$DailyPickCopyWithImpl<DailyPick>(this as DailyPick, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyPick;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyPick&&(identical(other.dateKey, _this.dateKey) || other.dateKey == _this.dateKey)&&(identical(other.article, _this.article) || other.article == _this.article)&&(identical(other.hook, _this.hook) || other.hook == _this.hook)&&(identical(other.question, _this.question) || other.question == _this.question));
}


@override
int get hashCode {
  final _this = this as DailyPick;
  return Object.hash(runtimeType,_this.dateKey,_this.article,_this.hook,_this.question);
}

@override
String toString() {
  final _this = this as DailyPick;
  return 'DailyPick(dateKey: ${_this.dateKey}, article: ${_this.article}, hook: ${_this.hook}, question: ${_this.question})';
}


}

/// @nodoc
abstract mixin class $DailyPickCopyWith<$Res>  {
  factory $DailyPickCopyWith(DailyPick value, $Res Function(DailyPick) _then) = _$DailyPickCopyWithImpl;
@useResult
$Res call({
 String dateKey, Article article, String hook, DailyQuestion? question
});


$ArticleCopyWith<$Res> get article;$DailyQuestionCopyWith<$Res>? get question;

}
/// @nodoc
class _$DailyPickCopyWithImpl<$Res>
    implements $DailyPickCopyWith<$Res> {
  _$DailyPickCopyWithImpl(this._self, this._then);

  final DailyPick _self;
  final $Res Function(DailyPick) _then;

/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateKey = null,Object? article = null,Object? hook = null,Object? question = freezed,}) {
  return _then(DailyPick(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,article: null == article ? _self.article : article // ignore: cast_nullable_to_non_nullable
as Article,hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as DailyQuestion?,
  ));
}
/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArticleCopyWith<$Res> get article {
  
  return $ArticleCopyWith<$Res>(_self.article, (value) {
    return _then(_self.copyWith(article: value));
  });
}/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyQuestionCopyWith<$Res>? get question {
    if (_self.question == null) {
    return null;
  }

  return $DailyQuestionCopyWith<$Res>(_self.question!, (value) {
    return _then(_self.copyWith(question: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyPick].
extension DailyPickPatterns on DailyPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyPick value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyPick() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyPick value)  $default,){
final _that = this;
switch (_that) {
case _DailyPick():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyPick value)?  $default,){
final _that = this;
switch (_that) {
case _DailyPick() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dateKey,  Article article,  String hook,  DailyQuestion? question)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyPick() when $default != null:
return $default(_that.dateKey,_that.article,_that.hook,_that.question);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dateKey,  Article article,  String hook,  DailyQuestion? question)  $default,) {final _that = this;
switch (_that) {
case _DailyPick():
return $default(_that.dateKey,_that.article,_that.hook,_that.question);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dateKey,  Article article,  String hook,  DailyQuestion? question)?  $default,) {final _that = this;
switch (_that) {
case _DailyPick() when $default != null:
return $default(_that.dateKey,_that.article,_that.hook,_that.question);case _:
  return null;

}
}

}

/// @nodoc


class _DailyPick implements DailyPick {
  const _DailyPick({required this.dateKey, required this.article, required this.hook, this.question});
  

/// "yyyy-MM-dd" in the reader's time zone.
@override final  String dateKey;
@override final  Article article;
/// One-line "Did you know?" hook for the curiosity card.
@override final  String hook;
@override final  DailyQuestion? question;

/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyPickCopyWith<_DailyPick> get copyWith => __$DailyPickCopyWithImpl<_DailyPick>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyPick&&(identical(other.dateKey, dateKey) || other.dateKey == dateKey)&&(identical(other.article, article) || other.article == article)&&(identical(other.hook, hook) || other.hook == hook)&&(identical(other.question, question) || other.question == question));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dateKey,article,hook,question);
}

@override
String toString() {
    return 'DailyPick(dateKey: $dateKey, article: $article, hook: $hook, question: $question)';
}


}

/// @nodoc
abstract mixin class _$DailyPickCopyWith<$Res> implements $DailyPickCopyWith<$Res> {
  factory _$DailyPickCopyWith(_DailyPick value, $Res Function(_DailyPick) _then) = __$DailyPickCopyWithImpl;
@override @useResult
$Res call({
 String dateKey, Article article, String hook, DailyQuestion? question
});


@override $ArticleCopyWith<$Res> get article;@override $DailyQuestionCopyWith<$Res>? get question;

}
/// @nodoc
class __$DailyPickCopyWithImpl<$Res>
    implements _$DailyPickCopyWith<$Res> {
  __$DailyPickCopyWithImpl(this._self, this._then);

  final _DailyPick _self;
  final $Res Function(_DailyPick) _then;

/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateKey = null,Object? article = null,Object? hook = null,Object? question = freezed,}) {
  return _then(_DailyPick(
dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,article: null == article ? _self.article : article // ignore: cast_nullable_to_non_nullable
as Article,hook: null == hook ? _self.hook : hook // ignore: cast_nullable_to_non_nullable
as String,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as DailyQuestion?,
  ));
}

/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArticleCopyWith<$Res> get article {
  
  return $ArticleCopyWith<$Res>(_self.article, (value) {
    return _then(_self.copyWith(article: value));
  });
}/// Create a copy of DailyPick
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DailyQuestionCopyWith<$Res>? get question {
    if (_self.question == null) {
    return null;
  }

  return $DailyQuestionCopyWith<$Res>(_self.question!, (value) {
    return _then(_self.copyWith(question: value));
  });
}
}

/// @nodoc
mixin _$DailyQuestion {

 String get quizId; String get quizTitle; QuizQuestion get question;
/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyQuestionCopyWith<DailyQuestion> get copyWith => _$DailyQuestionCopyWithImpl<DailyQuestion>(this as DailyQuestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DailyQuestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyQuestion&&(identical(other.quizId, _this.quizId) || other.quizId == _this.quizId)&&(identical(other.quizTitle, _this.quizTitle) || other.quizTitle == _this.quizTitle)&&(identical(other.question, _this.question) || other.question == _this.question));
}


@override
int get hashCode {
  final _this = this as DailyQuestion;
  return Object.hash(runtimeType,_this.quizId,_this.quizTitle,_this.question);
}

@override
String toString() {
  final _this = this as DailyQuestion;
  return 'DailyQuestion(quizId: ${_this.quizId}, quizTitle: ${_this.quizTitle}, question: ${_this.question})';
}


}

/// @nodoc
abstract mixin class $DailyQuestionCopyWith<$Res>  {
  factory $DailyQuestionCopyWith(DailyQuestion value, $Res Function(DailyQuestion) _then) = _$DailyQuestionCopyWithImpl;
@useResult
$Res call({
 String quizId, String quizTitle, QuizQuestion question
});


$QuizQuestionCopyWith<$Res> get question;

}
/// @nodoc
class _$DailyQuestionCopyWithImpl<$Res>
    implements $DailyQuestionCopyWith<$Res> {
  _$DailyQuestionCopyWithImpl(this._self, this._then);

  final DailyQuestion _self;
  final $Res Function(DailyQuestion) _then;

/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quizId = null,Object? quizTitle = null,Object? question = null,}) {
  return _then(DailyQuestion(
quizId: null == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String,quizTitle: null == quizTitle ? _self.quizTitle : quizTitle // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as QuizQuestion,
  ));
}
/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuizQuestionCopyWith<$Res> get question {
  
  return $QuizQuestionCopyWith<$Res>(_self.question, (value) {
    return _then(_self.copyWith(question: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyQuestion].
extension DailyQuestionPatterns on DailyQuestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyQuestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyQuestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyQuestion value)  $default,){
final _that = this;
switch (_that) {
case _DailyQuestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyQuestion value)?  $default,){
final _that = this;
switch (_that) {
case _DailyQuestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String quizId,  String quizTitle,  QuizQuestion question)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyQuestion() when $default != null:
return $default(_that.quizId,_that.quizTitle,_that.question);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String quizId,  String quizTitle,  QuizQuestion question)  $default,) {final _that = this;
switch (_that) {
case _DailyQuestion():
return $default(_that.quizId,_that.quizTitle,_that.question);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String quizId,  String quizTitle,  QuizQuestion question)?  $default,) {final _that = this;
switch (_that) {
case _DailyQuestion() when $default != null:
return $default(_that.quizId,_that.quizTitle,_that.question);case _:
  return null;

}
}

}

/// @nodoc


class _DailyQuestion implements DailyQuestion {
  const _DailyQuestion({required this.quizId, required this.quizTitle, required this.question});
  

@override final  String quizId;
@override final  String quizTitle;
@override final  QuizQuestion question;

/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyQuestionCopyWith<_DailyQuestion> get copyWith => __$DailyQuestionCopyWithImpl<_DailyQuestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyQuestion&&(identical(other.quizId, quizId) || other.quizId == quizId)&&(identical(other.quizTitle, quizTitle) || other.quizTitle == quizTitle)&&(identical(other.question, question) || other.question == question));
}


@override
int get hashCode {
    return Object.hash(runtimeType,quizId,quizTitle,question);
}

@override
String toString() {
    return 'DailyQuestion(quizId: $quizId, quizTitle: $quizTitle, question: $question)';
}


}

/// @nodoc
abstract mixin class _$DailyQuestionCopyWith<$Res> implements $DailyQuestionCopyWith<$Res> {
  factory _$DailyQuestionCopyWith(_DailyQuestion value, $Res Function(_DailyQuestion) _then) = __$DailyQuestionCopyWithImpl;
@override @useResult
$Res call({
 String quizId, String quizTitle, QuizQuestion question
});


@override $QuizQuestionCopyWith<$Res> get question;

}
/// @nodoc
class __$DailyQuestionCopyWithImpl<$Res>
    implements _$DailyQuestionCopyWith<$Res> {
  __$DailyQuestionCopyWithImpl(this._self, this._then);

  final _DailyQuestion _self;
  final $Res Function(_DailyQuestion) _then;

/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quizId = null,Object? quizTitle = null,Object? question = null,}) {
  return _then(_DailyQuestion(
quizId: null == quizId ? _self.quizId : quizId // ignore: cast_nullable_to_non_nullable
as String,quizTitle: null == quizTitle ? _self.quizTitle : quizTitle // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as QuizQuestion,
  ));
}

/// Create a copy of DailyQuestion
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuizQuestionCopyWith<$Res> get question {
  
  return $QuizQuestionCopyWith<$Res>(_self.question, (value) {
    return _then(_self.copyWith(question: value));
  });
}
}

// dart format on
