import '../entities/file_entity.dart';

/// Abstract repository contract for file operations
abstract class FileRepository {
  Future<void> saveFile(FileEntity file);
  Future<List<FileEntity>> getAllFiles({String? type, String? orderBy, bool descending = true});
  Future<List<FileEntity>> getRecentFiles({int limit = 10});
  Future<FileEntity?> getFileById(String id);
  Future<List<FileEntity>> searchFiles(String query);
  Future<void> updateFile(FileEntity file);
  Future<void> deleteFile(String id);
  Future<int> getFileCount({String? type});
}
