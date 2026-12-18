class AppConstants {
  AppConstants._();

  static const String apiUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const Duration requestTimeout = Duration(seconds: 10);
  static const String contentTypeHeader = 'Content-Type';
  static const String jsonContentType = 'application/json; charset=UTF-8';
  static const int statusOk = 200;
  static const int statusCreated = 201;

  static const String databaseName = 'articles.db';
  static const int databaseVersion = 2;

  static const String cacheFolder = 'cache';
  static const String cacheExtension = '.json';
  static const String articlesCacheKey = 'articles';
  static const Duration cacheTtl = Duration(hours: 24);

  static const int bytesInKb = 1024;
  static const int bytesInMb = 1024 * 1024;
}

class DbSchema {
  DbSchema._();

  static const String table = 'articles';

  static const String colId = 'id';
  static const String colRemoteId = 'remoteId';
  static const String colTitle = 'title';
  static const String colContent = 'content';
  static const String colAuthor = 'author';
  static const String colPublishedAt = 'publishedAt';
  static const String colIsSynced = 'isSynced';
  static const String colLastSyncAt = 'lastSyncAt';

  static const String indexPublishedAt = 'idx_articles_published_at';
  static const String indexIsSynced = 'idx_articles_is_synced';
  static const String indexRemoteId = 'idx_articles_remote_id';

  static const int syncedFlag = 1;
  static const int unsyncedFlag = 0;
}

class JsonKeys {
  JsonKeys._();

  // Формат API (JSONPlaceholder)
  static const String postId = 'id';
  static const String postTitle = 'title';
  static const String postBody = 'body';
  static const String postUserId = 'userId';

  // Формат статті (кеш та відправка на сервер)
  static const String id = 'id';
  static const String title = 'title';
  static const String content = 'content';
  static const String author = 'author';
  static const String publishedAt = 'publishedAt';

  // Обгортка кешу
  static const String articles = 'articles';
  static const String data = 'data';
  static const String cachedAt = 'cachedAt';
}
