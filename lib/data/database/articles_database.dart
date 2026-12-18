import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/app_constants.dart';

class ArticlesDatabase {
  ArticlesDatabase._();

  static final ArticlesDatabase instance = ArticlesDatabase._();

  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    final path = p.join(directory, AppConstants.databaseName);
    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Нова установка: одразу створюється схема версії 2.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbSchema.table} (
        ${DbSchema.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbSchema.colRemoteId} INTEGER,
        ${DbSchema.colTitle} TEXT NOT NULL,
        ${DbSchema.colContent} TEXT NOT NULL,
        ${DbSchema.colAuthor} TEXT NOT NULL,
        ${DbSchema.colPublishedAt} TEXT NOT NULL,
        ${DbSchema.colIsSynced} INTEGER NOT NULL
          DEFAULT ${DbSchema.unsyncedFlag},
        ${DbSchema.colLastSyncAt} TEXT
      )
    ''');
    await _createIndexes(db);
  }

  /// Міграція 1 -> 2: sync-поля та індекси.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE ${DbSchema.table} '
        'ADD COLUMN ${DbSchema.colRemoteId} INTEGER',
      );
      await db.execute(
        'ALTER TABLE ${DbSchema.table} '
        'ADD COLUMN ${DbSchema.colLastSyncAt} TEXT',
      );
      await _createIndexes(db);
    }
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX ${DbSchema.indexPublishedAt} '
      'ON ${DbSchema.table}(${DbSchema.colPublishedAt})',
    );
    await db.execute(
      'CREATE INDEX ${DbSchema.indexIsSynced} '
      'ON ${DbSchema.table}(${DbSchema.colIsSynced})',
    );
    await db.execute(
      'CREATE INDEX ${DbSchema.indexRemoteId} '
      'ON ${DbSchema.table}(${DbSchema.colRemoteId})',
    );
  }
}
