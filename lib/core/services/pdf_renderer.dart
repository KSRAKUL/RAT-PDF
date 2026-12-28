import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../errors/app_exception.dart';

/// Turns PDF pages into bitmaps with the Android system renderer.
abstract final class PdfRenderer {
  /// Renders [pages] (zero-based), or every page when omitted, in order.
  static Stream<PdfRaster> render(
    Uint8List bytes, {
    required double dpi,
    List<int>? pages,
  }) async* {
    try {
      yield* Printing.raster(bytes, dpi: dpi, pages: pages);
    } on PlatformException catch (e) {
      debugPrint('Cannot render PDF: $e');
      throw const AppException('This PDF cannot be displayed on this device');
    }
  }
}
