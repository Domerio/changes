import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'dart:async';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/image_processing_service.dart';
import '../../domain/entities/photo.dart';
import '../../domain/repositories/photo_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 照片对齐页面
/// 显示基准照片（半透明）和当前照片叠加，支持手动微调对齐参数
class AlignmentPage extends StatefulWidget {
  final String collectionId;
  final String? photoId;

  const AlignmentPage({
    super.key,
    required this.collectionId,
    this.photoId,
  });

  @override
  State<AlignmentPage> createState() => _AlignmentPageState();
}

class _AlignmentPageState extends State<AlignmentPage> {
  Photo? _baselinePhoto;
  Photo? _currentPhoto;
  bool _isLoading = true;
  bool _isCalculatingScore = false;

  // 对齐参数
  double _translateX = 0.0;
  double _translateY = 0.0;
  double _rotation = 0.0;
  double _scale = 1.0;

  // 对齐评分
  int _alignmentScore = 0;
  // 当前照片透明度（基准照片固定在底部，50%透明度）
  double _currentPhotoOpacity = 0.7;

  // 防抖计时器
  Timer? _scoreDebounceTimer;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  /// 加载基准照片和当前照片
  Future<void> _loadPhotos() async {
    final photoRepository = context.read<PhotoRepository>();

    // 加载合集所有照片
    final photos = await photoRepository.getPhotosByCollectionId(widget.collectionId);

    if (photos.isEmpty) {
      setState(() {
        _baselinePhoto = null;
        _currentPhoto = null;
        _isLoading = false;
      });
      return;
    }

    // 过滤掉文件已不存在的照片（可能被外部删除）
    final validPhotos = photos.where((p) => File(p.imagePath).existsSync()).toList();

    if (validPhotos.isEmpty) {
      setState(() {
        _baselinePhoto = null;
        _currentPhoto = null;
        _isLoading = false;
      });
      return;
    }

    // 第一张照片作为基准
    final baseline = validPhotos.first;

    // 当前照片：如果有指定 photoId 就用那一张，否则用最后一张
    Photo? current;
    if (widget.photoId != null) {
      current = await photoRepository.getPhotoById(widget.photoId!);
      // 确保当前照片也有效
      if (current != null && !File(current.imagePath).existsSync()) {
        current = validPhotos.last;
      }
    } else {
      current = validPhotos.last;
    }

    if (mounted) {
      setState(() {
        _baselinePhoto = baseline;
        _currentPhoto = current;
        _isLoading = false;

        // 如果当前照片已有对齐参数，加载它们
        if (current?.alignmentParams != null) {
          _translateX = current!.alignmentParams!.translateX;
          _translateY = current.alignmentParams!.translateY;
          _rotation = current.alignmentParams!.rotation;
          _scale = current.alignmentParams!.scale;
        }

        _calculateAlignmentScore();
      });
    }
  }

  /// 计算对齐评分（使用轮廓检测）
  Future<void> _calculateAlignmentScore() async {
    if (_baselinePhoto == null || _currentPhoto == null) return;

    setState(() => _isCalculatingScore = true);

    final score = await ImageProcessingService.calculateAlignmentScore(
      baselinePath: _baselinePhoto!.imagePath,
      currentPath: _currentPhoto!.imagePath,
      translateX: _translateX,
      translateY: _translateY,
      rotation: _rotation,
      scale: _scale,
    );

    if (mounted) {
      setState(() {
        _alignmentScore = score;
        _isCalculatingScore = false;
      });
    }
  }

  /// 防抖触发评分计算
  void _scheduleScoreCalculation() {
    _scoreDebounceTimer?.cancel();
    _scoreDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _calculateAlignmentScore();
    });
  }

  @override
  void dispose() {
    _scoreDebounceTimer?.cancel();
    super.dispose();
  }

  /// 重置所有调整
  void _resetAdjustments() {
    _scoreDebounceTimer?.cancel();
    setState(() {
      _translateX = 0.0;
      _translateY = 0.0;
      _rotation = 0.0;
      _scale = 1.0;
      _currentPhotoOpacity = 0.7;
    });
    _calculateAlignmentScore();
  }

  /// 保存对齐参数
  Future<void> _saveAlignment() async {
    if (_currentPhoto == null) return;

    final photoRepository = context.read<PhotoRepository>();
    final updatedPhoto = _currentPhoto!.copyWith(
      alignmentScore: _alignmentScore,
      alignmentParams: AlignmentParams(
        translateX: _translateX,
        translateY: _translateY,
        rotation: _rotation,
        scale: _scale,
      ),
    );

    await photoRepository.updatePhoto(updatedPhoto);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('对齐参数已保存')),
      );
      context.pop();
    }
  }

  /// 打开裁剪页面
  void _openCropPage(BuildContext context) {
    if (_currentPhoto == null) return;

    context.push(
      '/collection/${widget.collectionId}/crop'
      '?imagePath=${Uri.encodeComponent(_currentPhoto!.imagePath)}'
      '&photoId=${_currentPhoto!.id}',
    ).then((result) {
      // 裁剪返回后，如果成功，刷新照片
      if (result == true && mounted) {
        // 清除图像缓存，强制重新加载
        if (_currentPhoto != null) {
          _clearImageCache(_currentPhoto!.imagePath);
        }
        _loadPhotos();
      }
    });
  }

  /// 清除指定文件的图像缓存
  void _clearImageCache(String path) {
    PaintingBinding.instance.imageCache.evict(FileImage(File(path)));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentPhoto == null || _baselinePhoto == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('照片对齐')),
        body: const Center(child: Text('没有可对齐的照片')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('照片对齐'),
        actions: [
          TextButton(
            onPressed: _resetAdjustments,
            child: const Text('重置'),
          ),
          TextButton(
            onPressed: () => _openCropPage(context),
            child: const Text('裁剪'),
          ),
          TextButton(
            onPressed: _saveAlignment,
            child: const Text('保存'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 照片预览区域 - 基准照片（半透明）+ 当前照片叠加
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildPhotoPreview(),
              ),
            ),
          ),

          // 对齐评分
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '对齐评分: ',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_isCalculatingScore)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else ...[
                  Text(
                    '$_alignmentScore',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getAlignmentScoreColor(_alignmentScore),
                    ),
                  ),
                  const Text(' / 100'),
                  if (_alignmentScore < AppConstants.minAlignmentScore)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        '(需重新拍摄)',
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),

          // 控制面板
          Container(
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
                // 当前照片透明度
                _buildSlider(
                  label: '当前透明度',
                  value: _currentPhotoOpacity,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (value) {
                    setState(() => _currentPhotoOpacity = value);
                  },
                ),

                // 水平平移
                _buildSlider(
                  label: '水平平移',
                  value: _translateX,
                  min: -AppConstants.maxAdjustmentRange,
                  max: AppConstants.maxAdjustmentRange,
                  onChanged: (value) {
                    setState(() {
                      _translateX = value;
                    });
                    _scheduleScoreCalculation();
                  },
                ),

                // 垂直平移
                _buildSlider(
                  label: '垂直平移',
                  value: _translateY,
                  min: -AppConstants.maxAdjustmentRange,
                  max: AppConstants.maxAdjustmentRange,
                  onChanged: (value) {
                    setState(() {
                      _translateY = value;
                    });
                    _scheduleScoreCalculation();
                  },
                ),

                // 旋转
                _buildSlider(
                  label: '旋转',
                  value: _rotation,
                  min: -0.2,
                  max: 0.2,
                  onChanged: (value) {
                    setState(() {
                      _rotation = value;
                    });
                    _scheduleScoreCalculation();
                  },
                ),

                // 缩放
                _buildSlider(
                  label: '缩放',
                  value: _scale,
                  min: 0.8,
                  max: 1.2,
                  onChanged: (value) {
                    setState(() {
                      _scale = value;
                    });
                    _scheduleScoreCalculation();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建照片预览 - 基准照片在底部，当前照片在上层
  Widget _buildPhotoPreview() {
    final baselineFile = File(_baselinePhoto!.imagePath);
    final currentFile = File(_currentPhoto!.imagePath);

    // 使用文件修改时间作为 key，强制刷新缓存
    final baselineKey = baselineFile.existsSync()
        ? ValueKey('${_baselinePhoto!.imagePath}-${baselineFile.lastModifiedSync().millisecondsSinceEpoch}')
        : null;
    final currentKey = currentFile.existsSync()
        ? ValueKey('${_currentPhoto!.imagePath}-${currentFile.lastModifiedSync().millisecondsSinceEpoch}')
        : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 底层：基准照片（固定50%透明度，参考基准）
        if (baselineFile.existsSync())
          Opacity(
            opacity: 0.5,
            child: Image.file(
              baselineFile,
              fit: BoxFit.contain,
              key: baselineKey,
            ),
          ),
        // 顶层：当前照片（可调透明度，应用对齐变换）
        if (currentFile.existsSync())
          Opacity(
            opacity: _currentPhotoOpacity,
            child: Transform(
              transform: Matrix4.identity()
                ..translate(_translateX * 100, _translateY * 100)
                ..rotateZ(_rotation)
                ..scale(_scale),
              alignment: Alignment.center,
              child: Image.file(
                currentFile,
                fit: BoxFit.contain,
                key: currentKey,
              ),
            ),
          ),
      ],
    );
  }

  /// 构建滑块控制
  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 50,
            child: Text(
              value.toStringAsFixed(2),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
