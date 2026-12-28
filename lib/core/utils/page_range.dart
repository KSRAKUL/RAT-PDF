import '../errors/app_exception.dart';

/// Parses input such as "1-3, 5" into zero-based page indexes.
///
/// Order is preserved and duplicates are dropped. Throws [AppException] with a
/// readable message when the input is not valid for [pageCount] pages.
List<int> parsePageRange(String input, int pageCount) {
  final pages = <int>{};
  for (final part in input.split(',').map((s) => s.trim())) {
    if (part.isEmpty) continue;
    final match = RegExp(r'^(\d{1,6})(?:\s*-\s*(\d{1,6}))?$').firstMatch(part);
    if (match == null) {
      throw AppException('"$part" is not a page or range. Try 1-3, 5');
    }
    final first = int.parse(match[1]!);
    final last = int.parse(match[2] ?? match[1]!);
    if (first < 1 || last > pageCount || first > last) {
      throw AppException('"$part" is outside pages 1 to $pageCount');
    }
    for (var page = first; page <= last; page++) {
      pages.add(page - 1);
    }
  }
  if (pages.isEmpty) {
    throw const AppException('Enter at least one page, for example 1-3, 5');
  }
  return pages.toList();
}
