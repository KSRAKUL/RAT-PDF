import 'dart:convert';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

import '../../../core/errors/app_exception.dart';

/// Reads and writes the text of Word documents (DOCX is zipped XML).
abstract final class DocxService {
  static const _mainPart = 'word/document.xml';

  /// Text with one line per paragraph.
  static Future<String> readText(Uint8List bytes) => Isolate.run(() {
        final XmlDocument document;
        try {
          final part = ZipDecoder().decodeBytes(bytes).findFile(_mainPart)!;
          document = XmlDocument.parse(utf8.decode(part.content as List<int>));
        } catch (e) {
          debugPrint('Cannot read DOCX: $e');
          throw const AppException('This file is not a readable DOCX document');
        }
        return document
            .findAllElements('p', namespace: '*')
            .map(_paragraphText)
            .join('\n')
            .trim();
      });

  static String _paragraphText(XmlElement paragraph) {
    final buffer = StringBuffer();
    void visit(XmlElement element) {
      for (final child in element.childElements) {
        switch (child.name.local) {
          case 't':
            buffer.write(child.innerText);
          case 'tab':
            buffer.write('\t');
          case 'br' || 'cr':
            buffer.write('\n');
          // Properties hold no text; nested paragraphs are visited separately.
          case 'pPr' || 'rPr' || 'p':
            break;
          default:
            visit(child);
        }
      }
    }

    visit(paragraph);
    return buffer.toString();
  }

  /// A DOCX with one paragraph per line and a page break between [pages].
  static Future<Uint8List> fromPages(List<String> pages) => Isolate.run(() {
        final body = StringBuffer();
        for (final (index, page) in pages.indexed) {
          if (index > 0) {
            body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
          }
          for (final line in page.split('\n')) {
            body.write(
              '<w:p><w:r><w:t xml:space="preserve">'
              '${_escape(line)}</w:t></w:r></w:p>',
            );
          }
        }

        final archive = Archive()
          ..addFile(ArchiveFile.string('[Content_Types].xml', _contentTypes))
          ..addFile(ArchiveFile.string('_rels/.rels', _relationships))
          ..addFile(
            ArchiveFile.string(
              _mainPart,
              '$_xmlHeader<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
              '<w:body>$body<w:sectPr/></w:body></w:document>',
            ),
          );
        return Uint8List.fromList(ZipEncoder().encode(archive));
      });

  static String _escape(String text) => text
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  static const _xmlHeader =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';

  static const _contentTypes = '$_xmlHeader'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '</Types>';

  static const _relationships = '$_xmlHeader'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '</Relationships>';
}
