// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assets_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$assetsStreamHash() => r'1e4e445201984e980bfc60d4e5fab724f4da0e40';

/// See also [assetsStream].
@ProviderFor(assetsStream)
final assetsStreamProvider =
    AutoDisposeStreamProvider<List<AssetsTableData>>.internal(
      assetsStream,
      name: r'assetsStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$assetsStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AssetsStreamRef = AutoDisposeStreamProviderRef<List<AssetsTableData>>;
String _$assetByIdHash() => r'0944f08b1e15845878cb7ac126f840236d924261';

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

/// See also [assetById].
@ProviderFor(assetById)
const assetByIdProvider = AssetByIdFamily();

/// See also [assetById].
class AssetByIdFamily extends Family<AsyncValue<AssetsTableData?>> {
  /// See also [assetById].
  const AssetByIdFamily();

  /// See also [assetById].
  AssetByIdProvider call(String id) {
    return AssetByIdProvider(id);
  }

  @override
  AssetByIdProvider getProviderOverride(covariant AssetByIdProvider provider) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'assetByIdProvider';
}

/// See also [assetById].
class AssetByIdProvider extends AutoDisposeFutureProvider<AssetsTableData?> {
  /// See also [assetById].
  AssetByIdProvider(String id)
    : this._internal(
        (ref) => assetById(ref as AssetByIdRef, id),
        from: assetByIdProvider,
        name: r'assetByIdProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$assetByIdHash,
        dependencies: AssetByIdFamily._dependencies,
        allTransitiveDependencies: AssetByIdFamily._allTransitiveDependencies,
        id: id,
      );

  AssetByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(
    FutureOr<AssetsTableData?> Function(AssetByIdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AssetByIdProvider._internal(
        (ref) => create(ref as AssetByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<AssetsTableData?> createElement() {
    return _AssetByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AssetByIdProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AssetByIdRef on AutoDisposeFutureProviderRef<AssetsTableData?> {
  /// The parameter `id` of this provider.
  String get id;
}

class _AssetByIdProviderElement
    extends AutoDisposeFutureProviderElement<AssetsTableData?>
    with AssetByIdRef {
  _AssetByIdProviderElement(super.provider);

  @override
  String get id => (origin as AssetByIdProvider).id;
}

String _$assetsNotifierHash() => r'5ac3d3abbed471c7db1733b6792f5c7cccf05d8e';

/// See also [AssetsNotifier].
@ProviderFor(AssetsNotifier)
final assetsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<AssetsNotifier, void>.internal(
      AssetsNotifier.new,
      name: r'assetsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$assetsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AssetsNotifier = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
