import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ratpdf/core/errors/app_exception.dart';
import 'package:ratpdf/core/services/pdf_builder.dart';
import 'package:ratpdf/core/services/pdf_service.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Set RATPDF_TEST_OUTPUT to a folder to keep the PDFs for a visual check.
void keep(String name, Uint8List bytes) {
  final folder = Platform.environment['RATPDF_TEST_OUTPUT'];
  if (folder != null) File('$folder/$name.pdf').writeAsBytesSync(bytes);
}

ByteData font(String name) =>
    ByteData.sublistView(File('assets/fonts/$name').readAsBytesSync());

Future<Uint8List> textPdf(String text) =>
    PdfBuilder.fromText(text, font('Roboto-Regular.ttf'));

Future<Uint8List> samplePages(
  List<String> labels, {
  Size size = const Size(595, 842),
  PdfPageRotateAngle rotation = PdfPageRotateAngle.rotateAngle0,
}) async {
  final document = PdfDocument();
  document.pageSettings
    ..orientation = size.width > size.height
        ? PdfPageOrientation.landscape
        : PdfPageOrientation.portrait
    ..size = size
    ..rotate = rotation;
  for (final label in labels) {
    document.pages.add().graphics.drawString(
          label,
          PdfStandardFont(PdfFontFamily.helvetica, 24),
        );
  }
  final bytes = Uint8List.fromList(await document.save());
  document.dispose();
  return bytes;
}

Matcher failsWith(String text) => throwsA(
      isA<AppException>().having((e) => e.message, 'message', contains(text)),
    );

void main() {
  group('merge', () {
    test('keeps order, text and page sizes', () async {
      final merged = await PdfService.merge([
        await samplePages(['Alpha', 'Beta']),
        await samplePages(['Gamma'], size: const Size(800, 400)),
      ]);
      keep('merged', merged);

      expect(await PdfService.extractText(merged), ['Alpha', 'Beta', 'Gamma']);
      final document = PdfDocument(inputBytes: merged);
      expect(document.pages[0].size.width, closeTo(595, 1));
      expect(document.pages[2].size.width, closeTo(800, 1));
      expect(document.pages[2].size.height, closeTo(400, 1));
      document.dispose();
    });

    test('rejects a file that is not a PDF', () async {
      await expectLater(
        PdfService.merge([
          Uint8List.fromList('not a pdf'.codeUnits),
        ]),
        failsWith('not a PDF'),
      );
    });
  });

  test('extractPages keeps only the chosen pages, in the given order',
      () async {
    final output = await PdfService.extractPages(
      await samplePages(['One', 'Two', 'Three']),
      [2, 0],
    );
    expect(await PdfService.extractText(output), ['Three', 'One']);
  });

  test('protect needs the password to open the file', () async {
    final output =
        await PdfService.protect(await samplePages(['Secret']), 'pass-1234');
    keep('protected', output);

    await expectLater(
      PdfService.pageCount(output),
      failsWith('password protected'),
    );
    final opened = PdfDocument(inputBytes: output, password: 'pass-1234');
    expect(opened.pages.count, 1);
    opened.dispose();
  });

  test('watermark is added to every page and keeps the content', () async {
    final output = await PdfService.watermark(
      await samplePages(['Page one', 'Page two']),
      'DRAFT',
      font('Roboto-Bold.ttf').buffer.asUint8List(),
    );
    keep('watermark', output);
    final text = await PdfService.extractText(output);
    expect(text[0], contains('Page one'));
    expect(text[1], contains('Page two'));
    expect(output.length, isPositive);
  });

  test('stampImage works on pages of every rotation', () async {
    final stamp = img.encodePng(
      img.fill(img.Image(width: 60, height: 30),
          color: img.ColorRgb8(200, 0, 0)),
    );
    for (final rotation in PdfPageRotateAngle.values) {
      final output = await PdfService.stampImage(
        await samplePages(['Sign'], rotation: rotation),
        stamp,
        0,
        const Rect.fromLTWH(0.7, 0.8, 0.2, 0.1),
      );
      keep('stamp_${rotation.name}', output);
      expect((await PdfService.extractText(output)).single, contains('Sign'));
      keep(
        'merge_${rotation.name}',
        await PdfService.merge([output]),
      );
      keep(
        'watermark_${rotation.name}',
        await PdfService.watermark(output, 'CONFIDENTIAL',
            font('Roboto-Bold.ttf').buffer.asUint8List()),
      );
    }
  });

  test('repack keeps the document readable', () async {
    final output = await PdfService.repack(await samplePages(['Text']));
    expect((await PdfService.extractText(output)).single, contains('Text'));
  });

  group('text to PDF', () {
    test('long documents flow over many pages', () async {
      final text = [for (var i = 1; i <= 600; i++) 'Line number $i'].join('\n');
      final output = await textPdf(text);
      expect(await PdfService.pageCount(output), greaterThan(8));
      final extracted = (await PdfService.extractText(output)).join('\n');
      expect(extracted, contains('Line number 1'));
      expect(extracted, contains('Line number 600'));
    });

    test('one paragraph longer than a page does not fail', () async {
      final output = await textPdf('word ' * 4000);
      expect(await PdfService.pageCount(output), greaterThan(2));
    });

    test('keeps accented, Greek and Cyrillic letters', () async {
      final output = await textPdf('Café Ελλάδα Привет');
      keep('unicode', output);
      expect(
        (await PdfService.extractText(output)).single,
        contains('Привет'),
      );
    });

    test('reports unsupported scripts and empty input', () async {
      await expectLater(textPdf('வணக்கம் உலகம்'), failsWith('not supported'));
      expect(() => textPdf('  \n '), failsWith('no text'));
    });
  });

  test('images become one page each, landscape when wide', () async {
    final output = await PdfBuilder.fromImages([
      img.encodePng(img.Image(width: 40, height: 80)),
      img.encodeJpg(img.Image(width: 80, height: 40)),
    ]);
    final document = PdfDocument(inputBytes: output);
    expect(document.pages.count, 2);
    expect(document.pages[1].size.width,
        greaterThan(document.pages[1].size.height));
    document.dispose();
  });

  test('an unreadable image is named in the error', () async {
    await expectLater(
      PdfBuilder.fromImages([
        img.encodePng(img.Image(width: 4, height: 4)),
        Uint8List.fromList([1, 2, 3, 4]),
      ]),
      failsWith('Image 2'),
    );
  });
}
