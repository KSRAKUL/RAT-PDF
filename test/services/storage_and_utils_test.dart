import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:ratpdf/core/errors/app_exception.dart';
import 'package:ratpdf/core/services/storage_service.dart';
import 'package:ratpdf/core/utils/file_utils.dart';
import 'package:ratpdf/core/utils/page_range.dart';
import 'package:ratpdf/data/models/file_record.dart';

void main() {
  group('StorageService', () {
    late Directory root;
    late StorageService storage;
    final bytes = Uint8List.fromList([1, 2, 3]);

    setUp(() {
      root = Directory.systemTemp.createTempSync('ratpdf_test');
      storage = StorageService(rootPath: root.path);
    });
    tearDown(() => root.deleteSync(recursive: true));

    test('never overwrites an existing file', () async {
      final first = await storage.write(StorageFolder.pdfs, 'a', 'pdf', bytes);
      final second = await storage.write(StorageFolder.pdfs, 'a', 'pdf', bytes);
      expect(p.basename(first), 'a.pdf');
      expect(p.basename(second), 'a (2).pdf');
    });

    test('rename keeps the extension and stays in the folder', () async {
      final path = await storage.write(StorageFolder.pdfs, 'a', 'pdf', bytes);
      final renamed = await storage.rename(path, '../new/name');
      expect(p.dirname(renamed), p.dirname(path));
      expect(p.extension(renamed), '.pdf');
      expect(File(path).existsSync(), isFalse);
      expect(File(renamed).existsSync(), isTrue);
    });

    test('rename rejects an empty name', () async {
      final path = await storage.write(StorageFolder.pdfs, 'a', 'pdf', bytes);
      await expectLater(
        storage.rename(path, '  '),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('parsePageRange', () {
    test('accepts pages and ranges', () {
      expect(parsePageRange('1-3, 5', 6), [0, 1, 2, 4]);
      expect(parsePageRange('5,1,5', 6), [4, 0]);
    });

    test('rejects invalid input', () {
      for (final input in ['', ',', '0', '7', '3-1', 'a', '1-', '-2']) {
        expect(
          () => parsePageRange(input, 6),
          throwsA(isA<AppException>()),
          reason: input,
        );
      }
    });
  });

  test('sizes are readable', () {
    expect(FileUtils.formatSize(0), '0 B');
    expect(FileUtils.formatSize(1023), '1023 B');
    expect(FileUtils.formatSize(1536), '1.5 KB');
    expect(FileUtils.formatSize(5 * 1024 * 1024), '5.0 MB');
  });

  test('records survive a database round trip', () {
    final record = FileRecord(
      id: '1',
      path: '/x/Report.PDF',
      size: 10,
      category: 'merged',
      createdAt: DateTime(2026),
    );
    final copy = FileRecord.fromMap(record.toMap());
    expect(copy.kind, FileKind.pdf);
    expect(copy.name, 'Report.PDF');
    expect(copy.createdAt, record.createdAt);
  });
}
