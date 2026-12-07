import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/supabase_client.dart';
import '../datasources/local/app_database.dart';
import '../models/saved_item_model.dart';

class SyncRepository {
  final AppDatabase _db;
  final SupabaseClient? _supabase;

  SyncRepository({
    required AppDatabase db,
    SupabaseClient? supabase,
  })  : _db = db,
        _supabase = supabase ?? SupabaseService.client;

  Stream<List<SavedItemModel>> watchLocalItems(String userId) {
    return _db.watchAllItems(userId).map(
          (list) => list.map((item) => SavedItemModel.fromDrift(item)).toList(),
        );
  }

  Future<void> saveItem(SavedItemModel item) async {
    await _db.insertOrUpdateItem(item.toDriftCompanion());
    unawaited(syncPendingItems(item.userId));
  }

  Future<void> syncPendingItems(String userId) async {
    final client = _supabase;
    if (client == null) return;
    try {
      final unsyncedItems = await _db.getUnsyncedItems(userId);
      if (unsyncedItems.isEmpty) return;

      for (var driftData in unsyncedItems) {
        final model = SavedItemModel.fromDrift(driftData);
        await client.from('saved_items').upsert(model.toSupabaseJson());
        await _db.markAsSynced(model.id);
      }
    } catch (_) {}
  }

  Future<void> fetchRemoteAndSyncLocal(String userId) async {
    final client = _supabase;
    if (client == null) return;
    try {
      final response = await client
          .from('saved_items')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final remoteList = (response as List)
          .map((json) => SavedItemModel.fromSupabaseJson(json))
          .toList();

      for (var item in remoteList) {
        await _db.insertOrUpdateItem(item.toDriftCompanion());
      }
    } catch (_) {}
  }

  Future<void> deleteItem(String userId, String itemId) async {
    await _db.deleteItem(itemId);
    final client = _supabase;
    if (client == null) return;
    try {
      await client.from('saved_items').delete().eq('id', itemId);
    } catch (_) {}
  }

  Future<List<SavedItemModel>> searchVault({
    required String userId,
    required String query,
    List<double>? queryEmbedding,
    String? contentTypeFilter,
  }) async {
    if (query.trim().isEmpty) {
      final localData = await _db.searchLocal(userId, '');
      return localData.map((e) => SavedItemModel.fromDrift(e)).toList();
    }

    final client = _supabase;
    if (client != null && queryEmbedding != null && queryEmbedding.isNotEmpty) {
      try {
        final response = await client.rpc('match_items', params: {
          'query_embedding': queryEmbedding,
          'match_threshold': 0.25,
          'match_count': 20,
          'filter_content_type': contentTypeFilter,
        });

        final results = (response as List)
            .map((json) => SavedItemModel.fromSupabaseJson(json))
            .toList();

        return results;
      } catch (_) {}
    }

    final localData = await _db.searchLocal(userId, query);
    return localData.map((e) => SavedItemModel.fromDrift(e)).toList();
  }
}
