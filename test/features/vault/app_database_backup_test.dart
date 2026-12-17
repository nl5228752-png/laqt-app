import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqt/features/vault/data/datasources/local/app_database.dart';

void main() {
  test('SQLite snapshot restores rows and merges with existing items', () async {
    final directory = await Directory.systemTemp.createTemp('laqt-backup-test');
    final source = AppDatabase.fromBackupFile(File('${directory.path}/source.sqlite'));
    final local = AppDatabase.fromBackupFile(File('${directory.path}/local.sqlite'));
    final snapshot = File('${directory.path}/snapshot.sqlite');
    final timestamp = DateTime.utc(2025);

    try {
      await source.into(source.savedItems).insert(
            _item(id: 'shared', title: 'from backup', createdAt: timestamp),
          );
      await source.exportToFile(snapshot);

      await local.into(local.savedItems).insert(
            _item(id: 'shared', title: 'older local copy', createdAt: timestamp),
          );
      await local.into(local.savedItems).insert(
            _item(id: 'local-only', title: 'keep this item', createdAt: timestamp),
          );

      final restoredCount = await local.restoreFromFile(snapshot);
      final items = await local.select(local.savedItems).get();
      final sharedItem = items.singleWhere((item) => item.id == 'shared');

      expect(restoredCount, 1);
      expect(items, hasLength(2));
      expect(sharedItem.title, 'from backup');
      expect(items.any((item) => item.id == 'local-only'), isTrue);
    } finally {
      await source.close();
      await local.close();
      await directory.delete(recursive: true);
    }
  });
}

SavedItemsCompanion _item({
  required String id,
  required String title,
  required DateTime createdAt,
}) {
  return SavedItemsCompanion(
    id: Value(id),
    userId: const Value('guest_user'),
    contentType: const Value('note'),
    rawContent: Value(title),
    title: Value(title),
    summary: const Value(''),
    autoTags: const Value('[]'),
    mediaUrl: const Value(null),
    isSynced: const Value(false),
    isPendingAi: const Value(false),
    createdAt: Value(createdAt),
    updatedAt: Value(createdAt),
  );
}
