import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/pdf_builder.dart';
import '../../core/services/pdf_renderer.dart';
import '../../core/services/pdf_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/file_picking.dart';
import '../../core/utils/file_utils.dart';
import '../../data/models/file_record.dart';
import 'services/docx_service.dart';

/// A converted file that has not been saved yet.
class ConvertedFile {
  const ConvertedFile(this.folder, this.name, this.extension, this.bytes);

  final StorageFolder folder;
  final String name;
  final String extension;
  final Uint8List bytes;
}

/// Every supported conversion.
enum Conversion {
  imageToPdf(FileKind.image, FileKind.pdf,
      'One page per image, in the order you select them'),
  textToPdf(FileKind.text, FileKind.pdf, 'Plain text on A4 pages'),
  wordToPdf(FileKind.word, FileKind.pdf,
      'Text only: pictures, tables and styling are not kept'),
  pdfToImage(FileKind.pdf, FileKind.image, 'One PNG image per page'),
  pdfToText(FileKind.pdf, FileKind.text, 'Selectable text as a TXT file'),
  pdfToWord(
      FileKind.pdf, FileKind.word, 'Selectable text as an editable DOCX file');

  const Conversion(this.source, this.target, this.description);

  final FileKind source;
  final FileKind target;
  final String description;

  bool get acceptsMultiple => this == imageToPdf;

  static Iterable<Conversion> from(FileKind source) =>
      values.where((conversion) => conversion.source == source);

  /// Converts [files], yielding each output as soon as it is ready.
  Stream<ConvertedFile> run(
    List<PickedDocument> files,
    void Function(double progress) onProgress,
  ) async* {
    final first = files.first;
    final name = FileUtils.derivedName(first.path, 'converted');

    switch (this) {
      case imageToPdf:
        yield ConvertedFile(
          StorageFolder.pdfs,
          name,
          'pdf',
          await PdfBuilder.fromImages([
            for (final file in files) await file.read(),
          ]),
        );
      case textToPdf || wordToPdf:
        final bytes = await first.read();
        yield ConvertedFile(
          StorageFolder.pdfs,
          name,
          'pdf',
          await PdfBuilder.fromText(
            this == wordToPdf
                ? await DocxService.readText(bytes)
                : decodeText(bytes),
            await rootBundle.load(AppConstants.fontRegular),
          ),
        );
      case pdfToImage:
        final bytes = await first.read();
        final total = await PdfService.pageCount(bytes);
        var page = 0;
        await for (final raster in PdfRenderer.render(bytes, dpi: 200)) {
          page++;
          yield ConvertedFile(
            StorageFolder.images,
            FileUtils.derivedName(first.path, 'page_$page'),
            'png',
            await raster.toPng(),
          );
          onProgress(page / total);
        }
      case pdfToText:
        final pages = await _readPages(first);
        yield ConvertedFile(
          StorageFolder.documents,
          name,
          'txt',
          utf8.encode(pages.join('\n\n')),
        );
      case pdfToWord:
        yield ConvertedFile(
          StorageFolder.documents,
          name,
          'docx',
          await DocxService.fromPages(await _readPages(first)),
        );
    }
  }

  static Future<List<String>> _readPages(PickedDocument file) async {
    final pages = await PdfService.extractText(await file.read());
    if (pages.every((page) => page.isEmpty)) {
      throw const AppException(
        'This PDF has no selectable text. Convert it to images, then use OCR.',
      );
    }
    return pages;
  }
}

/// Decodes UTF-8 or UTF-16 text, falling back to Latin-1 for older files.
String decodeText(Uint8List bytes) {
  if (bytes.length >= 2) {
    final littleEndian = bytes[0] == 0xFF && bytes[1] == 0xFE;
    final bigEndian = bytes[0] == 0xFE && bytes[1] == 0xFF;
    if (littleEndian || bigEndian) {
      final data = ByteData.sublistView(bytes);
      final endian = littleEndian ? Endian.little : Endian.big;
      return String.fromCharCodes([
        for (var i = 2; i + 1 < bytes.length; i += 2) data.getUint16(i, endian),
      ]);
    }
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
