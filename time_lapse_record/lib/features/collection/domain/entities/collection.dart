import 'package:equatable/equatable.dart';
import '../../../../core/constants/enums.dart';

/// 合集实体
/// 代表一个时间变化记录合集
class Collection extends Equatable {
  final String id;
  final String title;
  final CollectionType type;
  final String? coverImagePath;
  final int photoCount;
  final BaselineTemplate? baselineTemplate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Collection({
    required this.id,
    required this.title,
    required this.type,
    this.coverImagePath,
    this.photoCount = 0,
    this.baselineTemplate,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 创建副本
  Collection copyWith({
    String? id,
    String? title,
    CollectionType? type,
    String? coverImagePath,
    int? photoCount,
    BaselineTemplate? baselineTemplate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Collection(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      photoCount: photoCount ?? this.photoCount,
      baselineTemplate: baselineTemplate ?? this.baselineTemplate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        coverImagePath,
        photoCount,
        baselineTemplate,
        createdAt,
        updatedAt,
      ];
}

/// 基准线模板实体
/// 用于引导式拍照的基准线配置
class BaselineTemplate extends Equatable {
  final String id;
  final CollectionType type;
  final BaselineType baselineType;
  final GridDensity gridDensity;
  final double opacity;
  final String? contourPath;

  const BaselineTemplate({
    required this.id,
    required this.type,
    required this.baselineType,
    this.gridDensity = GridDensity.density3x3,
    this.opacity = 0.5,
    this.contourPath,
  });

  /// 创建副本
  BaselineTemplate copyWith({
    String? id,
    CollectionType? type,
    BaselineType? baselineType,
    GridDensity? gridDensity,
    double? opacity,
    String? contourPath,
  }) {
    return BaselineTemplate(
      id: id ?? this.id,
      type: type ?? this.type,
      baselineType: baselineType ?? this.baselineType,
      gridDensity: gridDensity ?? this.gridDensity,
      opacity: opacity ?? this.opacity,
      contourPath: contourPath ?? this.contourPath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        baselineType,
        gridDensity,
        opacity,
        contourPath,
      ];
}
