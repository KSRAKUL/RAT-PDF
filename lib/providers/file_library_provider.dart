import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/storage_service.dart';
import '../data/database/file_database.dart';
import '../data/models/file_record.dart';
import '../data/repositories/file_repository.dart';

final storageServiceProvider = Provider((ref) => StorageService());

final fileRepositoryProvider = Provider(
  (ref) => FileRepository(ref.watch(storageServiceProvider), FileDatabase()),
);

/// All files, newest first. Every screen reads this one list, so a change made
/// anywhere is visible everywhere.
final fileLibraryProvider =
    AsyncNotifierProvider<FileLibrary, List<FileRecord>>(FileLibrary.new);

class FileLibrary extends AsyncNotifier<List<FileRecord>> {
  FileRepository get _repository => ref.read(fileRepositoryProvider);

  @override
  Future<List<FileRecord>> build() => ref.watch(fileRepositoryProvider).all();

  Future<FileRecord> save({
    required StorageFolder folder,
    required String name,
    required String extension,
    required Uint8List bytes,
    required String category,
  }) async {
    final record = await _repository.create(
      folder: folder,
      name: name,
      extension: extension,
      bytes: bytes,
      category: category,
    );
    await _reload();
    return record;
  }

  Future<void> rename(FileRecord record, String newName) async {
    await _repository.rename(record, newName);
    await _reload();
  }

  Future<void> delete(FileRecord record) async {
    await _repository.delete(record);
    await _reload();
  }

  Future<void> _reload() async =>
      state = await AsyncValue.guard(_repository.all);
}
