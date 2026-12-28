import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../models/file_record.dart';

/// SQLite index of the files RatPDF has created.
class FileDatabase {
  static const _table = AppConstants.filesTable;

  Future<Database>? _database;

  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async => openDatabase(
        p.join(await getDatabasesPath(), AppConstants.databaseName),
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              path TEXT NOT NULL,
              size INTEGER NOT NULL DEFAULT 0,
              type TEXT NOT NULL,
              category TEXT,
              created_at TEXT NOT NULL,
              updated_at TEXT
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_files_created ON $_table(created_at)',
          );
        },
      );

  Future<List<FileRecord>> all() async {
    final rows = await (await _db).query(_table, orderBy: 'created_at DESC');
    return rows.map(FileRecord.fromMap).toList();
  }

  Future<void> save(FileRecord record) async => (await _db).insert(
        _table,
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> delete(String id) async =>
      (await _db).delete(_table, where: 'id = ?', whereArgs: [id]);
}
