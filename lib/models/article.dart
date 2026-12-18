import '../core/app_constants.dart';

class Article {
  const Article({
    this.id,
    this.remoteId,
    required this.title,
    required this.content,
    required this.author,
    required this.publishedAt,
    this.isSynced = false,
    this.lastSyncAt,
  });

  /// Локальний ключ у SQLite.
  final int? id;

  /// Ідентифікатор на сервері (null, поки стаття не існує на сервері).
  final int? remoteId;
  final String title;
  final String content;
  final String author;
  final DateTime publishedAt;
  final bool isSynced;
  final DateTime? lastSyncAt;

  Article copyWith({
    int? id,
    int? remoteId,
    String? title,
    String? content,
    String? author,
    DateTime? publishedAt,
    bool? isSynced,
    DateTime? lastSyncAt,
  }) {
    return Article(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      publishedAt: publishedAt ?? this.publishedAt,
      isSynced: isSynced ?? this.isSynced,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  factory Article.fromMap(Map<String, Object?> map) {
    final lastSync = map[DbSchema.colLastSyncAt] as String?;
    return Article(
      id: map[DbSchema.colId] as int?,
      remoteId: map[DbSchema.colRemoteId] as int?,
      title: map[DbSchema.colTitle] as String,
      content: map[DbSchema.colContent] as String,
      author: map[DbSchema.colAuthor] as String,
      publishedAt: DateTime.parse(map[DbSchema.colPublishedAt] as String),
      isSynced: map[DbSchema.colIsSynced] == DbSchema.syncedFlag,
      lastSyncAt: lastSync == null ? null : DateTime.parse(lastSync),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) DbSchema.colId: id,
      DbSchema.colRemoteId: remoteId,
      DbSchema.colTitle: title,
      DbSchema.colContent: content,
      DbSchema.colAuthor: author,
      DbSchema.colPublishedAt: publishedAt.toIso8601String(),
      DbSchema.colIsSynced:
          isSynced ? DbSchema.syncedFlag : DbSchema.unsyncedFlag,
      DbSchema.colLastSyncAt: lastSyncAt?.toIso8601String(),
    };
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      remoteId: json[JsonKeys.id] as int?,
      title: json[JsonKeys.title] as String,
      content: json[JsonKeys.content] as String,
      author: json[JsonKeys.author] as String,
      publishedAt: DateTime.parse(json[JsonKeys.publishedAt] as String),
      isSynced: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      JsonKeys.id: remoteId,
      JsonKeys.title: title,
      JsonKeys.content: content,
      JsonKeys.author: author,
      JsonKeys.publishedAt: publishedAt.toIso8601String(),
    };
  }
}
