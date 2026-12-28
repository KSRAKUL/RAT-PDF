import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../errors/app_exception.dart';

/// Edits existing PDF files.
///
/// Every method takes and returns bytes and runs on a background isolate, so
/// large documents do not block the interface.
abstract final class PdfService {
  static Future<int> pageCount(Uint8List bytes) => Isolate.run(() {
        final document = _open(bytes);
        try {
          return document.pages.count;
        } finally {
          document.dispose();
        }
      });

  /// Joins [files] in order, keeping page sizes and selectable text.
  static Future<Uint8List> merge(List<Uint8List> files) =>
      Isolate.run(() async {
        final output = PdfDocument()..pageSettings.margins.all = 0;
        final sources = <PdfDocument>[];
        try {
          for (final bytes in files) {
            final source = _open(bytes);
            sources.add(source);
            for (var i = 0; i < source.pages.count; i++) {
              _appendPage(output, source.pages[i]);
            }
          }
          return Uint8List.fromList(await output.save());
        } finally {
          output.dispose();
          for (final source in sources) {
            source.dispose();
          }
        }
      });

  /// Builds a PDF from the zero-based [pages] of [bytes], in that order.
  static Future<Uint8List> extractPages(Uint8List bytes, List<int> pages) =>
      Isolate.run(() async {
        final source = _open(bytes);
        final output = PdfDocument()..pageSettings.margins.all = 0;
        try {
          for (final page in pages) {
            _appendPage(output, source.pages[page]);
          }
          return Uint8List.fromList(await output.save());
        } finally {
          output.dispose();
          source.dispose();
        }
      });

  /// Encrypts with AES-256. [password] is then needed to open the file.
  static Future<Uint8List> protect(Uint8List bytes, String password) =>
      _edit(bytes, (document) {
        document.security
          ..algorithm = PdfEncryptionAlgorithm.aesx256Bit
          ..userPassword = password
          ..ownerPassword = password;
      });

  /// Draws [text] diagonally across every page.
  static Future<Uint8List> watermark(
    Uint8List bytes,
    String text,
    Uint8List fontBytes,
  ) =>
      _edit(bytes, (document) {
        const referenceSize = 100.0;
        final referenceFont = PdfTrueTypeFont(fontBytes, referenceSize);
        final referenceWidth = referenceFont.measureString(text).width;

        for (var i = 0; i < document.pages.count; i++) {
          _onVisiblePage(document.pages[i], (graphics, size) {
            final fontSize =
                (size.shortestSide * 0.8 / referenceWidth) * referenceSize;
            final font = PdfTrueTypeFont(
              fontBytes,
              fontSize.clamp(10, size.shortestSide * 0.2).toDouble(),
            );
            final textSize = font.measureString(text);
            graphics
              ..setTransparency(0.18)
              ..translateTransform(size.width / 2, size.height / 2)
              ..rotateTransform(-45)
              ..drawString(
                text,
                font,
                brush: PdfSolidBrush(PdfColor(90, 90, 90)),
                bounds: Rect.fromLTWH(
                  -textSize.width / 2,
                  -textSize.height / 2,
                  textSize.width + 2,
                  textSize.height + 2,
                ),
              );
          });
        }
      });

  /// Draws [image] (PNG or JPEG) on one page. [area] is given as fractions of
  /// the page as the reader sees it, from 0 to 1.
  static Future<Uint8List> stampImage(
    Uint8List bytes,
    Uint8List image,
    int pageIndex,
    Rect area,
  ) =>
      _edit(bytes, (document) {
        _onVisiblePage(document.pages[pageIndex], (graphics, size) {
          graphics.drawImage(
            PdfBitmap(image),
            Rect.fromLTWH(
              area.left * size.width,
              area.top * size.height,
              area.width * size.width,
              area.height * size.height,
            ),
          );
        });
      });

  /// Rewrites the file with the strongest lossless compression.
  static Future<Uint8List> repack(Uint8List bytes) => _edit(bytes, (document) {
        document
          ..compressionLevel = PdfCompressionLevel.best
          ..fileStructure.crossReferenceType =
              PdfCrossReferenceType.crossReferenceStream;
      });

  /// Text of every page. Scanned pages give an empty string.
  static Future<List<String>> extractText(Uint8List bytes) => Isolate.run(() {
        final document = _open(bytes);
        try {
          final extractor = PdfTextExtractor(document);
          return [
            for (var i = 0; i < document.pages.count; i++)
              _joinLines(
                extractor.extractTextLines(startPageIndex: i, endPageIndex: i),
              ),
          ];
        } finally {
          document.dispose();
        }
      });

  /// Many generators place every word separately, and the extractor then
  /// reports each one as its own line. Fragments that sit next to each other
  /// are joined here, and larger vertical gaps become blank lines.
  static String _joinLines(List<TextLine> fragments) {
    final buffer = StringBuffer();
    Rect? previous;
    for (final fragment in fragments) {
      final text = fragment.text.trim();
      if (text.isEmpty) continue;
      final bounds = fragment.bounds;
      if (previous != null) {
        final height = previous.height;
        final sameLine =
            (bounds.center.dy - previous.center.dy).abs() < height * 0.5 &&
                bounds.left >= previous.right - height * 0.5;
        if (sameLine) {
          buffer.write(' ');
        } else {
          final gap = bounds.top - previous.bottom;
          buffer.write(gap > height * 0.9 ? '\n\n' : '\n');
        }
      }
      buffer.write(text);
      previous = bounds;
    }
    return buffer.toString();
  }

  static Future<Uint8List> _edit(
    Uint8List bytes,
    void Function(PdfDocument document) change,
  ) =>
      Isolate.run(() async {
        final document = _open(bytes);
        try {
          document.fileStructure.incrementalUpdate = false;
          change(document);
          return Uint8List.fromList(await document.save());
        } finally {
          document.dispose();
        }
      });

  static PdfDocument _open(Uint8List bytes) {
    final PdfDocument document;
    try {
      document = PdfDocument(inputBytes: bytes);
    } catch (e) {
      debugPrint('Cannot open PDF: $e');
      if ('$e'.toLowerCase().contains('password')) {
        throw const AppException(
          'This PDF is password protected. Use an unprotected copy.',
        );
      }
      throw const AppException('This file is damaged or is not a PDF');
    }
    if (document.pages.count == 0) {
      document.dispose();
      throw const AppException('This PDF has no pages');
    }
    return document;
  }

  static void _appendPage(PdfDocument output, PdfPage page) {
    final template = page.createTemplate();
    final size = template.size;
    // Each page gets its own section because sizes and rotation can differ.
    final section = output.sections!.add();
    section.pageSettings
      ..margins.all = 0
      ..orientation = size.width > size.height
          ? PdfPageOrientation.landscape
          : PdfPageOrientation.portrait
      ..size = size
      ..rotate = page.rotation;
    section.pages.add().graphics.drawPdfTemplate(template, Offset.zero);
  }

  /// Lets [draw] work in the coordinates the reader sees, with the origin at
  /// the top left, whatever the page rotation is.
  static void _onVisiblePage(
    PdfPage page,
    void Function(PdfGraphics graphics, Size size) draw,
  ) {
    final graphics = page.graphics;
    final size = page.size;
    final state = graphics.save();
    switch (page.rotation) {
      case PdfPageRotateAngle.rotateAngle0:
        draw(graphics, size);
      case PdfPageRotateAngle.rotateAngle90:
        graphics
          ..translateTransform(0, size.height)
          ..rotateTransform(-90);
        draw(graphics, size.flipped);
      case PdfPageRotateAngle.rotateAngle180:
        graphics
          ..translateTransform(size.width, size.height)
          ..rotateTransform(180);
        draw(graphics, size);
      case PdfPageRotateAngle.rotateAngle270:
        graphics
          ..translateTransform(size.width, 0)
          ..rotateTransform(90);
        draw(graphics, size.flipped);
    }
    graphics.restore(state);
  }
}
