import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../errors/app_exception.dart';

/// An image that fills a PDF page of the given size in points.
class ImagePage {
  const ImagePage(this.bytes, {required this.width, required this.height});

  final Uint8List bytes;
  final double width;
  final double height;
}

/// Creates new PDF files from images and text, on a background isolate.
abstract final class PdfBuilder {
  /// One A4 page per image. Wide images get a landscape page.
  static Future<Uint8List> fromImages(List<Uint8List> images) =>
      Isolate.run(() {
        final document = pw.Document();
        for (final (index, bytes) in images.indexed) {
          final pw.MemoryImage image;
          try {
            image = pw.MemoryImage(bytes);
          } catch (e) {
            debugPrint('Cannot decode image: $e');
            throw AppException('Image ${index + 1} cannot be read');
          }
          final wide = (image.width ?? 0) > (image.height ?? 0);
          document.addPage(
            pw.Page(
              pageFormat: wide ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
              margin: pw.EdgeInsets.zero,
              build: (_) => pw.Center(child: pw.Image(image)),
            ),
          );
        }
        return document.save();
      });

  /// Pages that are exactly as large as their image.
  static Future<Uint8List> fromImagePages(List<ImagePage> pages) =>
      Isolate.run(() {
        final document = pw.Document();
        for (final page in pages) {
          document.addPage(
            pw.Page(
              pageFormat: PdfPageFormat(page.width, page.height),
              margin: pw.EdgeInsets.zero,
              build: (_) => pw.Image(
                pw.MemoryImage(page.bytes),
                fit: pw.BoxFit.fill,
                width: page.width,
                height: page.height,
              ),
            ),
          );
        }
        return document.save();
      });

  /// A4 pages of flowing text. [font] is TrueType data; Roboto covers Latin,
  /// Greek and Cyrillic.
  static Future<Uint8List> fromText(String text, ByteData font) {
    if (text.trim().isEmpty) {
      throw const AppException('The document contains no text');
    }
    final fontBytes =
        font.buffer.asUint8List(font.offsetInBytes, font.lengthInBytes);
    return Isolate.run(() {
      final data = ByteData.sublistView(fontBytes);
      _checkCoverage(text, TtfParser(data));

      final style = pw.TextStyle(
        font: pw.Font.ttf(data),
        fontSize: 11,
        lineSpacing: 3,
      );
      final lines =
          text.replaceAll('\r\n', '\n').replaceAll('\t', '    ').split('\n');
      final document = pw.Document()
        ..addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(48),
            maxPages: 5000,
            build: (_) => [
              for (final line in lines)
                if (line.trim().isEmpty)
                  pw.SizedBox(height: 12)
                else
                  pw.Text(
                    line,
                    style: style,
                    overflow: pw.TextOverflow.span,
                  ),
            ],
          ),
        );
      return document.save();
    });
  }

  /// Fails clearly instead of producing a page full of empty boxes.
  static void _checkCoverage(String text, TtfParser font) {
    final letters = text.runes.where((rune) => rune > 0x20).toList();
    final missing =
        letters.where((r) => !font.charToGlyphIndexMap.containsKey(r)).length;
    if (missing > letters.length * 0.2) {
      throw const AppException(
        'This text uses a script that is not supported yet. '
        'Latin, Greek and Cyrillic text can be converted.',
      );
    }
  }
}
