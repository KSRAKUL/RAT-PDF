import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../data/models/file_record.dart';
import '../errors/app_exception.dart';

/// A file chosen by the user as input for a tool.
class PickedDocument {
  PickedDocument(this.path) : size = File(path).lengthSync();

  final String path;
  final int size;

  String get name => p.basename(path);

  Future<Uint8List> read() async {
    try {
      return await File(path).readAsBytes();
    } on FileSystemException {
      throw AppException('"$name" can no longer be read. Select it again.');
    }
  }
}

/// Opens the system file picker. Returns an empty list when cancelled.
Future<List<PickedDocument>> pickDocuments(
  FileKind kind, {
  bool multiple = false,
}) async {
  final isImage = kind == FileKind.image;
  final result = await FilePicker.platform.pickFiles(
    type: isImage ? FileType.image : FileType.custom,
    allowedExtensions: isImage ? null : kind.extensions,
    allowMultiple: multiple,
    // The default would silently reduce the quality of photos.
    compressionQuality: 0,
  );
  final documents = [
    for (final path in result?.paths.whereType<String>() ?? <String>[])
      PickedDocument(path),
  ];
  // Some file managers ignore the requested type.
  if (!isImage &&
      documents.any((file) => FileKind.fromPath(file.path) != kind)) {
    throw AppException(
      'Select a ${kind.extensions.first.toUpperCase()} file',
    );
  }
  return documents;
}
