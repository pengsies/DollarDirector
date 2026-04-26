// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

RecurringCondition _$RecurringConditionFromJson(Map<String, dynamic> json) {
  return _RecurringCondition.fromJson(json);
}

/// @nodoc
mixin _$RecurringCondition {
  String get triggerAssetId => throw _privateConstructorUsedError;
  TriggerType get triggerType => throw _privateConstructorUsedError;

  /// Serializes this RecurringCondition to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecurringCondition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecurringConditionCopyWith<RecurringCondition> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecurringConditionCopyWith<$Res> {
  factory $RecurringConditionCopyWith(
    RecurringCondition value,
    $Res Function(RecurringCondition) then,
  ) = _$RecurringConditionCopyWithImpl<$Res, RecurringCondition>;
  @useResult
  $Res call({String triggerAssetId, TriggerType triggerType});
}

/// @nodoc
class _$RecurringConditionCopyWithImpl<$Res, $Val extends RecurringCondition>
    implements $RecurringConditionCopyWith<$Res> {
  _$RecurringConditionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecurringCondition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? triggerAssetId = null, Object? triggerType = null}) {
    return _then(
      _value.copyWith(
            triggerAssetId: null == triggerAssetId
                ? _value.triggerAssetId
                : triggerAssetId // ignore: cast_nullable_to_non_nullable
                      as String,
            triggerType: null == triggerType
                ? _value.triggerType
                : triggerType // ignore: cast_nullable_to_non_nullable
                      as TriggerType,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RecurringConditionImplCopyWith<$Res>
    implements $RecurringConditionCopyWith<$Res> {
  factory _$$RecurringConditionImplCopyWith(
    _$RecurringConditionImpl value,
    $Res Function(_$RecurringConditionImpl) then,
  ) = __$$RecurringConditionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String triggerAssetId, TriggerType triggerType});
}

/// @nodoc
class __$$RecurringConditionImplCopyWithImpl<$Res>
    extends _$RecurringConditionCopyWithImpl<$Res, _$RecurringConditionImpl>
    implements _$$RecurringConditionImplCopyWith<$Res> {
  __$$RecurringConditionImplCopyWithImpl(
    _$RecurringConditionImpl _value,
    $Res Function(_$RecurringConditionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecurringCondition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? triggerAssetId = null, Object? triggerType = null}) {
    return _then(
      _$RecurringConditionImpl(
        triggerAssetId: null == triggerAssetId
            ? _value.triggerAssetId
            : triggerAssetId // ignore: cast_nullable_to_non_nullable
                  as String,
        triggerType: null == triggerType
            ? _value.triggerType
            : triggerType // ignore: cast_nullable_to_non_nullable
                  as TriggerType,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RecurringConditionImpl implements _RecurringCondition {
  const _$RecurringConditionImpl({
    required this.triggerAssetId,
    required this.triggerType,
  });

  factory _$RecurringConditionImpl.fromJson(Map<String, dynamic> json) =>
      _$$RecurringConditionImplFromJson(json);

  @override
  final String triggerAssetId;
  @override
  final TriggerType triggerType;

  @override
  String toString() {
    return 'RecurringCondition(triggerAssetId: $triggerAssetId, triggerType: $triggerType)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecurringConditionImpl &&
            (identical(other.triggerAssetId, triggerAssetId) ||
                other.triggerAssetId == triggerAssetId) &&
            (identical(other.triggerType, triggerType) ||
                other.triggerType == triggerType));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, triggerAssetId, triggerType);

  /// Create a copy of RecurringCondition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecurringConditionImplCopyWith<_$RecurringConditionImpl> get copyWith =>
      __$$RecurringConditionImplCopyWithImpl<_$RecurringConditionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$RecurringConditionImplToJson(this);
  }
}

abstract class _RecurringCondition implements RecurringCondition {
  const factory _RecurringCondition({
    required final String triggerAssetId,
    required final TriggerType triggerType,
  }) = _$RecurringConditionImpl;

  factory _RecurringCondition.fromJson(Map<String, dynamic> json) =
      _$RecurringConditionImpl.fromJson;

  @override
  String get triggerAssetId;
  @override
  TriggerType get triggerType;

  /// Create a copy of RecurringCondition
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecurringConditionImplCopyWith<_$RecurringConditionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RecurringTransaction _$RecurringTransactionFromJson(Map<String, dynamic> json) {
  return _RecurringTransaction.fromJson(json);
}

/// @nodoc
mixin _$RecurringTransaction {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get assetId => throw _privateConstructorUsedError;
  TransactionType get type => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  RecurringFrequency get frequency => throw _privateConstructorUsedError;
  int? get customDays => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime? get lastExecutedAt => throw _privateConstructorUsedError;
  RecurringCondition? get condition => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  /// Serializes this RecurringTransaction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecurringTransactionCopyWith<RecurringTransaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecurringTransactionCopyWith<$Res> {
  factory $RecurringTransactionCopyWith(
    RecurringTransaction value,
    $Res Function(RecurringTransaction) then,
  ) = _$RecurringTransactionCopyWithImpl<$Res, RecurringTransaction>;
  @useResult
  $Res call({
    String id,
    String name,
    String assetId,
    TransactionType type,
    double amount,
    RecurringFrequency frequency,
    int? customDays,
    DateTime startDate,
    DateTime? lastExecutedAt,
    RecurringCondition? condition,
    bool isActive,
  });

  $RecurringConditionCopyWith<$Res>? get condition;
}

/// @nodoc
class _$RecurringTransactionCopyWithImpl<
  $Res,
  $Val extends RecurringTransaction
>
    implements $RecurringTransactionCopyWith<$Res> {
  _$RecurringTransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? assetId = null,
    Object? type = null,
    Object? amount = null,
    Object? frequency = null,
    Object? customDays = freezed,
    Object? startDate = null,
    Object? lastExecutedAt = freezed,
    Object? condition = freezed,
    Object? isActive = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            assetId: null == assetId
                ? _value.assetId
                : assetId // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as TransactionType,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            frequency: null == frequency
                ? _value.frequency
                : frequency // ignore: cast_nullable_to_non_nullable
                      as RecurringFrequency,
            customDays: freezed == customDays
                ? _value.customDays
                : customDays // ignore: cast_nullable_to_non_nullable
                      as int?,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            lastExecutedAt: freezed == lastExecutedAt
                ? _value.lastExecutedAt
                : lastExecutedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            condition: freezed == condition
                ? _value.condition
                : condition // ignore: cast_nullable_to_non_nullable
                      as RecurringCondition?,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecurringConditionCopyWith<$Res>? get condition {
    if (_value.condition == null) {
      return null;
    }

    return $RecurringConditionCopyWith<$Res>(_value.condition!, (value) {
      return _then(_value.copyWith(condition: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecurringTransactionImplCopyWith<$Res>
    implements $RecurringTransactionCopyWith<$Res> {
  factory _$$RecurringTransactionImplCopyWith(
    _$RecurringTransactionImpl value,
    $Res Function(_$RecurringTransactionImpl) then,
  ) = __$$RecurringTransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String assetId,
    TransactionType type,
    double amount,
    RecurringFrequency frequency,
    int? customDays,
    DateTime startDate,
    DateTime? lastExecutedAt,
    RecurringCondition? condition,
    bool isActive,
  });

  @override
  $RecurringConditionCopyWith<$Res>? get condition;
}

/// @nodoc
class __$$RecurringTransactionImplCopyWithImpl<$Res>
    extends _$RecurringTransactionCopyWithImpl<$Res, _$RecurringTransactionImpl>
    implements _$$RecurringTransactionImplCopyWith<$Res> {
  __$$RecurringTransactionImplCopyWithImpl(
    _$RecurringTransactionImpl _value,
    $Res Function(_$RecurringTransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? assetId = null,
    Object? type = null,
    Object? amount = null,
    Object? frequency = null,
    Object? customDays = freezed,
    Object? startDate = null,
    Object? lastExecutedAt = freezed,
    Object? condition = freezed,
    Object? isActive = null,
  }) {
    return _then(
      _$RecurringTransactionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        assetId: null == assetId
            ? _value.assetId
            : assetId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as TransactionType,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        frequency: null == frequency
            ? _value.frequency
            : frequency // ignore: cast_nullable_to_non_nullable
                  as RecurringFrequency,
        customDays: freezed == customDays
            ? _value.customDays
            : customDays // ignore: cast_nullable_to_non_nullable
                  as int?,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastExecutedAt: freezed == lastExecutedAt
            ? _value.lastExecutedAt
            : lastExecutedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        condition: freezed == condition
            ? _value.condition
            : condition // ignore: cast_nullable_to_non_nullable
                  as RecurringCondition?,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RecurringTransactionImpl implements _RecurringTransaction {
  const _$RecurringTransactionImpl({
    required this.id,
    required this.name,
    required this.assetId,
    required this.type,
    required this.amount,
    required this.frequency,
    this.customDays,
    required this.startDate,
    this.lastExecutedAt,
    this.condition,
    required this.isActive,
  });

  factory _$RecurringTransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$RecurringTransactionImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String assetId;
  @override
  final TransactionType type;
  @override
  final double amount;
  @override
  final RecurringFrequency frequency;
  @override
  final int? customDays;
  @override
  final DateTime startDate;
  @override
  final DateTime? lastExecutedAt;
  @override
  final RecurringCondition? condition;
  @override
  final bool isActive;

  @override
  String toString() {
    return 'RecurringTransaction(id: $id, name: $name, assetId: $assetId, type: $type, amount: $amount, frequency: $frequency, customDays: $customDays, startDate: $startDate, lastExecutedAt: $lastExecutedAt, condition: $condition, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecurringTransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.assetId, assetId) || other.assetId == assetId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.frequency, frequency) ||
                other.frequency == frequency) &&
            (identical(other.customDays, customDays) ||
                other.customDays == customDays) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.lastExecutedAt, lastExecutedAt) ||
                other.lastExecutedAt == lastExecutedAt) &&
            (identical(other.condition, condition) ||
                other.condition == condition) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    assetId,
    type,
    amount,
    frequency,
    customDays,
    startDate,
    lastExecutedAt,
    condition,
    isActive,
  );

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecurringTransactionImplCopyWith<_$RecurringTransactionImpl>
  get copyWith =>
      __$$RecurringTransactionImplCopyWithImpl<_$RecurringTransactionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$RecurringTransactionImplToJson(this);
  }
}

abstract class _RecurringTransaction implements RecurringTransaction {
  const factory _RecurringTransaction({
    required final String id,
    required final String name,
    required final String assetId,
    required final TransactionType type,
    required final double amount,
    required final RecurringFrequency frequency,
    final int? customDays,
    required final DateTime startDate,
    final DateTime? lastExecutedAt,
    final RecurringCondition? condition,
    required final bool isActive,
  }) = _$RecurringTransactionImpl;

  factory _RecurringTransaction.fromJson(Map<String, dynamic> json) =
      _$RecurringTransactionImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get assetId;
  @override
  TransactionType get type;
  @override
  double get amount;
  @override
  RecurringFrequency get frequency;
  @override
  int? get customDays;
  @override
  DateTime get startDate;
  @override
  DateTime? get lastExecutedAt;
  @override
  RecurringCondition? get condition;
  @override
  bool get isActive;

  /// Create a copy of RecurringTransaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecurringTransactionImplCopyWith<_$RecurringTransactionImpl>
  get copyWith => throw _privateConstructorUsedError;
}
