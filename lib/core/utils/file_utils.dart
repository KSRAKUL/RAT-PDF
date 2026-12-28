import 'dart:math';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

/// Formatting and naming helpers for files.
abstract final class FileUtils {
  static const _units = ['B', 'KB', 'MB', 'GB', 'TB'];

  /// 1536 becomes "1.5 KB".
  static String formatSize(int bytes) {
    if (bytes <= 0) return '0 B';
    final unit = min((log(bytes) / log(1024)).floor(), _units.length - 1);
    final value = bytes / pow(1024, unit);
    return '${value.toStringAsFixed(unit == 0 ? 0 : 1)} ${_units[unit]}';
  }

  static String formatDate(DateTime date) =>
      DateFormat('d MMM yyyy, HH:mm').format(date);

  /// Removes characters that are not allowed in file names.
  static String sanitizeName(String name) => name
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_')
      .replaceAll(RegExp(r'^\.+'), '')
      .trim();

  /// "report.pdf" with suffix "merged" becomes "report_merged".
  static String derivedName(String sourcePath, String suffix) =>
      '${p.basenameWithoutExtension(sourcePath)}_$suffix';

  /// "scan" becomes "scan_20260131_142530".
  static String timestampedName(String prefix, [DateTime? now]) =>
      '${prefix}_${DateFormat('yyyyMMdd_HHmmss').format(now ?? DateTime.now())}';
}
