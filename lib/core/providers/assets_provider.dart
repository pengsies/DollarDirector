import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/asset.dart';
import '../models/transaction.dart';
import 'database_provider.dart';

part 'assets_provider.g.dart';

const _uuid = Uuid();

@riverpod
Stream<List<AssetsTableData>> assetsStream(AssetsStreamRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.assetsDao.watchAll();
}

@riverpod
Future<AssetsTableData?> assetById(AssetByIdRef ref, String id) {
  final db = ref.watch(appDatabaseProvider);
  return db.assetsDao.getById(id);
}

@riverpod
class AssetsNotifier extends _$AssetsNotifier {
  @override
  Future<void> build() async {}

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<String> createAsset({
    required String name,
    required AssetType type,
    required double initialBalance,
    String? description,
    String? tickerSymbol,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    await _db.assetsDao.insertAsset(AssetsTableCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type.name),
      balance: Value(initialBalance),
      description: Value(description),
      tickerSymbol: Value(tickerSymbol),
      createdAt: Value(now),
    ));

    await _db.transactionsDao.insertTransaction(TransactionsTableCompanion(
      id: Value(_uuid.v4()),
      assetId: Value(id),
      assetName: Value(name),
      type: Value(TransactionType.accountCreated.name),
      amount: Value(initialBalance),
      description: const Value('Account created'),
      date: Value(now),
    ));

    return id;
  }

  Future<void> deleteAsset(String id) async {
    await _db.transactionsDao.deleteByAssetId(id);
    await _db.assetsDao.deleteAsset(id);
  }

  Future<void> addTransaction({
    required String assetId,
    required String assetName,
    required TransactionType type,
    required double amount,
    required String description,
  }) async {
    final asset = await _db.assetsDao.getById(assetId);
    if (asset == null) return;

    final newBalance = type == TransactionType.add
        ? asset.balance + amount
        : asset.balance - amount;

    await _db.transactionsDao.insertTransaction(TransactionsTableCompanion(
      id: Value(_uuid.v4()),
      assetId: Value(assetId),
      assetName: Value(assetName),
      type: Value(type.name),
      amount: Value(amount),
      description: Value(description),
      date: Value(DateTime.now()),
    ));

    await _db.assetsDao.updateBalance(assetId, newBalance);
  }
}
