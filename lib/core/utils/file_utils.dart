import 'dart:io';
import 'dart:math';

/// Utility functions for file operations
class FileUtils {
  FileUtils._();

  /// Format file size from bytes to human readable string
  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (log(bytes) / log(1024)).floor();
    final size = bytes / pow(1024, i);
    return '${size.toStringAsFixed(i > 0 ? 1 : 0)} ${suffixes[i]}';
  }

  /// Get file extension from path
  static String getExtension(String path) {
    final parts = path.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  /// Get file name without extension
  static String getNameWithoutExtension(String path) {
    final name = path.split('/').last.split('\\').last;
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }

  /// Get file name from path
  static String getFileName(String path) {
    return path.split('/').last.split('\\').last;
  }

  /// Get file size in bytes
  static Future<int> getFileSize(String path) async {
    try {
      final file = File(path);
      return await file.length();
    } catch (_) {
      return 0;
    }
  }

  /// Determine file type category from extension
  static String getFileType(String path) {
    final ext = getExtension(path);
    if (['pdf'].contains(ext)) return 'pdf';
    if (['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif'].contains(ext)) return 'image';
    if (['mp4', 'avi', 'mkv', 'mov', 'wmv', 'flv'].contains(ext)) return 'video';
    if (['mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a'].contains(ext)) return 'audio';
    return 'other';
  }

  /// Generate unique filename with timestamp
  static String generateFileName(String prefix, String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${prefix}_$timestamp.$extension';
  }

  /// Get icon for file type
  static String getFileTypeIcon(String type) {
    switch (type) {
      case 'pdf':
        return '📄';
      case 'image':
        return '🖼️';
      case 'video':
        return '🎬';
      case 'audio':
        return '🎵';
      default:
        return '📁';
    }
  }

  /// Check if file exists
  static Future<bool> fileExists(String path) async {
    return await File(path).exists();
  }
}
