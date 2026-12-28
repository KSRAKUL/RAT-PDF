import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../errors/app_exception.dart';
import '../utils/file_utils.dart';
import 'permission_service.dart';

/// Folders that RatPDF writes to.
enum StorageFolder {
  pdfs('PDFs'),
  images('Images'),
  documents('Documents'),
  scans('Scans'),
  compressed('Compressed'),
  signatures('Signatures');

  const StorageFolder(this.directoryName);

  final String directoryName;
}

/// Reads and writes files under the RatPDF folder.
///
/// The folder is `/storage/emulated/0/RatPDF` when the user allows shared
/// storage, otherwise it is private to the app.
class StorageService {
  StorageService({String? rootPath}) : _rootPath = rootPath;

  static const _sharedRoot = '/storage/emulated/0/RatPDF';
  static const _mediaScanner = MethodChannel('com.ratpdf/media_scanner');

  String? _rootPath;

  Future<String> get rootPath async => _rootPath ??= await _resolveRoot();

  /// Picks the root folder again, for example after permission was granted.
  Future<void> refreshRoot() async => _rootPath = await _resolveRoot();

  Future<String> _resolveRoot() async {
    if (await PermissionService.hasSharedStorage()) {
      try {
        final probe = File('$_sharedRoot/.write_test');
        await probe.create(recursive: true);
        await probe.delete();
        return _sharedRoot;
      } on FileSystemException catch (e) {
        debugPrint('Shared storage is not writable: $e');
      }
    }
    final appDirectory = await getApplicationDocumentsDirectory();
    return p.join(appDirectory.path, 'RatPDF');
  }

  /// Writes [bytes] as "[name].[extension]" and returns the final path.
  /// Existing files are never overwritten.
  Future<String> write(
    StorageFolder folder,
    String name,
    String extension,
    Uint8List bytes,
  ) async {
    final directory = p.join(await rootPath, folder.directoryName);
    await Directory(directory).create(recursive: true);
    final file = File(_uniquePath(directory, name, extension));
    await file.writeAsBytes(bytes, flush: true);
    await _notifyMediaStore(file.path);
    return file.path;
  }

  /// Renames the file, keeping its extension, and returns the new path.
  Future<String> rename(String path, String newName) async {
    final clean = FileUtils.sanitizeName(newName);
    if (clean.isEmpty) throw const AppException('Enter a valid file name');
    if (clean == p.basenameWithoutExtension(path)) return path;
    final file = File(path);
    if (!file.existsSync()) {
      throw const AppException('The file no longer exists');
    }
    final target = _uniquePath(
        p.dirname(path), clean, p.extension(path).replaceFirst('.', ''));
    await file.rename(target);
    await _notifyMediaStore(path);
    await _notifyMediaStore(target);
    return target;
  }

  Future<void> delete(String path) async {
    final file = File(path);
    if (!file.existsSync()) return;
    await file.delete();
    await _notifyMediaStore(path);
  }

  String _uniquePath(String directory, String name, String extension) {
    final base = FileUtils.sanitizeName(name);
    final suffix = extension.isEmpty ? '' : '.$extension';
    var candidate = p.join(directory, '$base$suffix');
    for (var i = 2; File(candidate).existsSync(); i++) {
      candidate = p.join(directory, '$base ($i)$suffix');
    }
    return candidate;
  }

  /// Lets the Gallery and Files apps notice a change in shared storage.
  Future<void> _notifyMediaStore(String path) async {
    if (!path.startsWith(_sharedRoot)) return;
    try {
      await _mediaScanner.invokeMethod<void>('scanFile', {'path': path});
    } on Exception catch (e) {
      debugPrint('Media scan failed: $e');
    }
  }
}
