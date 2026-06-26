import 'package:equatable/equatable.dart';
import '../../../../core/constants/enums.dart';

/// 视频生成配置实体
class VideoConfig extends Equatable {
  final int frameRate;
  final VideoResolution resolution;
  final String? musicPath;
  final String outputPath;

  const VideoConfig({
    required this.frameRate,
    required this.resolution,
    this.musicPath,
    required this.outputPath,
  });

  /// 创建副本
  VideoConfig copyWith({
    int? frameRate,
    VideoResolution? resolution,
    String? musicPath,
    String? outputPath,
  }) {
    return VideoConfig(
      frameRate: frameRate ?? this.frameRate,
      resolution: resolution ?? this.resolution,
      musicPath: musicPath ?? this.musicPath,
      outputPath: outputPath ?? this.outputPath,
    );
  }

  @override
  List<Object?> get props => [frameRate, resolution, musicPath, outputPath];
}

/// 视频生成进度实体
class VideoGenerationProgress extends Equatable {
  final int currentFrame;
  final int totalFrames;
  final double percentage;
  final bool isCompleted;
  final String? errorMessage;

  const VideoGenerationProgress({
    required this.currentFrame,
    required this.totalFrames,
    required this.percentage,
    this.isCompleted = false,
    this.errorMessage,
  });

  const VideoGenerationProgress.initial()
      : currentFrame = 0,
        totalFrames = 0,
        percentage = 0.0,
        isCompleted = false,
        errorMessage = null;

  /// 创建副本
  VideoGenerationProgress copyWith({
    int? currentFrame,
    int? totalFrames,
    double? percentage,
    bool? isCompleted,
    String? errorMessage,
  }) {
    return VideoGenerationProgress(
      currentFrame: currentFrame ?? this.currentFrame,
      totalFrames: totalFrames ?? this.totalFrames,
      percentage: percentage ?? this.percentage,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentFrame,
        totalFrames,
        percentage,
        isCompleted,
        errorMessage,
      ];
}
