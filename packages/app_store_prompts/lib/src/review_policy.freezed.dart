// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_policy.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPolicy {

 int get minLaunches; int get minDaysSinceFirstLaunch; int get cooldownDays;



@override
bool operator ==(Object other) {
  final _this = this as ReviewPolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPolicy&&(identical(other.minLaunches, _this.minLaunches) || other.minLaunches == _this.minLaunches)&&(identical(other.minDaysSinceFirstLaunch, _this.minDaysSinceFirstLaunch) || other.minDaysSinceFirstLaunch == _this.minDaysSinceFirstLaunch)&&(identical(other.cooldownDays, _this.cooldownDays) || other.cooldownDays == _this.cooldownDays));
}


@override
int get hashCode {
  final _this = this as ReviewPolicy;
  return Object.hash(runtimeType,_this.minLaunches,_this.minDaysSinceFirstLaunch,_this.cooldownDays);
}

@override
String toString() {
  final _this = this as ReviewPolicy;
  return 'ReviewPolicy(minLaunches: ${_this.minLaunches}, minDaysSinceFirstLaunch: ${_this.minDaysSinceFirstLaunch}, cooldownDays: ${_this.cooldownDays})';
}


}





/// @nodoc


class _ReviewPolicy extends ReviewPolicy {
  const _ReviewPolicy(this.minLaunches, this.minDaysSinceFirstLaunch, this.cooldownDays): super._();
  

@override final  int minLaunches;
@override final  int minDaysSinceFirstLaunch;
@override final  int cooldownDays;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPolicy&&(identical(other.minLaunches, minLaunches) || other.minLaunches == minLaunches)&&(identical(other.minDaysSinceFirstLaunch, minDaysSinceFirstLaunch) || other.minDaysSinceFirstLaunch == minDaysSinceFirstLaunch)&&(identical(other.cooldownDays, cooldownDays) || other.cooldownDays == cooldownDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minLaunches,minDaysSinceFirstLaunch,cooldownDays);
}

@override
String toString() {
    return 'ReviewPolicy._internal(minLaunches: $minLaunches, minDaysSinceFirstLaunch: $minDaysSinceFirstLaunch, cooldownDays: $cooldownDays)';
}


}




/// @nodoc
mixin _$ReviewHistory {

 int get launches; Option<DateTime> get firstLaunch; Option<DateTime> get lastRequest;
/// Create a copy of ReviewHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewHistoryCopyWith<ReviewHistory> get copyWith => _$ReviewHistoryCopyWithImpl<ReviewHistory>(this as ReviewHistory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewHistory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewHistory&&(identical(other.launches, _this.launches) || other.launches == _this.launches)&&(identical(other.firstLaunch, _this.firstLaunch) || other.firstLaunch == _this.firstLaunch)&&(identical(other.lastRequest, _this.lastRequest) || other.lastRequest == _this.lastRequest));
}


@override
int get hashCode {
  final _this = this as ReviewHistory;
  return Object.hash(runtimeType,_this.launches,_this.firstLaunch,_this.lastRequest);
}

@override
String toString() {
  final _this = this as ReviewHistory;
  return 'ReviewHistory(launches: ${_this.launches}, firstLaunch: ${_this.firstLaunch}, lastRequest: ${_this.lastRequest})';
}


}

/// @nodoc
abstract mixin class $ReviewHistoryCopyWith<$Res>  {
  factory $ReviewHistoryCopyWith(ReviewHistory value, $Res Function(ReviewHistory) _then) = _$ReviewHistoryCopyWithImpl;
@useResult
$Res call({
 int launches, Option<DateTime> firstLaunch, Option<DateTime> lastRequest
});




}
/// @nodoc
class _$ReviewHistoryCopyWithImpl<$Res>
    implements $ReviewHistoryCopyWith<$Res> {
  _$ReviewHistoryCopyWithImpl(this._self, this._then);

  final ReviewHistory _self;
  final $Res Function(ReviewHistory) _then;

/// Create a copy of ReviewHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? launches = null,Object? firstLaunch = null,Object? lastRequest = null,}) {
  return _then(ReviewHistory(
launches: null == launches ? _self.launches : launches // ignore: cast_nullable_to_non_nullable
as int,firstLaunch: null == firstLaunch ? _self.firstLaunch : firstLaunch // ignore: cast_nullable_to_non_nullable
as Option<DateTime>,lastRequest: null == lastRequest ? _self.lastRequest : lastRequest // ignore: cast_nullable_to_non_nullable
as Option<DateTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewHistory].
extension ReviewHistoryPatterns on ReviewHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewHistory value)  $default,){
final _that = this;
switch (_that) {
case _ReviewHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewHistory value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int launches,  Option<DateTime> firstLaunch,  Option<DateTime> lastRequest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewHistory() when $default != null:
return $default(_that.launches,_that.firstLaunch,_that.lastRequest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int launches,  Option<DateTime> firstLaunch,  Option<DateTime> lastRequest)  $default,) {final _that = this;
switch (_that) {
case _ReviewHistory():
return $default(_that.launches,_that.firstLaunch,_that.lastRequest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int launches,  Option<DateTime> firstLaunch,  Option<DateTime> lastRequest)?  $default,) {final _that = this;
switch (_that) {
case _ReviewHistory() when $default != null:
return $default(_that.launches,_that.firstLaunch,_that.lastRequest);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewHistory extends ReviewHistory {
  const _ReviewHistory({required this.launches, required this.firstLaunch, required this.lastRequest}): super._();
  

@override final  int launches;
@override final  Option<DateTime> firstLaunch;
@override final  Option<DateTime> lastRequest;

/// Create a copy of ReviewHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewHistoryCopyWith<_ReviewHistory> get copyWith => __$ReviewHistoryCopyWithImpl<_ReviewHistory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewHistory&&(identical(other.launches, launches) || other.launches == launches)&&(identical(other.firstLaunch, firstLaunch) || other.firstLaunch == firstLaunch)&&(identical(other.lastRequest, lastRequest) || other.lastRequest == lastRequest));
}


@override
int get hashCode {
    return Object.hash(runtimeType,launches,firstLaunch,lastRequest);
}

@override
String toString() {
    return 'ReviewHistory(launches: $launches, firstLaunch: $firstLaunch, lastRequest: $lastRequest)';
}


}

/// @nodoc
abstract mixin class _$ReviewHistoryCopyWith<$Res> implements $ReviewHistoryCopyWith<$Res> {
  factory _$ReviewHistoryCopyWith(_ReviewHistory value, $Res Function(_ReviewHistory) _then) = __$ReviewHistoryCopyWithImpl;
@override @useResult
$Res call({
 int launches, Option<DateTime> firstLaunch, Option<DateTime> lastRequest
});




}
/// @nodoc
class __$ReviewHistoryCopyWithImpl<$Res>
    implements _$ReviewHistoryCopyWith<$Res> {
  __$ReviewHistoryCopyWithImpl(this._self, this._then);

  final _ReviewHistory _self;
  final $Res Function(_ReviewHistory) _then;

/// Create a copy of ReviewHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? launches = null,Object? firstLaunch = null,Object? lastRequest = null,}) {
  return _then(_ReviewHistory(
launches: null == launches ? _self.launches : launches // ignore: cast_nullable_to_non_nullable
as int,firstLaunch: null == firstLaunch ? _self.firstLaunch : firstLaunch // ignore: cast_nullable_to_non_nullable
as Option<DateTime>,lastRequest: null == lastRequest ? _self.lastRequest : lastRequest // ignore: cast_nullable_to_non_nullable
as Option<DateTime>,
  ));
}


}

// dart format on
