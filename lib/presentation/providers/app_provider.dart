import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../../domain/entities/file_entity.dart';
import '../../domain/repositories/file_repository.dart';

/// Provider for the file repository
final fileRepositoryProvider = Provider<FileRepository>((ref) {
  return FileRepositoryImpl();
});

/// Provider for recent files
final recentFilesProvider = FutureProvider<List<FileEntity>>((ref) async {
  final repo = ref.watch(fileRepositoryProvider);
  return await repo.getRecentFiles(limit: 10);
});

/// Provider for all files with optional type filter
final allFilesProvider =
    FutureProvider.family<List<FileEntity>, String?>((ref, type) async {
  final repo = ref.watch(fileRepositoryProvider);
  return await repo.getAllFiles(type: type);
});

/// Provider for file search
final fileSearchProvider =
    FutureProvider.family<List<FileEntity>, String>((ref, query) async {
  final repo = ref.watch(fileRepositoryProvider);
  return await repo.searchFiles(query);
});

/// Provider for file count
final fileCountProvider =
    FutureProvider.family<int, String?>((ref, type) async {
  final repo = ref.watch(fileRepositoryProvider);
  return await repo.getFileCount(type: type);
});
