// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShopEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ShopEvent()';
}


}

/// @nodoc
class $ShopEventCopyWith<$Res>  {
$ShopEventCopyWith(ShopEvent _, $Res Function(ShopEvent) __);
}


/// Adds pattern-matching-related methods to [ShopEvent].
extension ShopEventPatterns on ShopEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PurchaseCompleted value)?  purchaseCompleted,TResult Function( PurchaseRestored value)?  purchaseRestored,TResult Function( PurchasePending value)?  purchasePending,TResult Function( PurchaseCancelled value)?  purchaseCancelled,TResult Function( PurchaseFailed value)?  purchaseFailed,TResult Function( RestoreCompleted value)?  restoreCompleted,TResult Function( RestoreFailed value)?  restoreFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PurchaseCompleted() when purchaseCompleted != null:
return purchaseCompleted(_that);case PurchaseRestored() when purchaseRestored != null:
return purchaseRestored(_that);case PurchasePending() when purchasePending != null:
return purchasePending(_that);case PurchaseCancelled() when purchaseCancelled != null:
return purchaseCancelled(_that);case PurchaseFailed() when purchaseFailed != null:
return purchaseFailed(_that);case RestoreCompleted() when restoreCompleted != null:
return restoreCompleted(_that);case RestoreFailed() when restoreFailed != null:
return restoreFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PurchaseCompleted value)  purchaseCompleted,required TResult Function( PurchaseRestored value)  purchaseRestored,required TResult Function( PurchasePending value)  purchasePending,required TResult Function( PurchaseCancelled value)  purchaseCancelled,required TResult Function( PurchaseFailed value)  purchaseFailed,required TResult Function( RestoreCompleted value)  restoreCompleted,required TResult Function( RestoreFailed value)  restoreFailed,}){
final _that = this;
switch (_that) {
case PurchaseCompleted():
return purchaseCompleted(_that);case PurchaseRestored():
return purchaseRestored(_that);case PurchasePending():
return purchasePending(_that);case PurchaseCancelled():
return purchaseCancelled(_that);case PurchaseFailed():
return purchaseFailed(_that);case RestoreCompleted():
return restoreCompleted(_that);case RestoreFailed():
return restoreFailed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PurchaseCompleted value)?  purchaseCompleted,TResult? Function( PurchaseRestored value)?  purchaseRestored,TResult? Function( PurchasePending value)?  purchasePending,TResult? Function( PurchaseCancelled value)?  purchaseCancelled,TResult? Function( PurchaseFailed value)?  purchaseFailed,TResult? Function( RestoreCompleted value)?  restoreCompleted,TResult? Function( RestoreFailed value)?  restoreFailed,}){
final _that = this;
switch (_that) {
case PurchaseCompleted() when purchaseCompleted != null:
return purchaseCompleted(_that);case PurchaseRestored() when purchaseRestored != null:
return purchaseRestored(_that);case PurchasePending() when purchasePending != null:
return purchasePending(_that);case PurchaseCancelled() when purchaseCancelled != null:
return purchaseCancelled(_that);case PurchaseFailed() when purchaseFailed != null:
return purchaseFailed(_that);case RestoreCompleted() when restoreCompleted != null:
return restoreCompleted(_that);case RestoreFailed() when restoreFailed != null:
return restoreFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String productId)?  purchaseCompleted,TResult Function( String productId)?  purchaseRestored,TResult Function( String productId)?  purchasePending,TResult Function( String? productId)?  purchaseCancelled,TResult Function( String? productId,  ShopFailure reason)?  purchaseFailed,TResult Function( int restoredCount)?  restoreCompleted,TResult Function()?  restoreFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PurchaseCompleted() when purchaseCompleted != null:
return purchaseCompleted(_that.productId);case PurchaseRestored() when purchaseRestored != null:
return purchaseRestored(_that.productId);case PurchasePending() when purchasePending != null:
return purchasePending(_that.productId);case PurchaseCancelled() when purchaseCancelled != null:
return purchaseCancelled(_that.productId);case PurchaseFailed() when purchaseFailed != null:
return purchaseFailed(_that.productId,_that.reason);case RestoreCompleted() when restoreCompleted != null:
return restoreCompleted(_that.restoredCount);case RestoreFailed() when restoreFailed != null:
return restoreFailed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String productId)  purchaseCompleted,required TResult Function( String productId)  purchaseRestored,required TResult Function( String productId)  purchasePending,required TResult Function( String? productId)  purchaseCancelled,required TResult Function( String? productId,  ShopFailure reason)  purchaseFailed,required TResult Function( int restoredCount)  restoreCompleted,required TResult Function()  restoreFailed,}) {final _that = this;
switch (_that) {
case PurchaseCompleted():
return purchaseCompleted(_that.productId);case PurchaseRestored():
return purchaseRestored(_that.productId);case PurchasePending():
return purchasePending(_that.productId);case PurchaseCancelled():
return purchaseCancelled(_that.productId);case PurchaseFailed():
return purchaseFailed(_that.productId,_that.reason);case RestoreCompleted():
return restoreCompleted(_that.restoredCount);case RestoreFailed():
return restoreFailed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String productId)?  purchaseCompleted,TResult? Function( String productId)?  purchaseRestored,TResult? Function( String productId)?  purchasePending,TResult? Function( String? productId)?  purchaseCancelled,TResult? Function( String? productId,  ShopFailure reason)?  purchaseFailed,TResult? Function( int restoredCount)?  restoreCompleted,TResult? Function()?  restoreFailed,}) {final _that = this;
switch (_that) {
case PurchaseCompleted() when purchaseCompleted != null:
return purchaseCompleted(_that.productId);case PurchaseRestored() when purchaseRestored != null:
return purchaseRestored(_that.productId);case PurchasePending() when purchasePending != null:
return purchasePending(_that.productId);case PurchaseCancelled() when purchaseCancelled != null:
return purchaseCancelled(_that.productId);case PurchaseFailed() when purchaseFailed != null:
return purchaseFailed(_that.productId,_that.reason);case RestoreCompleted() when restoreCompleted != null:
return restoreCompleted(_that.restoredCount);case RestoreFailed() when restoreFailed != null:
return restoreFailed();case _:
  return null;

}
}

}

/// @nodoc


class PurchaseCompleted implements ShopEvent {
  const PurchaseCompleted(this.productId);
  

 final  String productId;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseCompletedCopyWith<PurchaseCompleted> get copyWith => _$PurchaseCompletedCopyWithImpl<PurchaseCompleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseCompleted&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'ShopEvent.purchaseCompleted(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $PurchaseCompletedCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $PurchaseCompletedCopyWith(PurchaseCompleted value, $Res Function(PurchaseCompleted) _then) = _$PurchaseCompletedCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$PurchaseCompletedCopyWithImpl<$Res>
    implements $PurchaseCompletedCopyWith<$Res> {
  _$PurchaseCompletedCopyWithImpl(this._self, this._then);

  final PurchaseCompleted _self;
  final $Res Function(PurchaseCompleted) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(PurchaseCompleted(
null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PurchaseRestored implements ShopEvent {
  const PurchaseRestored(this.productId);
  

 final  String productId;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseRestoredCopyWith<PurchaseRestored> get copyWith => _$PurchaseRestoredCopyWithImpl<PurchaseRestored>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseRestored&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'ShopEvent.purchaseRestored(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $PurchaseRestoredCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $PurchaseRestoredCopyWith(PurchaseRestored value, $Res Function(PurchaseRestored) _then) = _$PurchaseRestoredCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$PurchaseRestoredCopyWithImpl<$Res>
    implements $PurchaseRestoredCopyWith<$Res> {
  _$PurchaseRestoredCopyWithImpl(this._self, this._then);

  final PurchaseRestored _self;
  final $Res Function(PurchaseRestored) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(PurchaseRestored(
null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PurchasePending implements ShopEvent {
  const PurchasePending(this.productId);
  

 final  String productId;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchasePendingCopyWith<PurchasePending> get copyWith => _$PurchasePendingCopyWithImpl<PurchasePending>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchasePending&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'ShopEvent.purchasePending(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $PurchasePendingCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $PurchasePendingCopyWith(PurchasePending value, $Res Function(PurchasePending) _then) = _$PurchasePendingCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$PurchasePendingCopyWithImpl<$Res>
    implements $PurchasePendingCopyWith<$Res> {
  _$PurchasePendingCopyWithImpl(this._self, this._then);

  final PurchasePending _self;
  final $Res Function(PurchasePending) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(PurchasePending(
null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PurchaseCancelled implements ShopEvent {
  const PurchaseCancelled(this.productId);
  

 final  String? productId;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseCancelledCopyWith<PurchaseCancelled> get copyWith => _$PurchaseCancelledCopyWithImpl<PurchaseCancelled>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseCancelled&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'ShopEvent.purchaseCancelled(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $PurchaseCancelledCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $PurchaseCancelledCopyWith(PurchaseCancelled value, $Res Function(PurchaseCancelled) _then) = _$PurchaseCancelledCopyWithImpl;
@useResult
$Res call({
 String? productId
});




}
/// @nodoc
class _$PurchaseCancelledCopyWithImpl<$Res>
    implements $PurchaseCancelledCopyWith<$Res> {
  _$PurchaseCancelledCopyWithImpl(this._self, this._then);

  final PurchaseCancelled _self;
  final $Res Function(PurchaseCancelled) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = freezed,}) {
  return _then(PurchaseCancelled(
freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PurchaseFailed implements ShopEvent {
  const PurchaseFailed(this.productId, this.reason);
  

 final  String? productId;
 final  ShopFailure reason;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseFailedCopyWith<PurchaseFailed> get copyWith => _$PurchaseFailedCopyWithImpl<PurchaseFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseFailed&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,productId,reason);

@override
String toString() {
  return 'ShopEvent.purchaseFailed(productId: $productId, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $PurchaseFailedCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $PurchaseFailedCopyWith(PurchaseFailed value, $Res Function(PurchaseFailed) _then) = _$PurchaseFailedCopyWithImpl;
@useResult
$Res call({
 String? productId, ShopFailure reason
});




}
/// @nodoc
class _$PurchaseFailedCopyWithImpl<$Res>
    implements $PurchaseFailedCopyWith<$Res> {
  _$PurchaseFailedCopyWithImpl(this._self, this._then);

  final PurchaseFailed _self;
  final $Res Function(PurchaseFailed) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = freezed,Object? reason = null,}) {
  return _then(PurchaseFailed(
freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ShopFailure,
  ));
}


}

/// @nodoc


class RestoreCompleted implements ShopEvent {
  const RestoreCompleted(this.restoredCount);
  

 final  int restoredCount;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestoreCompletedCopyWith<RestoreCompleted> get copyWith => _$RestoreCompletedCopyWithImpl<RestoreCompleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreCompleted&&(identical(other.restoredCount, restoredCount) || other.restoredCount == restoredCount));
}


@override
int get hashCode => Object.hash(runtimeType,restoredCount);

@override
String toString() {
  return 'ShopEvent.restoreCompleted(restoredCount: $restoredCount)';
}


}

/// @nodoc
abstract mixin class $RestoreCompletedCopyWith<$Res> implements $ShopEventCopyWith<$Res> {
  factory $RestoreCompletedCopyWith(RestoreCompleted value, $Res Function(RestoreCompleted) _then) = _$RestoreCompletedCopyWithImpl;
@useResult
$Res call({
 int restoredCount
});




}
/// @nodoc
class _$RestoreCompletedCopyWithImpl<$Res>
    implements $RestoreCompletedCopyWith<$Res> {
  _$RestoreCompletedCopyWithImpl(this._self, this._then);

  final RestoreCompleted _self;
  final $Res Function(RestoreCompleted) _then;

/// Create a copy of ShopEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? restoredCount = null,}) {
  return _then(RestoreCompleted(
null == restoredCount ? _self.restoredCount : restoredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class RestoreFailed implements ShopEvent {
  const RestoreFailed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ShopEvent.restoreFailed()';
}


}




// dart format on
