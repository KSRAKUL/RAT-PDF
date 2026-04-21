import '../../domain/entities/file_entity.dart';

/// Data model for SQLite file records – maps between entity and database
class FileModel {
  final String id;
  final String name;
  final String path;
  final int size;
  final String type;
  final String? category;
  final String createdAt;
  final String? updatedAt;

  const FileModel({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.type,
    this.category,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from SQLite map
  factory FileModel.fromMap(Map<String, dynamic> map) {
    return FileModel(
      id: map['id'] as String,
      name: map['name'] as String,
      path: map['path'] as String,
      size: map['size'] as int,
      type: map['type'] as String,
      category: map['category'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String?,
    );
  }

  /// Convert to SQLite map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'size': size,
      'type': type,
      'category': category,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convert from domain entity
  factory FileModel.fromEntity(FileEntity entity) {
    return FileModel(
      id: entity.id,
      name: entity.name,
      path: entity.path,
      size: entity.size,
      type: entity.type,
      category: entity.category,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt?.toIso8601String(),
    );
  }

  /// Convert to domain entity
  FileEntity toEntity() {
    return FileEntity(
      id: id,
      name: name,
      path: path,
      size: size,
      type: type,
      category: category,
      createdAt: DateTime.parse(createdAt),
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}
