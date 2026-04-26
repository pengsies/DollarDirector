// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budgets_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$budgetsStreamHash() => r'f3f57cd31d8f04d00e7a9d1d46ecab2bf933f267';

/// See also [budgetsStream].
@ProviderFor(budgetsStream)
final budgetsStreamProvider =
    AutoDisposeStreamProvider<List<BudgetsTableData>>.internal(
      budgetsStream,
      name: r'budgetsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$budgetsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BudgetsStreamRef = AutoDisposeStreamProviderRef<List<BudgetsTableData>>;
String _$budgetSpendingHash() => r'2fa2c991381c1654212790760a8dd935eed5a523';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [budgetSpending].
@ProviderFor(budgetSpending)
const budgetSpendingProvider = BudgetSpendingFamily();

/// See also [budgetSpending].
class BudgetSpendingFamily extends Family<AsyncValue<double>> {
  /// See also [budgetSpending].
  const BudgetSpendingFamily();

  /// See also [budgetSpending].
  BudgetSpendingProvider call(String budgetId) {
    return BudgetSpendingProvider(budgetId);
  }

  @override
  BudgetSpendingProvider getProviderOverride(
    covariant BudgetSpendingProvider provider,
  ) {
    return call(provider.budgetId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'budgetSpendingProvider';
}

/// See also [budgetSpending].
class BudgetSpendingProvider extends AutoDisposeFutureProvider<double> {
  /// See also [budgetSpending].
  BudgetSpendingProvider(String budgetId)
    : this._internal(
        (ref) => budgetSpending(ref as BudgetSpendingRef, budgetId),
        from: budgetSpendingProvider,
        name: r'budgetSpendingProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$budgetSpendingHash,
        dependencies: BudgetSpendingFamily._dependencies,
        allTransitiveDependencies:
            BudgetSpendingFamily._allTransitiveDependencies,
        budgetId: budgetId,
      );

  BudgetSpendingProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.budgetId,
  }) : super.internal();

  final String budgetId;

  @override
  Override overrideWith(
    FutureOr<double> Function(BudgetSpendingRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BudgetSpendingProvider._internal(
        (ref) => create(ref as BudgetSpendingRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        budgetId: budgetId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<double> createElement() {
    return _BudgetSpendingProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetSpendingProvider && other.budgetId == budgetId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, budgetId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BudgetSpendingRef on AutoDisposeFutureProviderRef<double> {
  /// The parameter `budgetId` of this provider.
  String get budgetId;
}

class _BudgetSpendingProviderElement
    extends AutoDisposeFutureProviderElement<double>
    with BudgetSpendingRef {
  _BudgetSpendingProviderElement(super.provider);

  @override
  String get budgetId => (origin as BudgetSpendingProvider).budgetId;
}

String _$budgetsNotifierHash() => r'7cb8da85b6fe8afd1fa9533c6fc6a154b6f51718';

/// See also [BudgetsNotifier].
@ProviderFor(BudgetsNotifier)
final budgetsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<BudgetsNotifier, void>.internal(
      BudgetsNotifier.new,
      name: r'budgetsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$budgetsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BudgetsNotifier = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
