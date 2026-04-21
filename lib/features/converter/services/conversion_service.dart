import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart' as xml;
import 'package:uuid/uuid.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/database_service.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/models/file_model.dart';

/// Supported source/target formats
enum ConvertFormat {
  pdf('PDF', 'pdf'),
  image('Image', 'jpg'),
  text('Text', 'txt'),
  word('Word', 'docx');

  final String label;
  final String ext;
  const ConvertFormat(this.label, this.ext);
}

/// Defines a conversion route: source → target
class ConversionRoute {
  final ConvertFormat source;
  final ConvertFormat target;
  final String description;
  final bool available;

  const ConversionRoute({
    required this.source,
    required this.target,
    required this.description,
    this.available = true,
  });

  String get label => '${source.label} → ${target.label}';
}

/// Service handling all file conversion operations
class ConversionService {
  static final ConversionService instance = ConversionService._();
  ConversionService._();

  /// All supported conversion routes
  static const List<ConversionRoute> routes = [
    ConversionRoute(
      source: ConvertFormat.image,
      target: ConvertFormat.pdf,
      description: 'Convert JPG, PNG, or WebP images to PDF',
    ),
    ConversionRoute(
      source: ConvertFormat.text,
      target: ConvertFormat.pdf,
      description: 'Convert text files to PDF',
    ),
    ConversionRoute(
      source: ConvertFormat.word,
      target: ConvertFormat.pdf,
      description: 'Extract text from Word documents and create PDF',
    ),
    ConversionRoute(
      source: ConvertFormat.pdf,
      target: ConvertFormat.image,
      description: 'Render each PDF page as a PNG image',
    ),
    ConversionRoute(
      source: ConvertFormat.pdf,
      target: ConvertFormat.text,
      description: 'Extract text content from PDF',
    ),
    ConversionRoute(
      source: ConvertFormat.pdf,
      target: ConvertFormat.pdf,
      description: 'Merge multiple PDFs into one',
    ),
    // Coming soon
    ConversionRoute(
      source: ConvertFormat.pdf,
      target: ConvertFormat.word,
      description: 'Coming soon — requires cloud processing',
      available: false,
    ),
  ];

  /// Get valid target formats for a source
  static List<ConversionRoute> getRoutesForSource(ConvertFormat source) {
    return routes.where((r) => r.source == source).toList();
  }

  // ─── Convert: Image → PDF ───

  Future<String?> imagesToPdf(
    List<String> imagePaths, {
    String? outputName,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final name =
          outputName ?? FileUtils.generateFileName('converted', 'pdf');
      final outputPath = '${StorageService.instance.pdfsPath}/$name';

      debugPrint('[Conv] imagesToPdf: ${imagePaths.length} images');

      final pdf = pw.Document();

      for (int i = 0; i < imagePaths.length; i++) {
        final imageFile = File(imagePaths[i]);
        if (!await imageFile.exists()) continue;

        final imageBytes = await imageFile.readAsBytes();
        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: pw.EdgeInsets.zero,
            build: (context) =>
                pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
          ),
        );

        onProgress?.call((i + 1) / imagePaths.length * 0.8);
      }

      final bytes = await pdf.save();
      final outputFile = File(outputPath);
      await outputFile.create(recursive: true);
      await outputFile.writeAsBytes(bytes);
      onProgress?.call(0.9);

      await _trackFile(name, outputPath, 'pdf', 'converted');
      onProgress?.call(1.0);
      return outputPath;
    } catch (e, stack) {
      debugPrint('[Conv] ERROR imagesToPdf: $e\n$stack');
      return null;
    }
  }

  // ─── Convert: Text → PDF ───

  Future<String?> textToPdf(
    String text, {
    String? outputName,
  }) async {
    try {
      final name =
          outputName ?? FileUtils.generateFileName('text_document', 'pdf');
      final outputPath = '${StorageService.instance.pdfsPath}/$name';

      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (context) => [
            pw.Text(text, style: const pw.TextStyle(fontSize: 12)),
          ],
        ),
      );

      final bytes = await pdf.save();
      final outputFile = File(outputPath);
      await outputFile.create(recursive: true);
      await outputFile.writeAsBytes(bytes);

      await _trackFile(name, outputPath, 'pdf', 'converted');
      return outputPath;
    } catch (e, stack) {
      debugPrint('[Conv] ERROR textToPdf: $e\n$stack');
      return null;
    }
  }

  // ─── Convert: Merge PDFs ───

  Future<String?> mergePdfs(
    List<String> pdfPaths, {
    String? outputName,
  }) async {
    try {
      final name =
          outputName ?? FileUtils.generateFileName('merged', 'pdf');
      final outputPath = '${StorageService.instance.pdfsPath}/$name';

      debugPrint('[Conv] mergePdfs: ${pdfPaths.length} files');

      final mergedPdf = pw.Document();

      for (final pdfPath in pdfPaths) {
        final file = File(pdfPath);
        if (!await file.exists()) continue;
        final bytes = await file.readAsBytes();
        final image = pw.MemoryImage(bytes);

        mergedPdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (context) =>
                pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
          ),
        );
      }

      final mergedBytes = await mergedPdf.save();
      final outputFile = File(outputPath);
      await outputFile.create(recursive: true);
      await outputFile.writeAsBytes(mergedBytes);

      await _trackFile(name, outputPath, 'pdf', 'merged');
      return outputPath;
    } catch (e, stack) {
      debugPrint('[Conv] ERROR mergePdfs: $e\n$stack');
      return null;
    }
  }

  // ─── Convert: PDF → Images (via printing package Printing.raster) ───

  Future<List<String>> pdfToImages(
    String pdfPath, {
    void Function(double progress)? onProgress,
  }) async {
    final results = <String>[];

    try {
      final pdfFile = File(pdfPath);
      final bytes = await pdfFile.readAsBytes();

      debugPrint('[Conv] pdfToImages: rasterizing with Printing.raster');

      // Save to Pictures/RatPDF so images appear in the phone's gallery
      final galleryDir = Directory('/storage/emulated/0/Pictures/RatPDF');
      if (!await galleryDir.exists()) {
        await galleryDir.create(recursive: true);
      }

      // Fallback to the app's own images directory if gallery path fails
      final saveDir = await galleryDir.exists()
          ? galleryDir.path
          : StorageService.instance.imagesPath;

      int pageIndex = 0;

      // Use Printing.raster to render each page as an image
      await for (final page in Printing.raster(bytes, dpi: 300)) {
        pageIndex++;
        final pngBytes = await page.toPng();

        final name = FileUtils.generateFileName('page_$pageIndex', 'png');
        final outputPath = '$saveDir/$name';

        final outputFile = File(outputPath);
        await outputFile.create(recursive: true);
        await outputFile.writeAsBytes(pngBytes);

        // Notify Android MediaStore so the image appears in Gallery
        await _scanMediaFile(outputPath);

        await _trackFile(name, outputPath, 'image', 'converted');
        results.add(outputPath);

        onProgress?.call(pageIndex / 10); // approximate progress
      }

      debugPrint('[Conv] pdfToImages complete: ${results.length} images saved to gallery');
    } catch (e, stack) {
      debugPrint('[Conv] ERROR pdfToImages: $e\n$stack');
    }

    return results;
  }

  /// Notify Android MediaStore about a new file so it shows in Gallery / Files app
  Future<void> _scanMediaFile(String path) async {
    try {
      const channel = MethodChannel('com.ratpdf/media_scanner');
      await channel.invokeMethod('scanFile', {'path': path});
    } catch (e) {
      // Fallback: just log — on older Android or if channel isn't set up
      debugPrint('[Conv] MediaScanner fallback for: $path');
    }
  }

  // ─── Convert: PDF → Text ───

  Future<String?> pdfToText(
    String pdfPath, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      debugPrint('[Conv] pdfToText: $pdfPath');

      // Basic text extraction from PDF bytes
      final pdfFile = File(pdfPath);
      final bytes = await pdfFile.readAsBytes();
      final text = _extractTextFromPdfBytes(bytes);

      if (text.isEmpty) {
        return null; // No text found (scanned PDF)
      }

      // Save as text file
      final name = FileUtils.generateFileName('extracted', 'txt');
      final outputPath =
          '${StorageService.instance.documentsPath}/$name';

      final outputFile = File(outputPath);
      await outputFile.create(recursive: true);
      await outputFile.writeAsString(text);

      await _trackFile(name, outputPath, 'text', 'converted');
      onProgress?.call(1.0);
      return outputPath;
    } catch (e, stack) {
      debugPrint('[Conv] ERROR pdfToText: $e\n$stack');
      return null;
    }
  }

  /// Basic PDF text extraction by parsing raw PDF stream objects
  String _extractTextFromPdfBytes(Uint8List bytes) {
    try {
      final content = String.fromCharCodes(bytes);
      final buffer = StringBuffer();

      // Find text between BT and ET markers (PDF text objects)
      final btEtRegex = RegExp(r'BT\s*(.*?)\s*ET', dotAll: true);
      final matches = btEtRegex.allMatches(content);

      for (final match in matches) {
        final block = match.group(1) ?? '';

        // Extract text from Tj operator (show string)
        final tjRegex = RegExp(r'\((.*?)\)\s*Tj', dotAll: true);
        for (final tj in tjRegex.allMatches(block)) {
          buffer.write(tj.group(1));
          buffer.write(' ');
        }

        // Extract text from TJ operator (show strings with positioning)
        final tjArrayRegex = RegExp(r'\[(.*?)\]\s*TJ', dotAll: true);
        for (final tja in tjArrayRegex.allMatches(block)) {
          final inner = tja.group(1) ?? '';
          final stringRegex = RegExp(r'\((.*?)\)');
          for (final s in stringRegex.allMatches(inner)) {
            buffer.write(s.group(1));
          }
          buffer.write(' ');
        }
      }

      return buffer.toString().trim();
    } catch (e) {
      debugPrint('[Conv] Text extraction fallback failed: $e');
      return '';
    }
  }

  // ─── Convert: DOCX → PDF ───

  Future<String?> docxToPdf(
    String docxPath, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      debugPrint('[Conv] docxToPdf: $docxPath');

      // DOCX is a ZIP archive containing XML
      final docxFile = File(docxPath);
      final bytes = await docxFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      onProgress?.call(0.3);

      // Extract text from word/document.xml
      String extractedText = '';
      for (final file in archive) {
        if (file.name == 'word/document.xml') {
          final content = String.fromCharCodes(file.content as List<int>);
          final document = xml.XmlDocument.parse(content);

          // Extract all text nodes from <w:t> elements
          final textNodes = document.findAllElements('w:t');
          final textBuffer = StringBuffer();
          String? lastParent;

          for (final node in textNodes) {
            // Detect paragraph boundaries
            final parentP = node.ancestors
                .where((e) => e is xml.XmlElement && e.name.local == 'p')
                .firstOrNull;
            final parentId = parentP?.hashCode.toString();

            if (lastParent != null && lastParent != parentId) {
              textBuffer.writeln(); // New paragraph
            }
            lastParent = parentId;
            textBuffer.write(node.innerText);
          }

          extractedText = textBuffer.toString().trim();
          break;
        }
      }

      onProgress?.call(0.6);

      if (extractedText.isEmpty) {
        return null;
      }

      // Convert extracted text to PDF
      final result = await textToPdf(extractedText);
      onProgress?.call(1.0);
      return result;
    } catch (e, stack) {
      debugPrint('[Conv] ERROR docxToPdf: $e\n$stack');
      return null;
    }
  }

  // ─── Helper ───

  Future<void> _trackFile(
      String name, String path, String type, String category) async {
    final file = File(path);
    final size = await file.length();
    await DatabaseService.instance.insertFile(
      FileModel(
        id: const Uuid().v4(),
        name: name,
        path: path,
        size: size,
        type: type,
        category: category,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }
}
