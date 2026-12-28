import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/pdf_builder.dart';
import '../../core/services/pdf_renderer.dart';
import '../../core/services/pdf_service.dart';

enum CompressionLevel {
  light('Light', 'Best quality. PDF text stays selectable', 85, 4000, 0),
  balanced(
      'Balanced', 'Good for sharing. PDF pages become images', 65, 2400, 144),
  strong('Strong', 'Smallest file. PDF pages become images', 45, 1600, 100);

  const CompressionLevel(
    this.label,
    this.description,
    this.jpegQuality,
    this.maxImageSide,
    this.pdfDpi,
  );

  final String label;
  final String description;
  final int jpegQuality;
  final int maxImageSide;

  /// Resolution for redrawn PDF pages. Zero repacks the file losslessly.
  final int pdfDpi;
}

/// Reduces file size. Throws an [AppException] when the result would not be
/// smaller, so a "compressed" file is never larger than the original.
abstract final class CompressionService {
  static Future<Uint8List> image(
      Uint8List bytes, CompressionLevel level) async {
    final result = await FlutterImageCompress.compressWithList(
      bytes,
      quality: level.jpegQuality,
      minWidth: level.maxImageSide,
      minHeight: level.maxImageSide,
    );
    return _ensureSmaller(bytes, result);
  }

  static Future<Uint8List> pdf(
    Uint8List bytes,
    CompressionLevel level,
    void Function(double progress) onProgress,
  ) async {
    if (level.pdfDpi == 0) {
      return _ensureSmaller(bytes, await PdfService.repack(bytes));
    }

    final total = await PdfService.pageCount(bytes);
    final dpi = level.pdfDpi.toDouble();
    final pages = <ImagePage>[];
    await for (final raster in PdfRenderer.render(bytes, dpi: dpi)) {
      pages.add(
        ImagePage(
          await FlutterImageCompress.compressWithList(
            await raster.toPng(),
            quality: level.jpegQuality,
            minWidth: raster.width,
            minHeight: raster.height,
          ),
          width: raster.width * 72 / dpi,
          height: raster.height * 72 / dpi,
        ),
      );
      onProgress(pages.length / total);
    }
    return _ensureSmaller(bytes, await PdfBuilder.fromImagePages(pages));
  }

  static Uint8List _ensureSmaller(Uint8List original, Uint8List result) {
    if (result.isEmpty) throw const AppException('This file cannot be read');
    if (result.length >= original.length) {
      throw const AppException(
        'This file is already compact. Try a stronger level.',
      );
    }
    return result;
  }
}
