import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ratpdf/core/errors/app_exception.dart';
import 'package:ratpdf/features/converter/conversion.dart';
import 'package:ratpdf/features/converter/services/docx_service.dart';

Uint8List docx(String body) => Uint8List.fromList(
      ZipEncoder().encode(
        Archive()
          ..addFile(
            ArchiveFile.string(
              'word/document.xml',
              '<w:document xmlns:w="http://schemas.openxmlformats.org/'
                  'wordprocessingml/2006/main"><w:body>$body</w:body>'
                  '</w:document>',
            ),
          ),
      ),
    );

void main() {
  test('reads paragraphs, tabs, breaks and accented letters', () async {
    final text = await DocxService.readText(
      docx(
        '<w:p><w:pPr><w:tabs><w:tab/></w:tabs></w:pPr>'
        '<w:r><w:t>Caf</w:t></w:r><w:r><w:t>é – ₹50</w:t></w:r></w:p>'
        '<w:p/>'
        '<w:p><w:r><w:t>A</w:t><w:tab/><w:t>B</w:t><w:br/><w:t>C</w:t></w:r></w:p>',
      ),
    );
    expect(text, 'Café – ₹50\n\nA\tB\nC');
  });

  test('written documents can be read back', () async {
    final bytes = await DocxService.fromPages(['One & <two>\nthree', 'four']);
    final text = await DocxService.readText(bytes);
    expect(text, contains('One & <two>\nthree'));
    expect(text, endsWith('four'));
  });

  test('rejects files that are not DOCX', () async {
    await expectLater(
      DocxService.readText(utf8.encode('plain')),
      throwsA(isA<AppException>()),
    );
  });

  test('decodeText handles UTF-8, UTF-16 and Latin-1', () {
    expect(decodeText(utf8.encode('é₹')), 'é₹');
    expect(
      decodeText(Uint8List.fromList([0xFF, 0xFE, 0x41, 0, 0xE9, 0])),
      'Aé',
    );
    expect(decodeText(Uint8List.fromList([0x41, 0xE9])), 'Aé');
  });
}
