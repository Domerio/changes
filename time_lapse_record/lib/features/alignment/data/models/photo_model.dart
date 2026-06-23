import 'dart:convert';
import '../../domain/entities/photo.dart';

/// 照片数据模型（用于 SQLite 持久化）
class PhotoModel {
  final String id;
  final String collectionId;
  final String imagePath;
  final String? alignedImagePath;
  final int? alignmentScore;
  final String capturedAt;
  final String? alignmentParamsJson;

  const PhotoModel({
    required this.id,
    required this.collectionId,
    required this.imagePath,
    this.alignedImagePath,
    this.alignmentScore,
    required this.capturedAt,
    this.alignmentParamsJson,
  });

  /// 从 Map (数据库行) 创建
  factory PhotoModel.fromMap(Map<String, dynamic> map) {
    return PhotoModel(
      id: map['id'] as String,
      collectionId: map['collection_id'] as String,
      imagePath: map['image_path'] as String,
      alignedImagePath: map['aligned_image_path'] as String?,
      alignmentScore: map['alignment_score'] as int?,
      capturedAt: map['captured_at'] as String,
      alignmentParamsJson: map['alignment_params_json'] as String?,
    );
  }

  /// 转换为 Map (数据库行)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collection_id': collectionId,
      'image_path': imagePath,
      'aligned_image_path': alignedImagePath,
      'alignment_score': alignmentScore,
      'captured_at': capturedAt,
      'alignment_params_json': alignmentParamsJson,
    };
  }

  /// 从实体创建
  factory PhotoModel.fromEntity(Photo entity) {
    return PhotoModel(
      id: entity.id,
      collectionId: entity.collectionId,
      imagePath: entity.imagePath,
      alignedImagePath: entity.alignedImagePath,
      alignmentScore: entity.alignmentScore,
      capturedAt: entity.capturedAt.toIso8601String(),
      alignmentParamsJson: entity.alignmentParams != null
          ? jsonEncode(_alignmentParamsToMap(entity.alignmentParams!))
          : null,
    );
  }

  /// 转换为实体
  Photo toEntity() {
    return Photo(
      id: id,
      collectionId: collectionId,
      imagePath: imagePath,
      alignedImagePath: alignedImagePath,
      alignmentScore: alignmentScore,
      capturedAt: DateTime.parse(capturedAt),
      alignmentParams: alignmentParamsJson != null
          ? _alignmentParamsFromMap(jsonDecode(alignmentParamsJson!))
          : null,
    );
  }

  /// 将 AlignmentParams 转换为 Map
  static Map<String, dynamic> _alignmentParamsToMap(AlignmentParams params) {
    return {
      'translateX': params.translateX,
      'translateY': params.translateY,
      'rotation': params.rotation,
      'scale': params.scale,
    };
  }

  /// 从 Map 转换为 AlignmentParams
  static AlignmentParams _alignmentParamsFromMap(Map<String, dynamic> map) {
    return AlignmentParams(
      translateX: (map['translateX'] as num).toDouble(),
      translateY: (map['translateY'] as num).toDouble(),
      rotation: (map['rotation'] as num).toDouble(),
      scale: (map['scale'] as num).toDouble(),
    );
  }
}
