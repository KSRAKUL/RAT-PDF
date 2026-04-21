import '../../core/services/database_service.dart';
import '../models/file_model.dart';

/// Local data source wrapping SQLite database operations
class LocalDatasource {
  final DatabaseService _databaseService;

  LocalDatasource({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService.instance;

  Future<void> insertFile(FileModel file) =>
      _databaseService.insertFile(file);

  Future<List<FileModel>> getFiles({
    String? type,
    String? orderBy,
    bool descending = true,
  }) =>
      _databaseService.getFiles(
        type: type,
        orderBy: orderBy,
        descending: descending,
      );

  Future<List<FileModel>> getRecentFiles({int limit = 10}) =>
      _databaseService.getRecentFiles(limit: limit);

  Future<FileModel?> getFileById(String id) =>
      _databaseService.getFileById(id);

  Future<List<FileModel>> searchFiles(String query) =>
      _databaseService.searchFiles(query);

  Future<void> updateFile(FileModel file) =>
      _databaseService.updateFile(file);

  Future<void> deleteFile(String id) =>
      _databaseService.deleteFileRecord(id);

  Future<int> getFileCount({String? type}) =>
      _databaseService.getFileCount(type: type);
}
