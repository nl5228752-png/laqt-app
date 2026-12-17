import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

@DataClassName('SavedItemData')
class SavedItems extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get contentType => text()();
  TextColumn get rawContent => text()();
  TextColumn get title => text().nullable()();
  TextColumn get summary => text().nullable()();
  TextColumn get autoTags => text().nullable()();
  TextColumn get mediaUrl => text().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  BoolColumn get isPendingAi => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SavedItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.fromBackupFile(File file) : super(NativeDatabase(file));

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'unified_vault_db');
  }

  Stream<List<SavedItemData>> watchAllItems(String userId) {
    return (select(savedItems)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<List<SavedItemData>> getUnsyncedItems(String userId) {
    return (select(savedItems)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isSynced.equals(false)))
        .get();
  }

  Future<void> insertOrUpdateItem(SavedItemsCompanion item) async {
    await into(savedItems).insertOnConflictUpdate(item);
  }

  Future<void> markAsSynced(String itemId) async {
    await (update(savedItems)..where((tbl) => tbl.id.equals(itemId))).write(
      const SavedItemsCompanion(isSynced: Value(true)),
    );
  }

  Future<void> deleteItem(String itemId) async {
    await (delete(savedItems)..where((tbl) => tbl.id.equals(itemId))).go();
  }

  Future<int> countItems() async {
    final rows = await select(savedItems).get();
    return rows.length;
  }

  Future<void> exportToFile(File file) async {
    final escapedPath = file.path.replaceAll("'", "''");
    await customStatement("VACUUM INTO '$escapedPath'");
  }

  Future<int> restoreFromFile(File file) async {
    final backupDatabase = AppDatabase.fromBackupFile(file);
    try {
      final items = await backupDatabase.select(backupDatabase.savedItems).get();
      await transaction(() async {
        for (final item in items) {
          await into(savedItems).insertOnConflictUpdate(item);
        }
      });
      return items.length;
    } finally {
      await backupDatabase.close();
    }
  }

  Future<List<SavedItemData>> searchLocal(String userId, String query) {
    final lowerQuery = '%${query.toLowerCase()}%';
    return (select(savedItems)
          ..where((tbl) =>
              tbl.userId.equals(userId) &
              (tbl.title.lower().like(lowerQuery) |
                  tbl.summary.lower().like(lowerQuery) |
                  tbl.rawContent.lower().like(lowerQuery) |
                  tbl.autoTags.lower().like(lowerQuery)))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.createdAt, mode: OrderingMode.desc)]))
        .get();
  }
}
