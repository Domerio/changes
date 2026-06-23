/// 合集类型枚举
/// 支持多种时间变化记录场景
enum CollectionType {
  /// 植物生长记录
  plantGrowth('植物生长', '🌱'),

  /// 正畸效果追踪
  orthodontics('正畸效果', '😁'),

  /// 健身记录
  fitness('健身记录', '💪'),

  /// 装修进度
  renovation('装修进度', '🏠'),

  /// 宠物成长
  petGrowth('宠物成长', '🐾'),

  /// 减肥记录
  weightLoss('减肥记录', '⚖️'),

  /// 自定义类型
  custom('自定义', '📷');

  final String label;
  final String emoji;

  const CollectionType(this.label, this.emoji);

  /// 根据字符串值获取枚举
  static CollectionType fromString(String value) {
    return CollectionType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => CollectionType.custom,
    );
  }
}

/// 基准线类型枚举
enum BaselineType {
  /// 网格线
  grid('网格'),

  /// 轮廓线
  contour('轮廓线'),

  /// 参考图叠加
  reference('参考图');

  final String label;

  const BaselineType(this.label);

  /// 根据字符串值获取枚举
  static BaselineType fromString(String value) {
    return BaselineType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => BaselineType.grid,
    );
  }
}

/// 网格密度枚举
enum GridDensity {
  density3x3('3x3', 3),
  density4x4('4x4', 4),
  density5x5('5x5', 5);

  final String label;
  final int value;

  const GridDensity(this.label, this.value);

  /// 根据字符串值获取枚举
  static GridDensity fromString(String value) {
    return GridDensity.values.firstWhere(
      (density) => density.name == value,
      orElse: () => GridDensity.density3x3,
    );
  }
}

/// 视频分辨率枚举
enum VideoResolution {
  hd720p('720p', 1280, 720),
  hd1080p('1080p', 1920, 1080);

  final String label;
  final int width;
  final int height;

  const VideoResolution(this.label, this.width, this.height);

  /// 根据字符串值获取枚举
  static VideoResolution fromString(String value) {
    return VideoResolution.values.firstWhere(
      (resolution) => resolution.name == value,
      orElse: () => VideoResolution.hd1080p,
    );
  }
}

/// 提醒频率枚举
enum ReminderFrequency {
  daily('每天', 1),
  weekly('每周', 7),
  monthly('每月', 30);

  final String label;
  final int days;

  const ReminderFrequency(this.label, this.days);

  /// 根据字符串值获取枚举
  static ReminderFrequency fromString(String value) {
    return ReminderFrequency.values.firstWhere(
      (frequency) => frequency.name == value,
      orElse: () => ReminderFrequency.weekly,
    );
  }
}
