import 'dart:io';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../core/services/storage_service.dart';
import '../database/file_database.dart';
import '../models/file_record.dart';

/// Keeps files on disk and their database records in step.
class FileRepository {
  FileRepository(this._storage, this._database);

  final StorageService _storage;
  final FileDatabase _database;

  /// Every known file, newest first. Records whose file was removed outside
  /// the app are dropped.
  Future<List<FileRecord>> all() async {
    final records = <FileRecord>[];
    for (final record in await _database.all()) {
      if (File(record.path).existsSync()) {
        records.add(record);
      } else {
        await _database.delete(record.id);
      }
    }
    return records;
  }

  Future<FileRecord> create({
    required StorageFolder folder,
    required String name,
    required String extension,
    required Uint8List bytes,
    required String category,
  }) async {
    final record = FileRecord(
      id: const Uuid().v4(),
      path: await _storage.write(folder, name, extension, bytes),
      size: bytes.length,
      category: category,
      createdAt: DateTime.now(),
    );
    await _database.save(record);
    return record;
  }

  Future<FileRecord> rename(FileRecord record, String newName) async {
    final renamed = record.movedTo(await _storage.rename(record.path, newName));
    await _database.save(renamed);
    return renamed;
  }

  Future<void> delete(FileRecord record) async {
    await _storage.delete(record.path);
    await _database.delete(record.id);
  }
}
