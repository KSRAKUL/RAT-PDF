import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/pdf_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/file_picking.dart';
import '../../core/utils/file_utils.dart';
import '../../core/widgets/tool_state.dart';
import '../../data/models/file_record.dart';
import '../../providers/file_library_provider.dart';

/// For tools that change one PDF: holds the file and saves the result.
mixin SinglePdfState<T extends ConsumerStatefulWidget> on ToolState<T> {
  PickedDocument? file;
  Uint8List? bytes;
  int pageCount = 0;

  String? get pageLabel =>
      pageCount == 0 ? null : '$pageCount ${pageCount == 1 ? 'page' : 'pages'}';

  /// Lets the user pick a PDF and checks that it can be edited.
  Future<void> pickPdf() async {
    final files = await pick(FileKind.pdf);
    if (files.isEmpty) return;
    await runTask('Opening', () async {
      final data = await files.first.read();
      final pages = await PdfService.pageCount(data);
      file = files.first;
      bytes = data;
      pageCount = pages;
    });
  }

  Future<FileRecord> savePdf(Uint8List output, String suffix) =>
      ref.read(fileLibraryProvider.notifier).save(
            folder: StorageFolder.pdfs,
            name: FileUtils.derivedName(file!.path, suffix),
            extension: 'pdf',
            bytes: output,
            category: suffix,
          );
}
