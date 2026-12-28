import 'package:path/path.dart' as p;

/// Broad file type, stored by [name] in the database.
enum FileKind {
  pdf('PDF', ['pdf']),
  image('Image', ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif']),
  text('Text', ['txt']),
  word('Word', ['docx']),
  other('File', []);

  const FileKind(this.label, this.extensions);

  final String label;
  final List<String> extensions;

  static FileKind fromPath(String path) {
    final extension = p.extension(path).replaceFirst('.', '').toLowerCase();
    return values.firstWhere(
      (kind) => kind.extensions.contains(extension),
      orElse: () => other,
    );
  }
}

/// A file created by RatPDF.
class FileRecord {
  const FileRecord({
    required this.id,
    required this.path,
    required this.size,
    required this.category,
    required this.createdAt,
    this.updatedAt,
  });

  factory FileRecord.fromMap(Map<String, Object?> map) => FileRecord(
        id: map['id']! as String,
        path: map['path']! as String,
        size: map['size']! as int,
        category: map['category'] as String? ?? '',
        createdAt: DateTime.parse(map['created_at']! as String),
        updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? ''),
      );

  final String id;
  final String path;
  final int size;

  /// What produced the file, for example "merged" or "scanned".
  final String category;
  final DateTime createdAt;
  final DateTime? updatedAt;

  String get name => p.basename(path);
  FileKind get kind => FileKind.fromPath(path);

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'path': path,
        'size': size,
        'type': kind.name,
        'category': category,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  FileRecord movedTo(String newPath) => FileRecord(
        id: id,
        path: newPath,
        size: size,
        category: category,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}
