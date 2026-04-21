import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../constants/app_constants.dart';
import '../../data/models/file_model.dart';

/// SQLite database service for tracking all processed files
class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  DatabaseService._();

  Database? _database;

  /// Returns the database instance, initializing if needed
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.filesTable} (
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

    // Index for fast search
    await db.execute('''
      CREATE INDEX idx_files_name ON ${AppConstants.filesTable}(name)
    ''');
    await db.execute('''
      CREATE INDEX idx_files_type ON ${AppConstants.filesTable}(type)
    ''');
    await db.execute('''
      CREATE INDEX idx_files_created ON ${AppConstants.filesTable}(created_at)
    ''');
  }

  /// Handle database migrations
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations will go here
  }

  // ───── CRUD Operations ─────

  /// Insert a new file record
  Future<void> insertFile(FileModel file) async {
    final db = await database;
    await db.insert(
      AppConstants.filesTable,
      file.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all files, optionally filtered by type
  Future<List<FileModel>> getFiles({
    String? type,
    String? orderBy,
    bool descending = true,
  }) async {
    final db = await database;
    final orderColumn = orderBy ?? 'created_at';
    final orderDir = descending ? 'DESC' : 'ASC';

    List<Map<String, dynamic>> maps;

    if (type != null) {
      maps = await db.query(
        AppConstants.filesTable,
        where: 'type = ?',
        whereArgs: [type],
        orderBy: '$orderColumn $orderDir',
      );
    } else {
      maps = await db.query(
        AppConstants.filesTable,
        orderBy: '$orderColumn $orderDir',
      );
    }

    return maps.map((m) => FileModel.fromMap(m)).toList();
  }

  /// Get recent files (last N)
  Future<List<FileModel>> getRecentFiles({int limit = 10}) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.filesTable,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return maps.map((m) => FileModel.fromMap(m)).toList();
  }

  /// Get a file by ID
  Future<FileModel?> getFileById(String id) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.filesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return FileModel.fromMap(maps.first);
  }

  /// Search files by name
  Future<List<FileModel>> searchFiles(String query) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.filesTable,
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => FileModel.fromMap(m)).toList();
  }

  /// Update a file record
  Future<void> updateFile(FileModel file) async {
    final db = await database;
    await db.update(
      AppConstants.filesTable,
      file.toMap(),
      where: 'id = ?',
      whereArgs: [file.id],
    );
  }

  /// Delete a file record by ID
  Future<void> deleteFileRecord(String id) async {
    final db = await database;
    await db.delete(
      AppConstants.filesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get file count
  Future<int> getFileCount({String? type}) async {
    final db = await database;
    final result = type != null
        ? await db.rawQuery(
            'SELECT COUNT(*) as count FROM ${AppConstants.filesTable} WHERE type = ?',
            [type],
          )
        : await db.rawQuery(
            'SELECT COUNT(*) as count FROM ${AppConstants.filesTable}',
          );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
