import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/models/saved_item_model.dart';
import '../../data/repositories/sync_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SyncRepository(db: db);
});

final vaultStreamProvider = StreamProvider.family<List<SavedItemModel>, String>((ref, userId) {
  final repository = ref.watch(syncRepositoryProvider);
  return repository.watchLocalItems(userId);
});

final localVaultStreamProvider =
    StreamProvider.family<List<SavedItemModel>, String>((ref, userId) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchAllItems(userId).map(
        (items) => items.map(SavedItemModel.fromDrift).toList(),
      );
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedTypeFilterProvider = StateProvider<String?>((ref) => null);

class VaultNotifier extends StateNotifier<AsyncValue<void>> {
  final SyncRepository _repository;

  VaultNotifier(this._repository) : super(const AsyncData(null));

  Future<void> addItem(SavedItemModel item) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.saveItem(item);
    });
  }

  Future<void> deleteItem(String userId, String itemId) async {
    state = await AsyncValue.guard(() async {
      await _repository.deleteItem(userId, itemId);
    });
  }

  Future<void> refreshVault(String userId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.fetchRemoteAndSyncLocal(userId);
      await _repository.syncPendingItems(userId);
    });
  }
}

final vaultNotifierProvider = StateNotifierProvider<VaultNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(syncRepositoryProvider);
  return VaultNotifier(repository);
});
