// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'file_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FilePickFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FilePickFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FilePickFailure()';
}


}

/// @nodoc
class $FilePickFailureCopyWith<$Res>  {
$FilePickFailureCopyWith(FilePickFailure _, $Res Function(FilePickFailure) __);
}


/// Adds pattern-matching-related methods to [FilePickFailure].
extension FilePickFailurePatterns on FilePickFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FileTooLarge value)?  tooLarge,TResult Function( FileUnavailable value)?  unavailable,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FileTooLarge() when tooLarge != null:
return tooLarge(_that);case FileUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FileTooLarge value)  tooLarge,required TResult Function( FileUnavailable value)  unavailable,}){
final _that = this;
switch (_that) {
case FileTooLarge():
return tooLarge(_that);case FileUnavailable():
return unavailable(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FileTooLarge value)?  tooLarge,TResult? Function( FileUnavailable value)?  unavailable,}){
final _that = this;
switch (_that) {
case FileTooLarge() when tooLarge != null:
return tooLarge(_that);case FileUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( FileSizeLimit limit)?  tooLarge,TResult Function()?  unavailable,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FileTooLarge() when tooLarge != null:
return tooLarge(_that.limit);case FileUnavailable() when unavailable != null:
return unavailable();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( FileSizeLimit limit)  tooLarge,required TResult Function()  unavailable,}) {final _that = this;
switch (_that) {
case FileTooLarge():
return tooLarge(_that.limit);case FileUnavailable():
return unavailable();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( FileSizeLimit limit)?  tooLarge,TResult? Function()?  unavailable,}) {final _that = this;
switch (_that) {
case FileTooLarge() when tooLarge != null:
return tooLarge(_that.limit);case FileUnavailable() when unavailable != null:
return unavailable();case _:
  return null;

}
}

}

/// @nodoc


class FileTooLarge implements FilePickFailure {
  const FileTooLarge(this.limit);
  

 final  FileSizeLimit limit;

/// Create a copy of FilePickFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileTooLargeCopyWith<FileTooLarge> get copyWith => _$FileTooLargeCopyWithImpl<FileTooLarge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FileTooLarge&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,limit);
}

@override
String toString() {
    return 'FilePickFailure.tooLarge(limit: $limit)';
}


}

/// @nodoc
abstract mixin class $FileTooLargeCopyWith<$Res> implements $FilePickFailureCopyWith<$Res> {
  factory $FileTooLargeCopyWith(FileTooLarge value, $Res Function(FileTooLarge) _then) = _$FileTooLargeCopyWithImpl;
@useResult
$Res call({
 FileSizeLimit limit
});




}
/// @nodoc
class _$FileTooLargeCopyWithImpl<$Res>
    implements $FileTooLargeCopyWith<$Res> {
  _$FileTooLargeCopyWithImpl(this._self, this._then);

  final FileTooLarge _self;
  final $Res Function(FileTooLarge) _then;

/// Create a copy of FilePickFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? limit = null,}) {
  return _then(FileTooLarge(
null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as FileSizeLimit,
  ));
}


}

/// @nodoc


class FileUnavailable implements FilePickFailure {
  const FileUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FileUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FilePickFailure.unavailable()';
}


}




// dart format on
