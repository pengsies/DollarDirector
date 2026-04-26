// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$alphaVantageServiceHash() =>
    r'ba20e699e7d509c8664dfaacf57095c54e86ccfd';

/// See also [alphaVantageService].
@ProviderFor(alphaVantageService)
final alphaVantageServiceProvider = Provider<AlphaVantageService>.internal(
  alphaVantageService,
  name: r'alphaVantageServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$alphaVantageServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AlphaVantageServiceRef = ProviderRef<AlphaVantageService>;
String _$stockQuoteNotifierHash() =>
    r'fddd173a2bf858c0c92ea1f7add6235831947563';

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

abstract class _$StockQuoteNotifier
    extends BuildlessAutoDisposeAsyncNotifier<StockQuote?> {
  late final String ticker;

  FutureOr<StockQuote?> build(String ticker);
}

/// See also [StockQuoteNotifier].
@ProviderFor(StockQuoteNotifier)
const stockQuoteNotifierProvider = StockQuoteNotifierFamily();

/// See also [StockQuoteNotifier].
class StockQuoteNotifierFamily extends Family<AsyncValue<StockQuote?>> {
  /// See also [StockQuoteNotifier].
  const StockQuoteNotifierFamily();

  /// See also [StockQuoteNotifier].
  StockQuoteNotifierProvider call(String ticker) {
    return StockQuoteNotifierProvider(ticker);
  }

  @override
  StockQuoteNotifierProvider getProviderOverride(
    covariant StockQuoteNotifierProvider provider,
  ) {
    return call(provider.ticker);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'stockQuoteNotifierProvider';
}

/// See also [StockQuoteNotifier].
class StockQuoteNotifierProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<StockQuoteNotifier, StockQuote?> {
  /// See also [StockQuoteNotifier].
  StockQuoteNotifierProvider(String ticker)
    : this._internal(
        () => StockQuoteNotifier()..ticker = ticker,
        from: stockQuoteNotifierProvider,
        name: r'stockQuoteNotifierProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$stockQuoteNotifierHash,
        dependencies: StockQuoteNotifierFamily._dependencies,
        allTransitiveDependencies:
            StockQuoteNotifierFamily._allTransitiveDependencies,
        ticker: ticker,
      );

  StockQuoteNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.ticker,
  }) : super.internal();

  final String ticker;

  @override
  FutureOr<StockQuote?> runNotifierBuild(
    covariant StockQuoteNotifier notifier,
  ) {
    return notifier.build(ticker);
  }

  @override
  Override overrideWith(StockQuoteNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: StockQuoteNotifierProvider._internal(
        () => create()..ticker = ticker,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        ticker: ticker,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<StockQuoteNotifier, StockQuote?>
  createElement() {
    return _StockQuoteNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StockQuoteNotifierProvider && other.ticker == ticker;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, ticker.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StockQuoteNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<StockQuote?> {
  /// The parameter `ticker` of this provider.
  String get ticker;
}

class _StockQuoteNotifierProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<StockQuoteNotifier, StockQuote?>
    with StockQuoteNotifierRef {
  _StockQuoteNotifierProviderElement(super.provider);

  @override
  String get ticker => (origin as StockQuoteNotifierProvider).ticker;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
