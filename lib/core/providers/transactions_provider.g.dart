// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionsStreamHash() =>
    r'c4c3999f6a575b06db404da6f9213fe7b1b86fc1';

/// See also [transactionsStream].
@ProviderFor(transactionsStream)
final transactionsStreamProvider =
    AutoDisposeStreamProvider<List<TransactionsTableData>>.internal(
      transactionsStream,
      name: r'transactionsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TransactionsStreamRef =
    AutoDisposeStreamProviderRef<List<TransactionsTableData>>;
String _$transactionsByAssetHash() =>
    r'e6a5cb6c0af04fe0f7c1bd6533bff9699c0f1bc3';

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

/// See also [transactionsByAsset].
@ProviderFor(transactionsByAsset)
const transactionsByAssetProvider = TransactionsByAssetFamily();

/// See also [transactionsByAsset].
class TransactionsByAssetFamily
    extends Family<AsyncValue<List<TransactionsTableData>>> {
  /// See also [transactionsByAsset].
  const TransactionsByAssetFamily();

  /// See also [transactionsByAsset].
  TransactionsByAssetProvider call(String assetId) {
    return TransactionsByAssetProvider(assetId);
  }

  @override
  TransactionsByAssetProvider getProviderOverride(
    covariant TransactionsByAssetProvider provider,
  ) {
    return call(provider.assetId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionsByAssetProvider';
}

/// See also [transactionsByAsset].
class TransactionsByAssetProvider
    extends AutoDisposeStreamProvider<List<TransactionsTableData>> {
  /// See also [transactionsByAsset].
  TransactionsByAssetProvider(String assetId)
    : this._internal(
        (ref) => transactionsByAsset(ref as TransactionsByAssetRef, assetId),
        from: transactionsByAssetProvider,
        name: r'transactionsByAssetProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$transactionsByAssetHash,
        dependencies: TransactionsByAssetFamily._dependencies,
        allTransitiveDependencies:
            TransactionsByAssetFamily._allTransitiveDependencies,
        assetId: assetId,
      );

  TransactionsByAssetProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.assetId,
  }) : super.internal();

  final String assetId;

  @override
  Override overrideWith(
    Stream<List<TransactionsTableData>> Function(
      TransactionsByAssetRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionsByAssetProvider._internal(
        (ref) => create(ref as TransactionsByAssetRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        assetId: assetId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<TransactionsTableData>>
  createElement() {
    return _TransactionsByAssetProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsByAssetProvider && other.assetId == assetId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, assetId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TransactionsByAssetRef
    on AutoDisposeStreamProviderRef<List<TransactionsTableData>> {
  /// The parameter `assetId` of this provider.
  String get assetId;
}

class _TransactionsByAssetProviderElement
    extends AutoDisposeStreamProviderElement<List<TransactionsTableData>>
    with TransactionsByAssetRef {
  _TransactionsByAssetProviderElement(super.provider);

  @override
  String get assetId => (origin as TransactionsByAssetProvider).assetId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
