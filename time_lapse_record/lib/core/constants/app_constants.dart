/// 应用常量配置
class AppConstants {
  AppConstants._();

  // 应用信息
  static const String appName = '时间变化记录';
  static const String appVersion = '1.0.0';

  // 合集限制
  static const int maxCollectionsFree = 3;        // 免费版最大合集数
  static const int maxPhotosPerCollectionFree = 50; // 免费版每合集最大照片数
  static const int maxPhotosPerCollection = 1000;   // 每合集最大照片数

  // 对齐评分阈值
  static const int minAlignmentScore = 60;  // 最低对齐评分
  static const int goodAlignmentScore = 80; // 良好对齐评分

  // 堆栈显示限制
  static const int maxStackPhotos = 10;  // 堆栈模式最多显示照片数

  // 视频生成限制
  static const int minPhotosForVideo = 3;   // 生成视频最少照片数
  static const int maxVideoDurationMinutes = 5; // 视频最大时长（分钟）
  static const int minFrameRate = 1;   // 最小帧率
  static const int maxFrameRate = 30;  // 最大帧率
  static const int defaultFrameRate = 15; // 默认帧率

  // 参考帧透明度范围
  static const double minReferenceOpacity = 0.1;
  static const double maxReferenceOpacity = 0.9;
  static const double defaultReferenceOpacity = 0.5;

  // 手动微调范围限制
  static const double maxAdjustmentRange = 0.2; // ±20%

  // 数据库配置
  static const String databaseName = 'time_lapse_record.db';
  static const int databaseVersion = 1;

  // 照片存储目录
  static const String photosDirectory = 'photos';
  static const String alignedPhotosDirectory = 'aligned_photos';
  static const String videosDirectory = 'videos';
  static const String thumbnailsDirectory = 'thumbnails';

  // 时间格式
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm:ss';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
}
