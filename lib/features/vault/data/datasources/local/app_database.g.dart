// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SavedItemsTable extends SavedItems
    with TableInfo<$SavedItemsTable, SavedItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentTypeMeta =
      const VerificationMeta('contentType');
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
      'content_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rawContentMeta =
      const VerificationMeta('rawContent');
  @override
  late final GeneratedColumn<String> rawContent = GeneratedColumn<String>(
      'raw_content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _autoTagsMeta =
      const VerificationMeta('autoTags');
  @override
  late final GeneratedColumn<String> autoTags = GeneratedColumn<String>(
      'auto_tags', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _mediaUrlMeta =
      const VerificationMeta('mediaUrl');
  @override
  late final GeneratedColumn<String> mediaUrl = GeneratedColumn<String>(
      'media_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isPendingAiMeta =
      const VerificationMeta('isPendingAi');
  @override
  late final GeneratedColumn<bool> isPendingAi = GeneratedColumn<bool>(
      'is_pending_ai', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_pending_ai" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        contentType,
        rawContent,
        title,
        summary,
        autoTags,
        mediaUrl,
        isSynced,
        isPendingAi,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_items';
  @override
  VerificationContext validateIntegrity(Insertable<SavedItemData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('content_type')) {
      context.handle(
          _contentTypeMeta,
          contentType.isAcceptableOrUnknown(
              data['content_type']!, _contentTypeMeta));
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('raw_content')) {
      context.handle(
          _rawContentMeta,
          rawContent.isAcceptableOrUnknown(
              data['raw_content']!, _rawContentMeta));
    } else if (isInserting) {
      context.missing(_rawContentMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('auto_tags')) {
      context.handle(_autoTagsMeta,
          autoTags.isAcceptableOrUnknown(data['auto_tags']!, _autoTagsMeta));
    }
    if (data.containsKey('media_url')) {
      context.handle(_mediaUrlMeta,
          mediaUrl.isAcceptableOrUnknown(data['media_url']!, _mediaUrlMeta));
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    if (data.containsKey('is_pending_ai')) {
      context.handle(
          _isPendingAiMeta,
          isPendingAi.isAcceptableOrUnknown(
              data['is_pending_ai']!, _isPendingAiMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedItemData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      contentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content_type'])!,
      rawContent: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_content'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title']),
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary']),
      autoTags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}auto_tags']),
      mediaUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_url']),
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
      isPendingAi: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pending_ai'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SavedItemsTable createAlias(String alias) {
    return $SavedItemsTable(attachedDatabase, alias);
  }
}

class SavedItemData extends DataClass implements Insertable<SavedItemData> {
  final String id;
  final String userId;
  final String contentType;
  final String rawContent;
  final String? title;
  final String? summary;
  final String? autoTags;
  final String? mediaUrl;
  final bool isSynced;
  final bool isPendingAi;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavedItemData(
      {required this.id,
      required this.userId,
      required this.contentType,
      required this.rawContent,
      this.title,
      this.summary,
      this.autoTags,
      this.mediaUrl,
      required this.isSynced,
      required this.isPendingAi,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['content_type'] = Variable<String>(contentType);
    map['raw_content'] = Variable<String>(rawContent);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || autoTags != null) {
      map['auto_tags'] = Variable<String>(autoTags);
    }
    if (!nullToAbsent || mediaUrl != null) {
      map['media_url'] = Variable<String>(mediaUrl);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    map['is_pending_ai'] = Variable<bool>(isPendingAi);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedItemsCompanion toCompanion(bool nullToAbsent) {
    return SavedItemsCompanion(
      id: Value(id),
      userId: Value(userId),
      contentType: Value(contentType),
      rawContent: Value(rawContent),
      title:
          title == null && nullToAbsent ? const Value.absent() : Value(title),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      autoTags: autoTags == null && nullToAbsent
          ? const Value.absent()
          : Value(autoTags),
      mediaUrl: mediaUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaUrl),
      isSynced: Value(isSynced),
      isPendingAi: Value(isPendingAi),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedItemData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedItemData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      contentType: serializer.fromJson<String>(json['contentType']),
      rawContent: serializer.fromJson<String>(json['rawContent']),
      title: serializer.fromJson<String?>(json['title']),
      summary: serializer.fromJson<String?>(json['summary']),
      autoTags: serializer.fromJson<String?>(json['autoTags']),
      mediaUrl: serializer.fromJson<String?>(json['mediaUrl']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      isPendingAi: serializer.fromJson<bool>(json['isPendingAi']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'contentType': serializer.toJson<String>(contentType),
      'rawContent': serializer.toJson<String>(rawContent),
      'title': serializer.toJson<String?>(title),
      'summary': serializer.toJson<String?>(summary),
      'autoTags': serializer.toJson<String?>(autoTags),
      'mediaUrl': serializer.toJson<String?>(mediaUrl),
      'isSynced': serializer.toJson<bool>(isSynced),
      'isPendingAi': serializer.toJson<bool>(isPendingAi),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedItemData copyWith(
          {String? id,
          String? userId,
          String? contentType,
          String? rawContent,
          Value<String?> title = const Value.absent(),
          Value<String?> summary = const Value.absent(),
          Value<String?> autoTags = const Value.absent(),
          Value<String?> mediaUrl = const Value.absent(),
          bool? isSynced,
          bool? isPendingAi,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SavedItemData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        contentType: contentType ?? this.contentType,
        rawContent: rawContent ?? this.rawContent,
        title: title.present ? title.value : this.title,
        summary: summary.present ? summary.value : this.summary,
        autoTags: autoTags.present ? autoTags.value : this.autoTags,
        mediaUrl: mediaUrl.present ? mediaUrl.value : this.mediaUrl,
        isSynced: isSynced ?? this.isSynced,
        isPendingAi: isPendingAi ?? this.isPendingAi,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SavedItemData copyWithCompanion(SavedItemsCompanion data) {
    return SavedItemData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      contentType:
          data.contentType.present ? data.contentType.value : this.contentType,
      rawContent:
          data.rawContent.present ? data.rawContent.value : this.rawContent,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      autoTags: data.autoTags.present ? data.autoTags.value : this.autoTags,
      mediaUrl: data.mediaUrl.present ? data.mediaUrl.value : this.mediaUrl,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      isPendingAi:
          data.isPendingAi.present ? data.isPendingAi.value : this.isPendingAi,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedItemData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('contentType: $contentType, ')
          ..write('rawContent: $rawContent, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('autoTags: $autoTags, ')
          ..write('mediaUrl: $mediaUrl, ')
          ..write('isSynced: $isSynced, ')
          ..write('isPendingAi: $isPendingAi, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, contentType, rawContent, title,
      summary, autoTags, mediaUrl, isSynced, isPendingAi, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedItemData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.contentType == this.contentType &&
          other.rawContent == this.rawContent &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.autoTags == this.autoTags &&
          other.mediaUrl == this.mediaUrl &&
          other.isSynced == this.isSynced &&
          other.isPendingAi == this.isPendingAi &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavedItemsCompanion extends UpdateCompanion<SavedItemData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> contentType;
  final Value<String> rawContent;
  final Value<String?> title;
  final Value<String?> summary;
  final Value<String?> autoTags;
  final Value<String?> mediaUrl;
  final Value<bool> isSynced;
  final Value<bool> isPendingAi;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SavedItemsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.contentType = const Value.absent(),
    this.rawContent = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.autoTags = const Value.absent(),
    this.mediaUrl = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.isPendingAi = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedItemsCompanion.insert({
    required String id,
    required String userId,
    required String contentType,
    required String rawContent,
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.autoTags = const Value.absent(),
    this.mediaUrl = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.isPendingAi = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        contentType = Value(contentType),
        rawContent = Value(rawContent),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SavedItemData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? contentType,
    Expression<String>? rawContent,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? autoTags,
    Expression<String>? mediaUrl,
    Expression<bool>? isSynced,
    Expression<bool>? isPendingAi,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (contentType != null) 'content_type': contentType,
      if (rawContent != null) 'raw_content': rawContent,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (autoTags != null) 'auto_tags': autoTags,
      if (mediaUrl != null) 'media_url': mediaUrl,
      if (isSynced != null) 'is_synced': isSynced,
      if (isPendingAi != null) 'is_pending_ai': isPendingAi,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? contentType,
      Value<String>? rawContent,
      Value<String?>? title,
      Value<String?>? summary,
      Value<String?>? autoTags,
      Value<String?>? mediaUrl,
      Value<bool>? isSynced,
      Value<bool>? isPendingAi,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SavedItemsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      contentType: contentType ?? this.contentType,
      rawContent: rawContent ?? this.rawContent,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      autoTags: autoTags ?? this.autoTags,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isSynced: isSynced ?? this.isSynced,
      isPendingAi: isPendingAi ?? this.isPendingAi,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (rawContent.present) {
      map['raw_content'] = Variable<String>(rawContent.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (autoTags.present) {
      map['auto_tags'] = Variable<String>(autoTags.value);
    }
    if (mediaUrl.present) {
      map['media_url'] = Variable<String>(mediaUrl.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (isPendingAi.present) {
      map['is_pending_ai'] = Variable<bool>(isPendingAi.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedItemsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('contentType: $contentType, ')
          ..write('rawContent: $rawContent, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('autoTags: $autoTags, ')
          ..write('mediaUrl: $mediaUrl, ')
          ..write('isSynced: $isSynced, ')
          ..write('isPendingAi: $isPendingAi, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedItemsTable savedItems = $SavedItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [savedItems];
}

typedef $$SavedItemsTableCreateCompanionBuilder = SavedItemsCompanion Function({
  required String id,
  required String userId,
  required String contentType,
  required String rawContent,
  Value<String?> title,
  Value<String?> summary,
  Value<String?> autoTags,
  Value<String?> mediaUrl,
  Value<bool> isSynced,
  Value<bool> isPendingAi,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SavedItemsTableUpdateCompanionBuilder = SavedItemsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> contentType,
  Value<String> rawContent,
  Value<String?> title,
  Value<String?> summary,
  Value<String?> autoTags,
  Value<String?> mediaUrl,
  Value<bool> isSynced,
  Value<bool> isPendingAi,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SavedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedItemsTable> {
  $$SavedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentType => $composableBuilder(
      column: $table.contentType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawContent => $composableBuilder(
      column: $table.rawContent, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get autoTags => $composableBuilder(
      column: $table.autoTags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaUrl => $composableBuilder(
      column: $table.mediaUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPendingAi => $composableBuilder(
      column: $table.isPendingAi, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SavedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedItemsTable> {
  $$SavedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentType => $composableBuilder(
      column: $table.contentType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawContent => $composableBuilder(
      column: $table.rawContent, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get autoTags => $composableBuilder(
      column: $table.autoTags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaUrl => $composableBuilder(
      column: $table.mediaUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPendingAi => $composableBuilder(
      column: $table.isPendingAi, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedItemsTable> {
  $$SavedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
      column: $table.contentType, builder: (column) => column);

  GeneratedColumn<String> get rawContent => $composableBuilder(
      column: $table.rawContent, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get autoTags =>
      $composableBuilder(column: $table.autoTags, builder: (column) => column);

  GeneratedColumn<String> get mediaUrl =>
      $composableBuilder(column: $table.mediaUrl, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<bool> get isPendingAi => $composableBuilder(
      column: $table.isPendingAi, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavedItemsTable,
    SavedItemData,
    $$SavedItemsTableFilterComposer,
    $$SavedItemsTableOrderingComposer,
    $$SavedItemsTableAnnotationComposer,
    $$SavedItemsTableCreateCompanionBuilder,
    $$SavedItemsTableUpdateCompanionBuilder,
    (
      SavedItemData,
      BaseReferences<_$AppDatabase, $SavedItemsTable, SavedItemData>
    ),
    SavedItemData,
    PrefetchHooks Function()> {
  $$SavedItemsTableTableManager(_$AppDatabase db, $SavedItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> contentType = const Value.absent(),
            Value<String> rawContent = const Value.absent(),
            Value<String?> title = const Value.absent(),
            Value<String?> summary = const Value.absent(),
            Value<String?> autoTags = const Value.absent(),
            Value<String?> mediaUrl = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<bool> isPendingAi = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedItemsCompanion(
            id: id,
            userId: userId,
            contentType: contentType,
            rawContent: rawContent,
            title: title,
            summary: summary,
            autoTags: autoTags,
            mediaUrl: mediaUrl,
            isSynced: isSynced,
            isPendingAi: isPendingAi,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String contentType,
            required String rawContent,
            Value<String?> title = const Value.absent(),
            Value<String?> summary = const Value.absent(),
            Value<String?> autoTags = const Value.absent(),
            Value<String?> mediaUrl = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<bool> isPendingAi = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedItemsCompanion.insert(
            id: id,
            userId: userId,
            contentType: contentType,
            rawContent: rawContent,
            title: title,
            summary: summary,
            autoTags: autoTags,
            mediaUrl: mediaUrl,
            isSynced: isSynced,
            isPendingAi: isPendingAi,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SavedItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SavedItemsTable,
    SavedItemData,
    $$SavedItemsTableFilterComposer,
    $$SavedItemsTableOrderingComposer,
    $$SavedItemsTableAnnotationComposer,
    $$SavedItemsTableCreateCompanionBuilder,
    $$SavedItemsTableUpdateCompanionBuilder,
    (
      SavedItemData,
      BaseReferences<_$AppDatabase, $SavedItemsTable, SavedItemData>
    ),
    SavedItemData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedItemsTableTableManager get savedItems =>
      $$SavedItemsTableTableManager(_db, _db.savedItems);
}
