import 'dart:convert';
import '../../domain/entities/collection.dart';
import '../../../../core/constants/enums.dart';

/// 合集数据模型（用于 SQLite 持久化）
class CollectionModel {
  final String id;
  final String title;
  final String type;
  final String? coverImagePath;
  final int photoCount;
  final String? baselineTemplateJson;
  final String createdAt;
  final String updatedAt;

  const CollectionModel({
    required this.id,
    required this.title,
    required this.type,
    this.coverImagePath,
    this.photoCount = 0,
    this.baselineTemplateJson,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 从 Map (数据库行) 创建
  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      type: map['type'] as String,
      coverImagePath: map['cover_image_path'] as String?,
      photoCount: map['photo_count'] as int? ?? 0,
      baselineTemplateJson: map['baseline_template_json'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// 转换为 Map (数据库行)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'cover_image_path': coverImagePath,
      'photo_count': photoCount,
      'baseline_template_json': baselineTemplateJson,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// 从实体创建
  factory CollectionModel.fromEntity(Collection entity) {
    return CollectionModel(
      id: entity.id,
      title: entity.title,
      type: entity.type.name,
      coverImagePath: entity.coverImagePath,
      photoCount: entity.photoCount,
      baselineTemplateJson: entity.baselineTemplate != null
          ? jsonEncode(_baselineTemplateToMap(entity.baselineTemplate!))
          : null,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// 转换为实体
  Collection toEntity() {
    return Collection(
      id: id,
      title: title,
      type: CollectionType.fromString(type),
      coverImagePath: coverImagePath,
      photoCount: photoCount,
      baselineTemplate: baselineTemplateJson != null
          ? _baselineTemplateFromMap(jsonDecode(baselineTemplateJson!))
          : null,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  /// 将 BaselineTemplate 转换为 Map
  static Map<String, dynamic> _baselineTemplateToMap(BaselineTemplate template) {
    return {
      'id': template.id,
      'type': template.type.name,
      'baselineType': template.baselineType.name,
      'gridDensity': template.gridDensity.name,
      'opacity': template.opacity,
      'contourPath': template.contourPath,
    };
  }

  /// 从 Map 转换为 BaselineTemplate
  static BaselineTemplate _baselineTemplateFromMap(Map<String, dynamic> map) {
    return BaselineTemplate(
      id: map['id'] as String,
      type: CollectionType.fromString(map['type'] as String),
      baselineType: BaselineType.fromString(map['baselineType'] as String),
      gridDensity: GridDensity.fromString(map['gridDensity'] as String),
      opacity: (map['opacity'] as num).toDouble(),
      contourPath: map['contourPath'] as String?,
    );
  }
}
