// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopState implements DiagnosticableTreeMixin {

/// Whether this platform can make purchases at all.
 bool get isSupported;/// Store products by ID; an ID missing here is not for sale right now.
 Map<String, ProductDetails> get products;/// Products with a purchase in progress; every other product is idle.
 Map<String, PurchaseFlowStatus> get flowStatuses;/// Whether a restore the user asked for is running.
 bool get isRestoring;
/// Create a copy of ShopState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopStateCopyWith<ShopState> get copyWith => _$ShopStateCopyWithImpl<ShopState>(this as ShopState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ShopState'))
    ..add(DiagnosticsProperty('isSupported', isSupported))..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('flowStatuses', flowStatuses))..add(DiagnosticsProperty('isRestoring', isRestoring));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopState&&(identical(other.isSupported, isSupported) || other.isSupported == isSupported)&&const DeepCollectionEquality().equals(other.products, products)&&const DeepCollectionEquality().equals(other.flowStatuses, flowStatuses)&&(identical(other.isRestoring, isRestoring) || other.isRestoring == isRestoring));
}


@override
int get hashCode => Object.hash(runtimeType,isSupported,const DeepCollectionEquality().hash(products),const DeepCollectionEquality().hash(flowStatuses),isRestoring);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ShopState(isSupported: $isSupported, products: $products, flowStatuses: $flowStatuses, isRestoring: $isRestoring)';
}


}

/// @nodoc
abstract mixin class $ShopStateCopyWith<$Res>  {
  factory $ShopStateCopyWith(ShopState value, $Res Function(ShopState) _then) = _$ShopStateCopyWithImpl;
@useResult
$Res call({
 bool isSupported, Map<String, ProductDetails> products, Map<String, PurchaseFlowStatus> flowStatuses, bool isRestoring
});




}
/// @nodoc
class _$ShopStateCopyWithImpl<$Res>
    implements $ShopStateCopyWith<$Res> {
  _$ShopStateCopyWithImpl(this._self, this._then);

  final ShopState _self;
  final $Res Function(ShopState) _then;

/// Create a copy of ShopState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isSupported = null,Object? products = null,Object? flowStatuses = null,Object? isRestoring = null,}) {
  return _then(_self.copyWith(
isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as Map<String, ProductDetails>,flowStatuses: null == flowStatuses ? _self.flowStatuses : flowStatuses // ignore: cast_nullable_to_non_nullable
as Map<String, PurchaseFlowStatus>,isRestoring: null == isRestoring ? _self.isRestoring : isRestoring // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopState].
extension ShopStatePatterns on ShopState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopState value)  $default,){
final _that = this;
switch (_that) {
case _ShopState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopState value)?  $default,){
final _that = this;
switch (_that) {
case _ShopState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isSupported,  Map<String, ProductDetails> products,  Map<String, PurchaseFlowStatus> flowStatuses,  bool isRestoring)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopState() when $default != null:
return $default(_that.isSupported,_that.products,_that.flowStatuses,_that.isRestoring);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isSupported,  Map<String, ProductDetails> products,  Map<String, PurchaseFlowStatus> flowStatuses,  bool isRestoring)  $default,) {final _that = this;
switch (_that) {
case _ShopState():
return $default(_that.isSupported,_that.products,_that.flowStatuses,_that.isRestoring);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isSupported,  Map<String, ProductDetails> products,  Map<String, PurchaseFlowStatus> flowStatuses,  bool isRestoring)?  $default,) {final _that = this;
switch (_that) {
case _ShopState() when $default != null:
return $default(_that.isSupported,_that.products,_that.flowStatuses,_that.isRestoring);case _:
  return null;

}
}

}

/// @nodoc


class _ShopState extends ShopState with DiagnosticableTreeMixin {
  const _ShopState({this.isSupported = true, final  Map<String, ProductDetails> products = const <String, ProductDetails>{}, final  Map<String, PurchaseFlowStatus> flowStatuses = const <String, PurchaseFlowStatus>{}, this.isRestoring = false}): _products = products,_flowStatuses = flowStatuses,super._();
  

/// Whether this platform can make purchases at all.
@override@JsonKey() final  bool isSupported;
/// Store products by ID; an ID missing here is not for sale right now.
 final  Map<String, ProductDetails> _products;
/// Store products by ID; an ID missing here is not for sale right now.
@override@JsonKey() Map<String, ProductDetails> get products {
  if (_products is EqualUnmodifiableMapView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_products);
}

/// Products with a purchase in progress; every other product is idle.
 final  Map<String, PurchaseFlowStatus> _flowStatuses;
/// Products with a purchase in progress; every other product is idle.
@override@JsonKey() Map<String, PurchaseFlowStatus> get flowStatuses {
  if (_flowStatuses is EqualUnmodifiableMapView) return _flowStatuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_flowStatuses);
}

/// Whether a restore the user asked for is running.
@override@JsonKey() final  bool isRestoring;

/// Create a copy of ShopState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopStateCopyWith<_ShopState> get copyWith => __$ShopStateCopyWithImpl<_ShopState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ShopState'))
    ..add(DiagnosticsProperty('isSupported', isSupported))..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('flowStatuses', flowStatuses))..add(DiagnosticsProperty('isRestoring', isRestoring));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopState&&(identical(other.isSupported, isSupported) || other.isSupported == isSupported)&&const DeepCollectionEquality().equals(other._products, _products)&&const DeepCollectionEquality().equals(other._flowStatuses, _flowStatuses)&&(identical(other.isRestoring, isRestoring) || other.isRestoring == isRestoring));
}


@override
int get hashCode => Object.hash(runtimeType,isSupported,const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_flowStatuses),isRestoring);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ShopState(isSupported: $isSupported, products: $products, flowStatuses: $flowStatuses, isRestoring: $isRestoring)';
}


}

/// @nodoc
abstract mixin class _$ShopStateCopyWith<$Res> implements $ShopStateCopyWith<$Res> {
  factory _$ShopStateCopyWith(_ShopState value, $Res Function(_ShopState) _then) = __$ShopStateCopyWithImpl;
@override @useResult
$Res call({
 bool isSupported, Map<String, ProductDetails> products, Map<String, PurchaseFlowStatus> flowStatuses, bool isRestoring
});




}
/// @nodoc
class __$ShopStateCopyWithImpl<$Res>
    implements _$ShopStateCopyWith<$Res> {
  __$ShopStateCopyWithImpl(this._self, this._then);

  final _ShopState _self;
  final $Res Function(_ShopState) _then;

/// Create a copy of ShopState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isSupported = null,Object? products = null,Object? flowStatuses = null,Object? isRestoring = null,}) {
  return _then(_ShopState(
isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as Map<String, ProductDetails>,flowStatuses: null == flowStatuses ? _self._flowStatuses : flowStatuses // ignore: cast_nullable_to_non_nullable
as Map<String, PurchaseFlowStatus>,isRestoring: null == isRestoring ? _self.isRestoring : isRestoring // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
