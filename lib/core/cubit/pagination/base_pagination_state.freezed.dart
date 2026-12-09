// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'base_pagination_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BasePaginationState<T,P> {

 P get params; List<T> get items; int get page; int get perPage; bool get hasMore; bool get isLoadingMore; BaseStatus get status;
/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BasePaginationStateCopyWith<T, P, BasePaginationState<T, P>> get copyWith => _$BasePaginationStateCopyWithImpl<T, P, BasePaginationState<T, P>>(this as BasePaginationState<T, P>, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BasePaginationState<T, P>&&const DeepCollectionEquality().equals(other.params, params)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(params),const DeepCollectionEquality().hash(items),page,perPage,hasMore,isLoadingMore,status);

@override
String toString() {
  return 'BasePaginationState<$T, $P>(params: $params, items: $items, page: $page, perPage: $perPage, hasMore: $hasMore, isLoadingMore: $isLoadingMore, status: $status)';
}


}

/// @nodoc
abstract mixin class $BasePaginationStateCopyWith<T,P,$Res>  {
  factory $BasePaginationStateCopyWith(BasePaginationState<T, P> value, $Res Function(BasePaginationState<T, P>) _then) = _$BasePaginationStateCopyWithImpl;
@useResult
$Res call({
 P params, List<T> items, int page, int perPage, bool hasMore, bool isLoadingMore, BaseStatus status
});


$BaseStatusCopyWith<dynamic, $Res> get status;

}
/// @nodoc
class _$BasePaginationStateCopyWithImpl<T,P,$Res>
    implements $BasePaginationStateCopyWith<T, P, $Res> {
  _$BasePaginationStateCopyWithImpl(this._self, this._then);

  final BasePaginationState<T, P> _self;
  final $Res Function(BasePaginationState<T, P>) _then;

/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? params = freezed,Object? items = null,Object? page = null,Object? perPage = null,Object? hasMore = null,Object? isLoadingMore = null,Object? status = null,}) {
  return _then(_self.copyWith(
params: freezed == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as P,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BaseStatus,
  ));
}
/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BaseStatusCopyWith<dynamic, $Res> get status {
  
  return $BaseStatusCopyWith<dynamic, $Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [BasePaginationState].
extension BasePaginationStatePatterns<T,P> on BasePaginationState<T, P> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BasePaginationState<T, P> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BasePaginationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BasePaginationState<T, P> value)  $default,){
final _that = this;
switch (_that) {
case _BasePaginationState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BasePaginationState<T, P> value)?  $default,){
final _that = this;
switch (_that) {
case _BasePaginationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( P params,  List<T> items,  int page,  int perPage,  bool hasMore,  bool isLoadingMore,  BaseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BasePaginationState() when $default != null:
return $default(_that.params,_that.items,_that.page,_that.perPage,_that.hasMore,_that.isLoadingMore,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( P params,  List<T> items,  int page,  int perPage,  bool hasMore,  bool isLoadingMore,  BaseStatus status)  $default,) {final _that = this;
switch (_that) {
case _BasePaginationState():
return $default(_that.params,_that.items,_that.page,_that.perPage,_that.hasMore,_that.isLoadingMore,_that.status);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( P params,  List<T> items,  int page,  int perPage,  bool hasMore,  bool isLoadingMore,  BaseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _BasePaginationState() when $default != null:
return $default(_that.params,_that.items,_that.page,_that.perPage,_that.hasMore,_that.isLoadingMore,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _BasePaginationState<T,P> extends BasePaginationState<T, P> {
  const _BasePaginationState({required this.params, final  List<T> items = const [], this.page = 1, this.perPage = 10, this.hasMore = true, this.isLoadingMore = false, this.status = const BaseStatus.initial()}): _items = items,super._();
  

@override final  P params;
 final  List<T> _items;
@override@JsonKey() List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  int perPage;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool isLoadingMore;
@override@JsonKey() final  BaseStatus status;

/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BasePaginationStateCopyWith<T, P, _BasePaginationState<T, P>> get copyWith => __$BasePaginationStateCopyWithImpl<T, P, _BasePaginationState<T, P>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BasePaginationState<T, P>&&const DeepCollectionEquality().equals(other.params, params)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(params),const DeepCollectionEquality().hash(_items),page,perPage,hasMore,isLoadingMore,status);

@override
String toString() {
  return 'BasePaginationState<$T, $P>(params: $params, items: $items, page: $page, perPage: $perPage, hasMore: $hasMore, isLoadingMore: $isLoadingMore, status: $status)';
}


}

/// @nodoc
abstract mixin class _$BasePaginationStateCopyWith<T,P,$Res> implements $BasePaginationStateCopyWith<T, P, $Res> {
  factory _$BasePaginationStateCopyWith(_BasePaginationState<T, P> value, $Res Function(_BasePaginationState<T, P>) _then) = __$BasePaginationStateCopyWithImpl;
@override @useResult
$Res call({
 P params, List<T> items, int page, int perPage, bool hasMore, bool isLoadingMore, BaseStatus status
});


@override $BaseStatusCopyWith<dynamic, $Res> get status;

}
/// @nodoc
class __$BasePaginationStateCopyWithImpl<T,P,$Res>
    implements _$BasePaginationStateCopyWith<T, P, $Res> {
  __$BasePaginationStateCopyWithImpl(this._self, this._then);

  final _BasePaginationState<T, P> _self;
  final $Res Function(_BasePaginationState<T, P>) _then;

/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? params = freezed,Object? items = null,Object? page = null,Object? perPage = null,Object? hasMore = null,Object? isLoadingMore = null,Object? status = null,}) {
  return _then(_BasePaginationState<T, P>(
params: freezed == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as P,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BaseStatus,
  ));
}

/// Create a copy of BasePaginationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BaseStatusCopyWith<dynamic, $Res> get status {
  
  return $BaseStatusCopyWith<dynamic, $Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
