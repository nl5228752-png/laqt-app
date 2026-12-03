// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $SavedItemsTable get savedItems => $SavedItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [savedItems];
}

class $SavedItemsTable extends SavedItems with TableInfo<$SavedItemsTable, SavedItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedItemsTable(this.attachedDatabase, [this._alias]);

  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);

  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);

  static const VerificationMeta _contentTypeMeta = const VerificationMeta('contentType');
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
      'content_type', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);

  static const VerificationMeta _rawContentMeta = const VerificationMeta('rawContent');
  late final GeneratedColumn<String> rawContent = GeneratedColumn<String>(
      'raw_content', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);

  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);

  static const VerificationMeta _summaryMeta = const VerificationMeta('summary');
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);

  static const VerificationMeta _autoTagsMeta = const VerificationMeta('autoTags');
  late final GeneratedColumn<String> autoTags = GeneratedColumn<String>(
      'auto_tags', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);

  static const VerificationMeta _mediaUrlMeta = const VerificationMeta('mediaUrl');
  late final GeneratedColumn<String> mediaUrl = GeneratedColumn<String>(
      'media_url', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);

  static const VerificationMeta _isSyncedMeta = const VerificationMeta('isSynced');
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultEngine: const Constant(false));

  static const VerificationMeta _isPendingAiMeta = const VerificationMeta('isPendingAi');
  late final GeneratedColumn<bool> isPendingAi = GeneratedColumn<bool>(
      'is_pending_ai', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_pending_ai" IN (0, 1))'),
      defaultEngine: const Constant(true));

  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: true);

  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: true);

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
  String get actualTableName => 'saved_items';

  @override
  VerificationContext validateInsert(SavedItemsCompanion data, {bool isInserting = false}) {
    final context = VerificationContext();
    if (data.id.present) {
      context.handle(_idMeta, id.isAcceptableValue(data.id.value, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.userId.present) {
      context.handle(_userIdMeta, userId.isAcceptableValue(data.userId.value, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.contentType.present) {
      context.handle(_contentTypeMeta, contentType.isAcceptableValue(data.contentType.value, _contentTypeMeta));
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.rawContent.present) {
      context.handle(_rawContentMeta, rawContent.isAcceptableValue(data.rawContent.value, _rawContentMeta));
    } else if (isInserting) {
      context.missing(_rawContentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};

  @override
  SavedItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final func = rowWithPrefix(tablePrefix);
    return SavedItemData(
      id: func(data, 'id')!,
      userId: func(data, 'user_id')!,
      contentType: func(data, 'content_type')!,
      rawContent: func(data, 'raw_content')!,
      title: func(data, 'title'),
      summary: func(data, 'summary'),
      autoTags: func(data, 'auto_tags'),
      mediaUrl: func(data, 'media_url'),
      isSynced: func(data, 'is_synced')!,
      isPendingAi: func(data, 'is_pending_ai')!,
      createdAt: func(data, 'created_at')!,
      updatedAt: func(data, 'updated_at')!,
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

  const SavedItemData({
    required this.id,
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
    required this.updatedAt,
  });

  @override
  Map<String, Expression> toColumns(bool nullToEmpty) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['content_type'] = Variable<String>(contentType);
    map['raw_content'] = Variable<String>(rawContent);
    if (title != null) map['title'] = Variable<String>(title!);
    if (summary != null) map['summary'] = Variable<String>(summary!);
    if (autoTags != null) map['auto_tags'] = Variable<String>(autoTags!);
    if (mediaUrl != null) map['media_url'] = Variable<String>(mediaUrl!);
    map['is_synced'] = Variable<bool>(isSynced);
    map['is_pending_ai'] = Variable<bool>(isPendingAi);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedItemsCompanion toCompanion(bool nullToEmpty) {
    return SavedItemsCompanion(
      id: Value(id),
      userId: Value(userId),
      contentType: Value(contentType),
      rawContent: Value(rawContent),
      title: title == null && nullToEmpty ? const Value.absent() : Value(title),
      summary: summary == null && nullToEmpty ? const Value.absent() : Value(summary),
      autoTags: autoTags == null && nullToEmpty ? const Value.absent() : Value(autoTags),
      mediaUrl: mediaUrl == null && nullToEmpty ? const Value.absent() : Value(mediaUrl),
      isSynced: Value(isSynced),
      isPendingAi: Value(isPendingAi),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedItemData.fromJson(Map<String, dynamic> json) {
    return SavedItemData(
      id: json['id'] as String,
      userId: json['userId'] as String,
      contentType: json['contentType'] as String,
      rawContent: json['rawContent'] as String,
      title: json['title'] as String?,
      summary: json['summary'] as String?,
      autoTags: json['autoTags'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      isSynced: json['isSynced'] as bool,
      isPendingAi: json['isPendingAi'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'contentType': contentType,
      'rawContent': rawContent,
      'title': title,
      'summary': summary,
      'autoTags': autoTags,
      'mediaUrl': mediaUrl,
      'isSynced': isSynced,
      'isPendingAi': isPendingAi,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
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
  });

  @override
  Map<String, Expression> toColumns(bool nullToEmpty) {
    final map = <String, Expression>{};
    if (id.present) map['id'] = Variable<String>(id.value);
    if (userId.present) map['user_id'] = Variable<String>(userId.value);
    if (contentType.present) map['content_type'] = Variable<String>(contentType.value);
    if (rawContent.present) map['raw_content'] = Variable<String>(rawContent.value);
    if (title.present) map['title'] = Variable<String>(title.value);
    if (summary.present) map['summary'] = Variable<String>(summary.value);
    if (autoTags.present) map['auto_tags'] = Variable<String>(autoTags.value);
    if (mediaUrl.present) map['media_url'] = Variable<String>(mediaUrl.value);
    if (isSynced.present) map['is_synced'] = Variable<bool>(isSynced.value);
    if (isPendingAi.present) map['is_pending_ai'] = Variable<bool>(isPendingAi.value);
    if (createdAt.present) map['created_at'] = Variable<DateTime>(createdAt.value);
    if (updatedAt.present) map['updated_at'] = Variable<DateTime>(updatedAt.value);
    return map;
  }
}
