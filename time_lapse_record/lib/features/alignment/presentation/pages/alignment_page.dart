import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/photo.dart';
import '../../domain/repositories/photo_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 照片对齐页面
/// 支持手动微调对齐参数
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
  Photo? _photo;
  bool _isLoading = true;

  // 对齐参数
  double _translateX = 0.0;
  double _translateY = 0.0;
  double _rotation = 0.0;
  double _scale = 1.0;

  // 对齐评分（模拟）
  int _alignmentScore = 0;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    if (widget.photoId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final photoRepository = context.read<PhotoRepository>();
    final photo = await photoRepository.getPhotoById(widget.photoId!);

    if (mounted) {
      setState(() {
        _photo = photo;
        _isLoading = false;
        if (photo?.alignmentParams != null) {
          _translateX = photo!.alignmentParams!.translateX;
          _translateY = photo.alignmentParams!.translateY;
          _rotation = photo.alignmentParams!.rotation;
          _scale = photo.alignmentParams!.scale;
        }
        _calculateAlignmentScore();
      });
    }
  }

  void _calculateAlignmentScore() {
    // 模拟计算对齐评分
    // 实际应用中应该基于特征点匹配等算法计算
    final distance = (_translateX.abs() + _translateY.abs()) / 2;
    final rotationAbs = _rotation.abs();
    final scaleDiff = (_scale - 1.0).abs();

    final score = 100 - ((distance * 100) + (rotationAbs * 50) + (scaleDiff * 100)).toInt();
    _alignmentScore = score.clamp(0, 100);
  }

  void _resetAdjustments() {
    setState(() {
      _translateX = 0.0;
      _translateY = 0.0;
      _rotation = 0.0;
      _scale = 1.0;
      _calculateAlignmentScore();
    });
  }

  Future<void> _saveAlignment() async {
    if (_photo == null) return;

    final photoRepository = context.read<PhotoRepository>();
    final updatedPhoto = _photo!.copyWith(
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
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
            onPressed: _saveAlignment,
            child: const Text('保存'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 照片预览区域
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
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
                // 水平平移
                _buildSlider(
                  label: '水平平移',
                  value: _translateX,
                  min: -AppConstants.maxAdjustmentRange,
                  max: AppConstants.maxAdjustmentRange,
                  onChanged: (value) {
                    setState(() {
                      _translateX = value;
                      _calculateAlignmentScore();
                    });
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
                      _calculateAlignmentScore();
                    });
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
                      _calculateAlignmentScore();
                    });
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
                      _calculateAlignmentScore();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建照片预览
  Widget _buildPhotoPreview() {
    if (_photo == null) {
      return const Center(
        child: Icon(Icons.image_not_supported_outlined, size: 64),
      );
    }

    // 使用 Transform 应用对齐参数
    return Transform(
      transform: Matrix4.identity()
        ..translate(_translateX * 200, _translateY * 200)
        ..rotateZ(_rotation)
        ..scale(_scale),
      alignment: Alignment.center,
      child: Container(
        color: Colors.grey[300],
        child: const Center(
          child: Icon(Icons.photo_outlined, size: 100, color: Colors.grey),
        ),
      ),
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
            width: 70,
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
