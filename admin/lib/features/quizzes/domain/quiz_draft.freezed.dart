// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quiz_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuizDraft {

 String get id; LocalizedText get title; LocalizedText get description; String? get categoryId; ContentStatus get status; int get order; List<QuestionDraft> get questions; String? get packageId; Timestamp? get publishedAt; Timestamp? get updatedAt; String? get updatedBy; Map<String, dynamic> get otherI18n; Map<String, dynamic> get passthrough;
/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuizDraftCopyWith<QuizDraft> get copyWith => _$QuizDraftCopyWithImpl<QuizDraft>(this as QuizDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuizDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuizDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.questions, _this.questions)&&(identical(other.packageId, _this.packageId) || other.packageId == _this.packageId)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _this.otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _this.passthrough));
}


@override
int get hashCode {
  final _this = this as QuizDraft;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.categoryId,_this.status,_this.order,const DeepCollectionEquality().hash(_this.questions),_this.packageId,_this.publishedAt,_this.updatedAt,_this.updatedBy,const DeepCollectionEquality().hash(_this.otherI18n),const DeepCollectionEquality().hash(_this.passthrough));
}

@override
String toString() {
  final _this = this as QuizDraft;
  return 'QuizDraft(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, categoryId: ${_this.categoryId}, status: ${_this.status}, order: ${_this.order}, questions: ${_this.questions}, packageId: ${_this.packageId}, publishedAt: ${_this.publishedAt}, updatedAt: ${_this.updatedAt}, updatedBy: ${_this.updatedBy}, otherI18n: ${_this.otherI18n}, passthrough: ${_this.passthrough})';
}


}

/// @nodoc
abstract mixin class $QuizDraftCopyWith<$Res>  {
  factory $QuizDraftCopyWith(QuizDraft value, $Res Function(QuizDraft) _then) = _$QuizDraftCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedText title, LocalizedText description, String? categoryId, ContentStatus status, int order, List<QuestionDraft> questions, String? packageId, Timestamp? publishedAt, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


$LocalizedTextCopyWith<$Res> get title;$LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class _$QuizDraftCopyWithImpl<$Res>
    implements $QuizDraftCopyWith<$Res> {
  _$QuizDraftCopyWithImpl(this._self, this._then);

  final QuizDraft _self;
  final $Res Function(QuizDraft) _then;

/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? status = null,Object? order = null,Object? questions = null,Object? packageId = freezed,Object? publishedAt = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(QuizDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ContentStatus,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuestionDraft>,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self.otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self.passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuizDraft].
extension QuizDraftPatterns on QuizDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuizDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuizDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuizDraft value)  $default,){
final _that = this;
switch (_that) {
case _QuizDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuizDraft value)?  $default,){
final _that = this;
switch (_that) {
case _QuizDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedText title,  LocalizedText description,  String? categoryId,  ContentStatus status,  int order,  List<QuestionDraft> questions,  String? packageId,  Timestamp? publishedAt,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuizDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions,_that.packageId,_that.publishedAt,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedText title,  LocalizedText description,  String? categoryId,  ContentStatus status,  int order,  List<QuestionDraft> questions,  String? packageId,  Timestamp? publishedAt,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)  $default,) {final _that = this;
switch (_that) {
case _QuizDraft():
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions,_that.packageId,_that.publishedAt,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedText title,  LocalizedText description,  String? categoryId,  ContentStatus status,  int order,  List<QuestionDraft> questions,  String? packageId,  Timestamp? publishedAt,  Timestamp? updatedAt,  String? updatedBy,  Map<String, dynamic> otherI18n,  Map<String, dynamic> passthrough)?  $default,) {final _that = this;
switch (_that) {
case _QuizDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions,_that.packageId,_that.publishedAt,_that.updatedAt,_that.updatedBy,_that.otherI18n,_that.passthrough);case _:
  return null;

}
}

}

/// @nodoc


class _QuizDraft implements QuizDraft {
  const _QuizDraft({required this.id, this.title = LocalizedText.empty, this.description = LocalizedText.empty, this.categoryId, this.status = ContentStatus.draft, this.order = 0,  List<QuestionDraft> questions = const [], this.packageId, this.publishedAt, this.updatedAt, this.updatedBy,  Map<String, dynamic> otherI18n = const {},  Map<String, dynamic> passthrough = const {}}): _questions = questions,_otherI18n = otherI18n,_passthrough = passthrough;
  

@override final  String id;
@override@JsonKey() final  LocalizedText title;
@override@JsonKey() final  LocalizedText description;
@override final  String? categoryId;
@override@JsonKey() final  ContentStatus status;
@override@JsonKey() final  int order;
 final  List<QuestionDraft> _questions;
@override@JsonKey() List<QuestionDraft> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

@override final  String? packageId;
@override final  Timestamp? publishedAt;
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


/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuizDraftCopyWith<_QuizDraft> get copyWith => __$QuizDraftCopyWithImpl<_QuizDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuizDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.status, status) || other.status == status)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.questions, _questions)&&(identical(other.packageId, packageId) || other.packageId == packageId)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&const DeepCollectionEquality().equals(other.otherI18n, _otherI18n)&&const DeepCollectionEquality().equals(other.passthrough, _passthrough));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,categoryId,status,order,const DeepCollectionEquality().hash(_questions),packageId,publishedAt,updatedAt,updatedBy,const DeepCollectionEquality().hash(_otherI18n),const DeepCollectionEquality().hash(_passthrough));
}

@override
String toString() {
    return 'QuizDraft(id: $id, title: $title, description: $description, categoryId: $categoryId, status: $status, order: $order, questions: $questions, packageId: $packageId, publishedAt: $publishedAt, updatedAt: $updatedAt, updatedBy: $updatedBy, otherI18n: $otherI18n, passthrough: $passthrough)';
}


}

/// @nodoc
abstract mixin class _$QuizDraftCopyWith<$Res> implements $QuizDraftCopyWith<$Res> {
  factory _$QuizDraftCopyWith(_QuizDraft value, $Res Function(_QuizDraft) _then) = __$QuizDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedText title, LocalizedText description, String? categoryId, ContentStatus status, int order, List<QuestionDraft> questions, String? packageId, Timestamp? publishedAt, Timestamp? updatedAt, String? updatedBy, Map<String, dynamic> otherI18n, Map<String, dynamic> passthrough
});


@override $LocalizedTextCopyWith<$Res> get title;@override $LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class __$QuizDraftCopyWithImpl<$Res>
    implements _$QuizDraftCopyWith<$Res> {
  __$QuizDraftCopyWithImpl(this._self, this._then);

  final _QuizDraft _self;
  final $Res Function(_QuizDraft) _then;

/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? status = null,Object? order = null,Object? questions = null,Object? packageId = freezed,Object? publishedAt = freezed,Object? updatedAt = freezed,Object? updatedBy = freezed,Object? otherI18n = null,Object? passthrough = null,}) {
  return _then(_QuizDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ContentStatus,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuestionDraft>,packageId: freezed == packageId ? _self.packageId : packageId // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,otherI18n: null == otherI18n ? _self._otherI18n : otherI18n // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,passthrough: null == passthrough ? _self._passthrough : passthrough // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get title {
  
  return $LocalizedTextCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of QuizDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}

/// @nodoc
mixin _$QuestionDraft {

 LocalizedText get prompt; List<LocalizedText> get options; int get correctIndex; LocalizedText get explanation;/// The article that explains the answer ("Read more" after answering).
 String? get articleId;
/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestionDraftCopyWith<QuestionDraft> get copyWith => _$QuestionDraftCopyWithImpl<QuestionDraft>(this as QuestionDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuestionDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuestionDraft&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.correctIndex, _this.correctIndex) || other.correctIndex == _this.correctIndex)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId));
}


@override
int get hashCode {
  final _this = this as QuestionDraft;
  return Object.hash(runtimeType,_this.prompt,const DeepCollectionEquality().hash(_this.options),_this.correctIndex,_this.explanation,_this.articleId);
}

@override
String toString() {
  final _this = this as QuestionDraft;
  return 'QuestionDraft(prompt: ${_this.prompt}, options: ${_this.options}, correctIndex: ${_this.correctIndex}, explanation: ${_this.explanation}, articleId: ${_this.articleId})';
}


}

/// @nodoc
abstract mixin class $QuestionDraftCopyWith<$Res>  {
  factory $QuestionDraftCopyWith(QuestionDraft value, $Res Function(QuestionDraft) _then) = _$QuestionDraftCopyWithImpl;
@useResult
$Res call({
 LocalizedText prompt, List<LocalizedText> options, int correctIndex, LocalizedText explanation, String? articleId
});


$LocalizedTextCopyWith<$Res> get prompt;$LocalizedTextCopyWith<$Res> get explanation;

}
/// @nodoc
class _$QuestionDraftCopyWithImpl<$Res>
    implements $QuestionDraftCopyWith<$Res> {
  _$QuestionDraftCopyWithImpl(this._self, this._then);

  final QuestionDraft _self;
  final $Res Function(QuestionDraft) _then;

/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prompt = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? articleId = freezed,}) {
  return _then(QuestionDraft(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocalizedText,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<LocalizedText>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as LocalizedText,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get prompt {
  
  return $LocalizedTextCopyWith<$Res>(_self.prompt, (value) {
    return _then(_self.copyWith(prompt: value));
  });
}/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get explanation {
  
  return $LocalizedTextCopyWith<$Res>(_self.explanation, (value) {
    return _then(_self.copyWith(explanation: value));
  });
}
}


/// Adds pattern-matching-related methods to [QuestionDraft].
extension QuestionDraftPatterns on QuestionDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuestionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuestionDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuestionDraft value)  $default,){
final _that = this;
switch (_that) {
case _QuestionDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuestionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _QuestionDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LocalizedText prompt,  List<LocalizedText> options,  int correctIndex,  LocalizedText explanation,  String? articleId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuestionDraft() when $default != null:
return $default(_that.prompt,_that.options,_that.correctIndex,_that.explanation,_that.articleId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LocalizedText prompt,  List<LocalizedText> options,  int correctIndex,  LocalizedText explanation,  String? articleId)  $default,) {final _that = this;
switch (_that) {
case _QuestionDraft():
return $default(_that.prompt,_that.options,_that.correctIndex,_that.explanation,_that.articleId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LocalizedText prompt,  List<LocalizedText> options,  int correctIndex,  LocalizedText explanation,  String? articleId)?  $default,) {final _that = this;
switch (_that) {
case _QuestionDraft() when $default != null:
return $default(_that.prompt,_that.options,_that.correctIndex,_that.explanation,_that.articleId);case _:
  return null;

}
}

}

/// @nodoc


class _QuestionDraft extends QuestionDraft {
  const _QuestionDraft({this.prompt = LocalizedText.empty,  List<LocalizedText> options = const [LocalizedText.empty, LocalizedText.empty], this.correctIndex = 0, this.explanation = LocalizedText.empty, this.articleId}): _options = options,super._();
  

@override@JsonKey() final  LocalizedText prompt;
 final  List<LocalizedText> _options;
@override@JsonKey() List<LocalizedText> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override@JsonKey() final  int correctIndex;
@override@JsonKey() final  LocalizedText explanation;
/// The article that explains the answer ("Read more" after answering).
@override final  String? articleId;

/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestionDraftCopyWith<_QuestionDraft> get copyWith => __$QuestionDraftCopyWithImpl<_QuestionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuestionDraft&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.correctIndex, correctIndex) || other.correctIndex == correctIndex)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.articleId, articleId) || other.articleId == articleId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_options),correctIndex,explanation,articleId);
}

@override
String toString() {
    return 'QuestionDraft(prompt: $prompt, options: $options, correctIndex: $correctIndex, explanation: $explanation, articleId: $articleId)';
}


}

/// @nodoc
abstract mixin class _$QuestionDraftCopyWith<$Res> implements $QuestionDraftCopyWith<$Res> {
  factory _$QuestionDraftCopyWith(_QuestionDraft value, $Res Function(_QuestionDraft) _then) = __$QuestionDraftCopyWithImpl;
@override @useResult
$Res call({
 LocalizedText prompt, List<LocalizedText> options, int correctIndex, LocalizedText explanation, String? articleId
});


@override $LocalizedTextCopyWith<$Res> get prompt;@override $LocalizedTextCopyWith<$Res> get explanation;

}
/// @nodoc
class __$QuestionDraftCopyWithImpl<$Res>
    implements _$QuestionDraftCopyWith<$Res> {
  __$QuestionDraftCopyWithImpl(this._self, this._then);

  final _QuestionDraft _self;
  final $Res Function(_QuestionDraft) _then;

/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? articleId = freezed,}) {
  return _then(_QuestionDraft(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as LocalizedText,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<LocalizedText>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as LocalizedText,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get prompt {
  
  return $LocalizedTextCopyWith<$Res>(_self.prompt, (value) {
    return _then(_self.copyWith(prompt: value));
  });
}/// Create a copy of QuestionDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get explanation {
  
  return $LocalizedTextCopyWith<$Res>(_self.explanation, (value) {
    return _then(_self.copyWith(explanation: value));
  });
}
}

// dart format on
