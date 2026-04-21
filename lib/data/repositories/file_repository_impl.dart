import '../../domain/entities/file_entity.dart';
import '../../domain/repositories/file_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/file_model.dart';

/// Concrete implementation of FileRepository using local SQLite datasource
class FileRepositoryImpl implements FileRepository {
  final LocalDatasource _datasource;

  FileRepositoryImpl({LocalDatasource? datasource})
      : _datasource = datasource ?? LocalDatasource();

  @override
  Future<void> saveFile(FileEntity file) async {
    await _datasource.insertFile(FileModel.fromEntity(file));
  }

  @override
  Future<List<FileEntity>> getAllFiles({
    String? type,
    String? orderBy,
    bool descending = true,
  }) async {
    final models = await _datasource.getFiles(
      type: type,
      orderBy: orderBy,
      descending: descending,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<FileEntity>> getRecentFiles({int limit = 10}) async {
    final models = await _datasource.getRecentFiles(limit: limit);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<FileEntity?> getFileById(String id) async {
    final model = await _datasource.getFileById(id);
    return model?.toEntity();
  }

  @override
  Future<List<FileEntity>> searchFiles(String query) async {
    final models = await _datasource.searchFiles(query);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> updateFile(FileEntity file) async {
    await _datasource.updateFile(FileModel.fromEntity(file));
  }

  @override
  Future<void> deleteFile(String id) async {
    await _datasource.deleteFile(id);
  }

  @override
  Future<int> getFileCount({String? type}) async {
    return await _datasource.getFileCount(type: type);
  }
}
