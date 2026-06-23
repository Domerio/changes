import 'package:equatable/equatable.dart';

/// 照片实体
/// 代表合集中的一张照片
class Photo extends Equatable {
  final String id;
  final String collectionId;
  final String imagePath;
  final String? alignedImagePath;
  final int? alignmentScore;
  final DateTime capturedAt;
  final AlignmentParams? alignmentParams;

  const Photo({
    required this.id,
    required this.collectionId,
    required this.imagePath,
    this.alignedImagePath,
    this.alignmentScore,
    required this.capturedAt,
    this.alignmentParams,
  });

  /// 创建副本
  Photo copyWith({
    String? id,
    String? collectionId,
    String? imagePath,
    String? alignedImagePath,
    int? alignmentScore,
    DateTime? capturedAt,
    AlignmentParams? alignmentParams,
  }) {
    return Photo(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      imagePath: imagePath ?? this.imagePath,
      alignedImagePath: alignedImagePath ?? this.alignedImagePath,
      alignmentScore: alignmentScore ?? this.alignmentScore,
      capturedAt: capturedAt ?? this.capturedAt,
      alignmentParams: alignmentParams ?? this.alignmentParams,
    );
  }

  /// 是否已对齐
  bool get isAligned => alignedImagePath != null && alignmentScore != null;

  @override
  List<Object?> get props => [
        id,
        collectionId,
        imagePath,
        alignedImagePath,
        alignmentScore,
        capturedAt,
        alignmentParams,
      ];
}

/// 对齐参数实体
/// 存储照片对齐的变换参数
class AlignmentParams extends Equatable {
  final double translateX;  // 水平平移 (0-1 表示百分比)
  final double translateY;  // 垂直平移 (0-1 表示百分比)
  final double rotation;     // 旋转角度 (弧度)
  final double scale;        // 缩放比例

  const AlignmentParams({
    this.translateX = 0.0,
    this.translateY = 0.0,
    this.rotation = 0.0,
    this.scale = 1.0,
  });

  /// 创建副本
  AlignmentParams copyWith({
    double? translateX,
    double? translateY,
    double? rotation,
    double? scale,
  }) {
    return AlignmentParams(
      translateX: translateX ?? this.translateX,
      translateY: translateY ?? this.translateY,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
    );
  }

  @override
  List<Object?> get props => [translateX, translateY, rotation, scale];
}
