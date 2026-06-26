import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../alignment/domain/entities/photo.dart';
import '../../../alignment/domain/repositories/photo_repository.dart';
import '../../domain/entities/video_config.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/constants/app_constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 延时视频生成页面
class VideoGenerationPage extends StatefulWidget {
  final String collectionId;

  const VideoGenerationPage({
    super.key,
    required this.collectionId,
  });

  @override
  State<VideoGenerationPage> createState() => _VideoGenerationPageState();
}

class _VideoGenerationPageState extends State<VideoGenerationPage> {
  List<Photo> _photos = [];
  bool _isLoading = true;

  // 视频生成配置
  int _frameRate = AppConstants.defaultFrameRate;
  VideoResolution _resolution = VideoResolution.hd1080p;
  String? _musicPath;

  // 生成状态
  bool _isGenerating = false;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final photoRepository = context.read<PhotoRepository>();
    final photos = await photoRepository.getPhotosByCollectionId(widget.collectionId);

    if (mounted) {
      setState(() {
        _photos = photos;
        _isLoading = false;
      });
    }
  }

  Future<void> _generateVideo() async {
    if (_photos.length < AppConstants.minPhotosForVideo) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('至少需要 ${AppConstants.minPhotosForVideo} 张照片才能生成视频'),
        ),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _progress = 0.0;
    });

    // 模拟视频生成过程
    // 实际应用中应该使用 ffmpeg_kit_flutter 生成视频
    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        setState(() => _progress = i / 100);
      }
    }

    if (mounted) {
      setState(() => _isGenerating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('视频生成完成！')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('生成延时视频'),
      ),
      body: Column(
        children: [
          // 照片预览区域
          Container(
            height: 200,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: _buildPreviewStrip(),
          ),

          // 配置选项
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // 帧率选择
                _buildOptionSection(
                  title: '帧率 (FPS)',
                  subtitle: '每秒显示的图片数量',
                  child: Wrap(
                    spacing: 8,
                    children: [5, 10, 15, 24, 30].map((fps) {
                      return ChoiceChip(
                        label: Text('$fps'),
                        selected: _frameRate == fps,
                        onSelected: (selected) {
                          if (selected) setState(() => _frameRate = fps);
                        },
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // 分辨率选择
                _buildOptionSection(
                  title: '分辨率',
                  subtitle: '视频的清晰度',
                  child: Wrap(
                    spacing: 8,
                    children: VideoResolution.values.map((res) {
                      return ChoiceChip(
                        label: Text(res.label),
                        selected: _resolution == res,
                        onSelected: (selected) {
                          if (selected) setState(() => _resolution = res);
                        },
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // 背景音乐选择
                _buildOptionSection(
                  title: '背景音乐',
                  subtitle: _musicPath == null ? '无音乐' : '已选择音乐',
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: 打开音乐选择器
                      setState(() => _musicPath = 'sample_music.mp3');
                    },
                    icon: const Icon(Icons.music_note),
                    label: Text(_musicPath == null ? '添加音乐' : '更换音乐'),
                  ),
                ),

                const SizedBox(height: 24),

                // 生成预估信息
                _buildEstimateInfo(),
              ],
            ),
          ),

          // 生成按钮或进度条
          _buildBottomSection(),
        ],
      ),
    );
  }

  /// 构建预览条
  Widget _buildPreviewStrip() {
    final previewPhotos = _photos.take(5).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          ...previewPhotos.map((photo) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(Icons.photo_outlined, color: Colors.grey),
                ),
              ),
            );
          }),
          if (_photos.length > 5)
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '+${_photos.length - 5}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 构建选项区块
  Widget _buildOptionSection({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  /// 构建预估信息
  Widget _buildEstimateInfo() {
    final duration = _photos.length / _frameRate;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('照片数量'),
              Text('${_photos.length} 张'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('预计时长'),
              Text('${duration.toStringAsFixed(1)} 秒'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('分辨率'),
              Text(_resolution.label),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建底部区域
  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (_isGenerating) ...[
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 8),
            Text(
              '正在生成视频... ${(_progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else
            ElevatedButton(
              onPressed: _photos.length >= AppConstants.minPhotosForVideo
                  ? _generateVideo
                  : null,
              child: const Text('生成延时视频'),
            ),
        ],
      ),
    );
  }
}
