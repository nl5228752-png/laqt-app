class SavedItem {
  final String id;
  final String title;
  final String rawContent;
  final String summary;
  final String contentType; // link, video, image, audio, note
  final List<String> autoTags;
  final DateTime createdAt;
  final bool isSynced;
  final String? mediaUrl;

  const SavedItem({
    required this.id,
    required this.title,
    required this.rawContent,
    required this.summary,
    required this.contentType,
    required this.autoTags,
    required this.createdAt,
    this.isSynced = true,
    this.mediaUrl,
  });

  SavedItem copyWith({
    String? id,
    String? title,
    String? rawContent,
    String? summary,
    String? contentType,
    List<String>? autoTags,
    DateTime? createdAt,
    bool? isSynced,
    String? mediaUrl,
  }) {
    return SavedItem(
      id: id ?? this.id,
      title: title ?? this.title,
      rawContent: rawContent ?? this.rawContent,
      summary: summary ?? this.summary,
      contentType: contentType ?? this.contentType,
      autoTags: autoTags ?? this.autoTags,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      mediaUrl: mediaUrl ?? this.mediaUrl,
    );
  }
}
