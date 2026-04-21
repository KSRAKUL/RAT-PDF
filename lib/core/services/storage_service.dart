import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

/// Manages file storage directories and file operations
class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  StorageService._();

  String? _rootPath;
  bool _initialized = false;

  /// Initializes storage directories. Must be called on app start.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (Platform.isAndroid) {
        // Try external storage first if permission granted
        final hasPermission = await _checkStoragePermission();
        if (hasPermission) {
          _rootPath = '/storage/emulated/0/${AppConstants.rootDirName}';
          final testDir = Directory(_rootPath!);
          try {
            await testDir.create(recursive: true);
            // Test if writable
            final testFile = File('${_rootPath!}/.test_write');
            await testFile.writeAsString('test');
            await testFile.delete();
            debugPrint('[StorageService] Using external storage: $_rootPath');
          } catch (e) {
            debugPrint('[StorageService] External storage not writable: $e');
            _rootPath = null; // Fall back
          }
        }

        // Fallback to app-internal storage
        if (_rootPath == null) {
          final appDir = await getApplicationDocumentsDirectory();
          _rootPath = '${appDir.path}/${AppConstants.rootDirName}';
          debugPrint('[StorageService] Using internal storage: $_rootPath');
        }
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        _rootPath = '${appDir.path}/${AppConstants.rootDirName}';
      }

      await _createDirectories();
      _initialized = true;
      debugPrint('[StorageService] Initialized at: $_rootPath');
    } catch (e) {
      debugPrint('[StorageService] ERROR during init: $e');
      // Last resort fallback
      final appDir = await getApplicationDocumentsDirectory();
      _rootPath = '${appDir.path}/${AppConstants.rootDirName}';
      await _createDirectories();
      _initialized = true;
    }
  }

  Future<bool> _checkStoragePermission() async {
    try {
      // Check MANAGE_EXTERNAL_STORAGE first (Android 11+)
      if (await Permission.manageExternalStorage.isGranted) return true;
      if (await Permission.storage.isGranted) return true;
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Creates all required subdirectories
  Future<void> _createDirectories() async {
    final dirs = [
      rootPath,
      pdfsPath,
      imagesPath,
      audioPath,
      videosPath,
      scansPath,
      compressedPath,
      documentsPath,
    ];

    for (final dirPath in dirs) {
      try {
        final dir = Directory(dirPath);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
          debugPrint('[StorageService] Created: $dirPath');
        }
      } catch (e) {
        debugPrint('[StorageService] Failed to create $dirPath: $e');
      }
    }
  }

  // ───── Directory getters ─────

  String get rootPath => _rootPath ?? '';
  String get pdfsPath => '$rootPath/${AppConstants.pdfsDirName}';
  String get imagesPath => '$rootPath/${AppConstants.imagesDirName}';
  String get audioPath => '$rootPath/${AppConstants.audioDirName}';
  String get videosPath => '$rootPath/${AppConstants.videosDirName}';
  String get scansPath => '$rootPath/${AppConstants.scansDirName}';
  String get compressedPath => '$rootPath/${AppConstants.compressedDirName}';
  String get documentsPath => '$rootPath/${AppConstants.documentsDirName}';

  /// Returns the directory path for a given file type
  String getDirectoryForType(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return pdfsPath;
      case 'image':
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
        return imagesPath;
      case 'audio':
      case 'mp3':
      case 'wav':
        return audioPath;
      case 'video':
      case 'mp4':
        return videosPath;
      case 'scan':
        return scansPath;
      case 'compressed':
        return compressedPath;
      default:
        return rootPath;
    }
  }

  /// Deletes a file at the given path
  Future<bool> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Renames a file
  Future<String?> renameFile(String oldPath, String newName) async {
    try {
      final file = File(oldPath);
      final dir = file.parent.path;
      final ext = oldPath.split('.').last;
      final newPath = '$dir/$newName.$ext';
      final renamed = await file.rename(newPath);
      return renamed.path;
    } catch (_) {
      return null;
    }
  }

  /// Request storage permission
  Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    // Try MANAGE_EXTERNAL_STORAGE first (Android 11+)
    var status = await Permission.manageExternalStorage.request();
    if (status.isGranted) return true;

    // Fallback to regular storage
    status = await Permission.storage.request();
    return status.isGranted;
  }
}
