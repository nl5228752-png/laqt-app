import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import '../datasources/local/app_database.dart';

class SavedItemModel {
  final String id;
  final String userId;
  final String contentType;
  final String rawContent;
  final String? title;
  final String? summary;
  final List<String> autoTags;
  final String? mediaUrl;
  final bool isSynced;
  final bool isPendingAi;
  final DateTime createdAt;
  final DateTime updatedAt;

  SavedItemModel({
    required this.id,
    required this.userId,
    required this.contentType,
    required this.rawContent,
    this.title,
    this.summary,
    this.autoTags = const [],
    this.mediaUrl,
    this.isSynced = false,
    this.isPendingAi = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SavedItemModel.fromSupabaseJson(Map<String, dynamic> json) {
    List<String> tags = [];
    if (json['auto_tags'] != null) {
      if (json['auto_tags'] is List) {
        tags = List<String>.from(json['auto_tags']);
      }
    }

    return SavedItemModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      contentType: json['content_type'] as String,
      rawContent: json['raw_content'] as String,
      title: json['title'] as String?,
      summary: json['summary'] as String?,
      autoTags: tags,
      mediaUrl: json['media_url'] as String?,
      isSynced: true,
      isPendingAi: (json['summary'] == null || (json['summary'] as String).isEmpty),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'user_id': userId,
      'content_type': contentType,
      'raw_content': rawContent,
      'title': title,
      'summary': summary,
      'auto_tags': autoTags,
      'media_url': mediaUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory SavedItemModel.fromDrift(SavedItemData data) {
    List<String> tags = [];
    if (data.autoTags != null && data.autoTags!.isNotEmpty) {
      try {
        tags = List<String>.from(jsonDecode(data.autoTags!));
      } catch (_) {
        tags = data.autoTags!.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
    }

    return SavedItemModel(
      id: data.id,
      userId: data.userId,
      contentType: data.contentType,
      rawContent: data.rawContent,
      title: data.title,
      summary: data.summary,
      autoTags: tags,
      mediaUrl: data.mediaUrl,
      isSynced: data.isSynced,
      isPendingAi: data.isPendingAi,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  SavedItemsCompanion toDriftCompanion() {
    return SavedItemsCompanion(
      id: drift.Value(id),
      userId: drift.Value(userId),
      contentType: drift.Value(contentType),
      rawContent: drift.Value(rawContent),
      title: drift.Value(title),
      summary: drift.Value(summary),
      autoTags: drift.Value(jsonEncode(autoTags)),
      mediaUrl: drift.Value(mediaUrl),
      isSynced: drift.Value(isSynced),
      isPendingAi: drift.Value(isPendingAi),
      createdAt: drift.Value(createdAt),
      updatedAt: drift.Value(updatedAt),
    );
  }
}
