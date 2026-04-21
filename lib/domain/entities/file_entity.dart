/// Domain entity representing a file in the system
class FileEntity {
  final String id;
  final String name;
  final String path;
  final int size;
  final String type;
  final String? category;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const FileEntity({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.type,
    this.category,
    required this.createdAt,
    this.updatedAt,
  });

  FileEntity copyWith({
    String? id,
    String? name,
    String? path,
    int? size,
    String? type,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      size: size ?? this.size,
      type: type ?? this.type,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
