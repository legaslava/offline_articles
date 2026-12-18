import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import '../core/app_constants.dart';
import '../data/cache/cache_manager.dart';
import '../data/database/articles_database.dart';
import '../data/remote/articles_api.dart';
import '../models/article.dart';
import '../models/sync_result.dart';

class ArticleRepository {
  ArticleRepository({
    ArticlesDatabase? database,
    CacheManager? cache,
    ArticlesApi? api,
  })  : _database = database ?? ArticlesDatabase.instance,
        _cache = cache ?? CacheManager(),
        _api = api ?? ArticlesApi();

  final ArticlesDatabase _database;
  final CacheManager _cache;
  final ArticlesApi _api;

  // ---------- Локальні дані ----------

  Future<List<Article>> getLocalArticles() async {
    final db = await _database.database;
    final rows = await db.query(
      DbSchema.table,
      orderBy: '${DbSchema.colPublishedAt} DESC',
    );
    return rows.map(Article.fromMap).toList();
  }

  Future<List<Article>> getUnsyncedArticles() async {
    final db = await _database.database;
    final rows = await db.query(
      DbSchema.table,
      where: '${DbSchema.colIsSynced} = ?',
      whereArgs: [DbSchema.unsyncedFlag],
    );
    return rows.map(Article.fromMap).toList();
  }

  /// Список для UI: локальна БД, а якщо вона порожня, то валідний кеш.
  Future<List<Article>> loadArticles() async {
    final local = await getLocalArticles();
    if (local.isNotEmpty) return local;

    final cached = await _cache.get(
      AppConstants.articlesCacheKey,
      maxAge: AppConstants.cacheTtl,
    );
    if (cached == null) return local;

    final articles = (cached[JsonKeys.articles] as List<dynamic>)
        .map((json) => Article.fromJson(json as Map<String, dynamic>))
        .toList();
    await _mergeServerArticles(articles);
    return getLocalArticles();
  }

  Future<int> addLocal(Article article) async {
    final db = await _database.database;
    return db.insert(
      DbSchema.table,
      article.copyWith(isSynced: false).toMap(),
    );
  }

  Future<void> updateLocal(Article article) async {
    final db = await _database.database;
    await db.update(
      DbSchema.table,
      article.copyWith(isSynced: false).toMap(),
      where: '${DbSchema.colId} = ?',
      whereArgs: [article.id],
    );
  }

  Future<void> deleteLocal(int id) async {
    final db = await _database.database;
    await db.delete(
      DbSchema.table,
      where: '${DbSchema.colId} = ?',
      whereArgs: [id],
    );
  }

  // ---------- Синхронізація ----------

  /// 1) завантажити з сервера, 2) злити в БД, 3) відправити локальні зміни.
  Future<SyncResult> sync() async {
    try {
      final serverArticles = await _api.fetchArticles();

      await _cache.set(AppConstants.articlesCacheKey, {
        JsonKeys.articles:
            serverArticles.map((article) => article.toJson()).toList(),
      });

      final merge = await _mergeServerArticles(serverArticles);
      final uploaded = await _uploadUnsynced();

      return SyncResult(
        downloaded: merge.downloaded,
        uploaded: uploaded,
        conflicts: merge.conflicts,
      );
    } catch (error) {
      if (_isOffline(error)) return const SyncResult.offline();
      rethrow;
    }
  }

  /// Злиття в одній транзакції (все або нічого).
  ///
  /// Політика конфліктів: якщо стаття змінена локально (isSynced = 0), то
  /// локальна версія виграє і буде відправлена на сервер. Інакше статтю
  /// оновлюємо даними з сервера.
  Future<({int downloaded, int conflicts})> _mergeServerArticles(
    List<Article> serverArticles,
  ) async {
    final db = await _database.database;
    final nowIso = DateTime.now().toIso8601String();
    var downloaded = 0;
    var conflicts = 0;

    await db.transaction((txn) async {
      // Один запит замість SELECT на кожну статтю.
      final existingRows = await txn.query(
        DbSchema.table,
        columns: [
          DbSchema.colId,
          DbSchema.colRemoteId,
          DbSchema.colIsSynced,
        ],
        where: '${DbSchema.colRemoteId} IS NOT NULL',
      );
      final existingByRemoteId = {
        for (final row in existingRows) row[DbSchema.colRemoteId] as int: row,
      };

      final batch = txn.batch();
      for (final server in serverArticles) {
        final existing = existingByRemoteId[server.remoteId];

        if (existing == null) {
          batch.insert(
            DbSchema.table,
            server.copyWith(lastSyncAt: DateTime.now()).toMap(),
          );
          downloaded++;
        } else if (existing[DbSchema.colIsSynced] == DbSchema.unsyncedFlag) {
          conflicts++;
        } else {
          batch.update(
            DbSchema.table,
            {
              DbSchema.colTitle: server.title,
              DbSchema.colContent: server.content,
              DbSchema.colAuthor: server.author,
              DbSchema.colIsSynced: DbSchema.syncedFlag,
              DbSchema.colLastSyncAt: nowIso,
            },
            where: '${DbSchema.colId} = ?',
            whereArgs: [existing[DbSchema.colId]],
          );
        }
      }
      await batch.commit(noResult: true);
    });

    return (downloaded: downloaded, conflicts: conflicts);
  }

  /// Кожну успішно відправлену статтю одразу позначаємо як synced.
  Future<int> _uploadUnsynced() async {
    final db = await _database.database;
    final unsynced = await getUnsyncedArticles();
    var uploaded = 0;

    for (final article in unsynced) {
      await _api.uploadArticle(article);
      await db.update(
        DbSchema.table,
        {
          DbSchema.colIsSynced: DbSchema.syncedFlag,
          DbSchema.colLastSyncAt: DateTime.now().toIso8601String(),
        },
        where: '${DbSchema.colId} = ?',
        whereArgs: [article.id],
      );
      uploaded++;
    }
    return uploaded;
  }

  bool _isOffline(Object error) =>
      error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException;

  // ---------- Кеш ----------

  Future<int> getCacheSize() => _cache.getCacheSize();

  Future<void> clearExpiredCache() => _cache.clearExpired(AppConstants.cacheTtl);

  Future<void> clearCache() => _cache.clear();
}
