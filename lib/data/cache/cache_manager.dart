import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/app_constants.dart';

class CacheManager {
  Future<Directory> _cacheDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(base.path, AppConstants.cacheFolder));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<File> _cacheFile(String key) async {
    final directory = await _cacheDirectory();
    return File(p.join(directory.path, '$key${AppConstants.cacheExtension}'));
  }

  /// Зберегти JSON у файл разом із часом кешування.
  Future<void> set(String key, Map<String, dynamic> data) async {
    final file = await _cacheFile(key);
    final cacheData = {
      JsonKeys.data: data,
      JsonKeys.cachedAt: DateTime.now().toIso8601String(),
    };
    await file.writeAsString(json.encode(cacheData));
  }

  /// Прочитати з кешу. Якщо запис старший за [maxAge] (TTL), він видаляється.
  Future<Map<String, dynamic>?> get(String key, {Duration? maxAge}) async {
    try {
      final file = await _cacheFile(key);
      if (!await file.exists()) return null;

      final cacheData =
          json.decode(await file.readAsString()) as Map<String, dynamic>;

      if (maxAge != null) {
        final cachedAt = DateTime.parse(cacheData[JsonKeys.cachedAt] as String);
        if (DateTime.now().difference(cachedAt) > maxAge) {
          await file.delete();
          return null;
        }
      }
      return cacheData[JsonKeys.data] as Map<String, dynamic>;
    } on FormatException {
      // Пошкоджений файл кешу вважаємо відсутнім.
      return null;
    }
  }

  Future<void> clear() async {
    final directory = await _cacheDirectory();
    await directory.delete(recursive: true);
  }

  /// Видалити файли, які старші за [maxAge].
  Future<void> clearExpired(Duration maxAge) async {
    final directory = await _cacheDirectory();
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      final modified = await entity.lastModified();
      if (DateTime.now().difference(modified) > maxAge) {
        await entity.delete();
      }
    }
  }

  Future<int> getCacheSize() async {
    final directory = await _cacheDirectory();
    var totalSize = 0;
    await for (final entity in directory.list()) {
      if (entity is File) totalSize += await entity.length();
    }
    return totalSize;
  }
}
