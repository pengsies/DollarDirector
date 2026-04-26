// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recurringStreamHash() => r'4c9549d46a0b2d0da7b4cf5124e7810cd9320dcf';

/// See also [recurringStream].
@ProviderFor(recurringStream)
final recurringStreamProvider =
    AutoDisposeStreamProvider<List<RecurringTransactionsTableData>>.internal(
      recurringStream,
      name: r'recurringStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$recurringStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecurringStreamRef =
    AutoDisposeStreamProviderRef<List<RecurringTransactionsTableData>>;
String _$recurringNotifierHash() => r'3a3e868715cce3ea3eaabf6bce421741561e2800';

/// See also [RecurringNotifier].
@ProviderFor(RecurringNotifier)
final recurringNotifierProvider =
    AutoDisposeAsyncNotifierProvider<RecurringNotifier, void>.internal(
      RecurringNotifier.new,
      name: r'recurringNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$recurringNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RecurringNotifier = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
