// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quiz_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuizModel {

 String get id; String get title; String get description; String? get categoryId; String get status; int get order; List<QuizQuestionModel> get questions;
/// Create a copy of QuizModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuizModelCopyWith<QuizModel> get copyWith => _$QuizModelCopyWithImpl<QuizModel>(this as QuizModel, _$identity);

  /// Serializes this QuizModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuizModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuizModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.questions, _this.questions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuizModel;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.categoryId,_this.status,_this.order,const DeepCollectionEquality().hash(_this.questions));
}

@override
String toString() {
  final _this = this as QuizModel;
  return 'QuizModel(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, categoryId: ${_this.categoryId}, status: ${_this.status}, order: ${_this.order}, questions: ${_this.questions})';
}


}

/// @nodoc
abstract mixin class $QuizModelCopyWith<$Res>  {
  factory $QuizModelCopyWith(QuizModel value, $Res Function(QuizModel) _then) = _$QuizModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, String? categoryId, String status, int order, List<QuizQuestionModel> questions
});




}
/// @nodoc
class _$QuizModelCopyWithImpl<$Res>
    implements $QuizModelCopyWith<$Res> {
  _$QuizModelCopyWithImpl(this._self, this._then);

  final QuizModel _self;
  final $Res Function(QuizModel) _then;

/// Create a copy of QuizModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? status = null,Object? order = null,Object? questions = null,}) {
  return _then(QuizModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuizQuestionModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [QuizModel].
extension QuizModelPatterns on QuizModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuizModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuizModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuizModel value)  $default,){
final _that = this;
switch (_that) {
case _QuizModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuizModel value)?  $default,){
final _that = this;
switch (_that) {
case _QuizModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String? categoryId,  String status,  int order,  List<QuizQuestionModel> questions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuizModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String? categoryId,  String status,  int order,  List<QuizQuestionModel> questions)  $default,) {final _that = this;
switch (_that) {
case _QuizModel():
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  String? categoryId,  String status,  int order,  List<QuizQuestionModel> questions)?  $default,) {final _that = this;
switch (_that) {
case _QuizModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.categoryId,_that.status,_that.order,_that.questions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuizModel extends QuizModel {
  const _QuizModel({required this.id, required this.title, this.description = '', this.categoryId, this.status = 'draft', this.order = 0,  List<QuizQuestionModel> questions = const []}): _questions = questions,super._();
  factory _QuizModel.fromJson(Map<String, dynamic> json) => _$QuizModelFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey() final  String description;
@override final  String? categoryId;
@override@JsonKey() final  String status;
@override@JsonKey() final  int order;
 final  List<QuizQuestionModel> _questions;
@override@JsonKey() List<QuizQuestionModel> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}


/// Create a copy of QuizModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuizModelCopyWith<_QuizModel> get copyWith => __$QuizModelCopyWithImpl<_QuizModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuizModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuizModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.status, status) || other.status == status)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.questions, _questions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,categoryId,status,order,const DeepCollectionEquality().hash(_questions));
}

@override
String toString() {
    return 'QuizModel(id: $id, title: $title, description: $description, categoryId: $categoryId, status: $status, order: $order, questions: $questions)';
}


}

/// @nodoc
abstract mixin class _$QuizModelCopyWith<$Res> implements $QuizModelCopyWith<$Res> {
  factory _$QuizModelCopyWith(_QuizModel value, $Res Function(_QuizModel) _then) = __$QuizModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, String? categoryId, String status, int order, List<QuizQuestionModel> questions
});




}
/// @nodoc
class __$QuizModelCopyWithImpl<$Res>
    implements _$QuizModelCopyWith<$Res> {
  __$QuizModelCopyWithImpl(this._self, this._then);

  final _QuizModel _self;
  final $Res Function(_QuizModel) _then;

/// Create a copy of QuizModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? categoryId = freezed,Object? status = null,Object? order = null,Object? questions = null,}) {
  return _then(_QuizModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuizQuestionModel>,
  ));
}


}


/// @nodoc
mixin _$QuizQuestionModel {

 String get prompt; List<String> get options; int get correctIndex; String get explanation; String? get articleId;
/// Create a copy of QuizQuestionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuizQuestionModelCopyWith<QuizQuestionModel> get copyWith => _$QuizQuestionModelCopyWithImpl<QuizQuestionModel>(this as QuizQuestionModel, _$identity);

  /// Serializes this QuizQuestionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuizQuestionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuizQuestionModel&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.correctIndex, _this.correctIndex) || other.correctIndex == _this.correctIndex)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuizQuestionModel;
  return Object.hash(runtimeType,_this.prompt,const DeepCollectionEquality().hash(_this.options),_this.correctIndex,_this.explanation,_this.articleId);
}

@override
String toString() {
  final _this = this as QuizQuestionModel;
  return 'QuizQuestionModel(prompt: ${_this.prompt}, options: ${_this.options}, correctIndex: ${_this.correctIndex}, explanation: ${_this.explanation}, articleId: ${_this.articleId})';
}


}

/// @nodoc
abstract mixin class $QuizQuestionModelCopyWith<$Res>  {
  factory $QuizQuestionModelCopyWith(QuizQuestionModel value, $Res Function(QuizQuestionModel) _then) = _$QuizQuestionModelCopyWithImpl;
@useResult
$Res call({
 String prompt, List<String> options, int correctIndex, String explanation, String? articleId
});




}
/// @nodoc
class _$QuizQuestionModelCopyWithImpl<$Res>
    implements $QuizQuestionModelCopyWith<$Res> {
  _$QuizQuestionModelCopyWithImpl(this._self, this._then);

  final QuizQuestionModel _self;
  final $Res Function(QuizQuestionModel) _then;

/// Create a copy of QuizQuestionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prompt = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? articleId = freezed,}) {
  return _then(QuizQuestionModel(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuizQuestionModel].
extension QuizQuestionModelPatterns on QuizQuestionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuizQuestionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuizQuestionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuizQuestionModel value)  $default,){
final _that = this;
switch (_that) {
case _QuizQuestionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuizQuestionModel value)?  $default,){
final _that = this;
switch (_that) {
case _QuizQuestionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String prompt,  List<String> options,  int correctIndex,  String explanation,  String? articleId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuizQuestionModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String prompt,  List<String> options,  int correctIndex,  String explanation,  String? articleId)  $default,) {final _that = this;
switch (_that) {
case _QuizQuestionModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String prompt,  List<String> options,  int correctIndex,  String explanation,  String? articleId)?  $default,) {final _that = this;
switch (_that) {
case _QuizQuestionModel() when $default != null:
return $default(_that.prompt,_that.options,_that.correctIndex,_that.explanation,_that.articleId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuizQuestionModel extends QuizQuestionModel {
  const _QuizQuestionModel({required this.prompt, required  List<String> options, required this.correctIndex, this.explanation = '', this.articleId}): _options = options,super._();
  factory _QuizQuestionModel.fromJson(Map<String, dynamic> json) => _$QuizQuestionModelFromJson(json);

@override final  String prompt;
 final  List<String> _options;
@override List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  int correctIndex;
@override@JsonKey() final  String explanation;
@override final  String? articleId;

/// Create a copy of QuizQuestionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuizQuestionModelCopyWith<_QuizQuestionModel> get copyWith => __$QuizQuestionModelCopyWithImpl<_QuizQuestionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuizQuestionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuizQuestionModel&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.correctIndex, correctIndex) || other.correctIndex == correctIndex)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.articleId, articleId) || other.articleId == articleId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_options),correctIndex,explanation,articleId);
}

@override
String toString() {
    return 'QuizQuestionModel(prompt: $prompt, options: $options, correctIndex: $correctIndex, explanation: $explanation, articleId: $articleId)';
}


}

/// @nodoc
abstract mixin class _$QuizQuestionModelCopyWith<$Res> implements $QuizQuestionModelCopyWith<$Res> {
  factory _$QuizQuestionModelCopyWith(_QuizQuestionModel value, $Res Function(_QuizQuestionModel) _then) = __$QuizQuestionModelCopyWithImpl;
@override @useResult
$Res call({
 String prompt, List<String> options, int correctIndex, String explanation, String? articleId
});




}
/// @nodoc
class __$QuizQuestionModelCopyWithImpl<$Res>
    implements _$QuizQuestionModelCopyWith<$Res> {
  __$QuizQuestionModelCopyWithImpl(this._self, this._then);

  final _QuizQuestionModel _self;
  final $Res Function(_QuizQuestionModel) _then;

/// Create a copy of QuizQuestionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? articleId = freezed,}) {
  return _then(_QuizQuestionModel(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,articleId: freezed == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
