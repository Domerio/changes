import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import '../../../../core/theme/app_theme.dart';

/// 图片裁剪页面
/// 支持缩放、拖动选择裁剪区域，保存后替换原图
class CropPage extends StatefulWidget {
  final String imagePath;
  final String photoId;
  final String collectionId;

  const CropPage({
    super.key,
    required this.imagePath,
    required this.photoId,
    required this.collectionId,
  });

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  // 裁剪框参数（绝对像素值，相对于展示尺寸）
  Rect _cropRect = Rect.zero;

  // 当前裁剪比例（null 表示自由比例）
  double? _aspectRatio;

  // 图片和裁剪框的展示尺寸
  Size _displaySize = Size.zero;
  Size _imageSize = Size.zero;

  // 是否已初始化
  bool _isInitialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initCropRect();
  }

  Future<void> _initCropRect() async {
    final file = File(widget.imagePath);
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null && mounted) {
        setState(() {
          _imageSize = Size(image.width.toDouble(), image.height.toDouble());
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// 计算裁剪框在给定尺寸下的初始值
  void _calculateInitialCropRect(Size displaySize) {
    if (_isInitialized || displaySize == Size.zero) return;

    _displaySize = displaySize;

    // 默认裁剪 85% 中心区域
    final marginX = displaySize.width * 0.075;
    final marginY = displaySize.height * 0.075;

    _cropRect = Rect.fromLTRB(
      marginX,
      marginY,
      displaySize.width - marginX,
      displaySize.height - marginY,
    );

    _isInitialized = true;
  }

  /// 执行裁剪并保存
  Future<void> _cropAndSave() async {
    setState(() => _isSaving = true);

    try {
      final file = File(widget.imagePath);
      if (!file.existsSync()) {
        _showError('图片文件不存在');
        return;
      }

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        _showError('无法读取图片');
        return;
      }

      // 获取实际展示尺寸
      final displaySize = _displaySize;
      final imageSize = _imageSize;

      // 如果尺寸未初始化，使用图片实际尺寸
      final effectiveDisplayWidth = displaySize.width > 0 ? displaySize.width : image.width.toDouble();
      final effectiveDisplayHeight = displaySize.height > 0 ? displaySize.height : image.height.toDouble();
      final effectiveImageWidth = imageSize.width > 0 ? imageSize.width : image.width.toDouble();
      final effectiveImageHeight = imageSize.height > 0 ? imageSize.height : image.height.toDouble();

      // 计算裁剪比例
      final scaleX = effectiveImageWidth / effectiveDisplayWidth;
      final scaleY = effectiveImageHeight / effectiveDisplayHeight;

      // 计算像素坐标
      final left = (_cropRect.left * scaleX).round().clamp(0, image.width - 1);
      final top = (_cropRect.top * scaleY).round().clamp(0, image.height - 1);
      final width = (_cropRect.width * scaleX).round().clamp(1, image.width - left);
      final height = (_cropRect.height * scaleY).round().clamp(1, image.height - top);

      // 执行裁剪
      final croppedImage = img.copyCrop(
        image,
        x: left,
        y: top,
        width: width,
        height: height,
      );

      // 保存为原文件（覆盖）
      final pngBytes = img.encodePng(croppedImage);
      await File(widget.imagePath).writeAsBytes(pngBytes);

      if (mounted) {
        // 清除图像缓存，确保返回后显示新图片
        PaintingBinding.instance.imageCache.evict(FileImage(File(widget.imagePath)));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('裁剪已保存')),
        );
        context.pop(true);
      }
    } catch (e) {
      _showError('保存失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('裁剪图片'),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _cropAndSave,
              child: const Text(
                '保存',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // 图片预览区域（可缩放）
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final displaySize = Size(constraints.maxWidth, constraints.maxHeight);

                // 初始化裁剪框
                if (!_isInitialized) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _calculateInitialCropRect(displaySize);
                  });
                }

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // 可缩放的图片
                    InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Center(
                        child: Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // 裁剪叠加层
                    if (_isInitialized)
                      _buildCropOverlay(),
                  ],
                );
              },
            ),
          ),

          // 裁剪控制面板
          _buildCropControls(),
        ],
      ),
    );
  }

  /// 构建裁剪叠加层
  Widget _buildCropOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: (details) {
            // 记录初始触摸位置
          },
          onPanUpdate: (details) {
            // 裁剪框跟随手指移动
            setState(() {
              _cropRect = _cropRect.shift(details.delta);
              _cropRect = _cropRect.translate(
                0,
                0,
              );
              // 限制在边界内
              _cropRect = Rect.fromLTRB(
                _cropRect.left.clamp(0.0, constraints.maxWidth - _cropRect.width),
                _cropRect.top.clamp(0.0, constraints.maxHeight - _cropRect.height),
                _cropRect.right.clamp(_cropRect.width, constraints.maxWidth),
                _cropRect.bottom.clamp(_cropRect.height, constraints.maxHeight),
              );
            });
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _CropOverlayPainter(cropRect: _cropRect),
          ),
        );
      },
    );
  }

  /// 构建裁剪控制面板
  Widget _buildCropControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 裁剪比例显示
            Text(
              '保留区域: ${(_cropRect.width).toInt()} x ${(_cropRect.height).toInt()}'
              '${_aspectRatio != null ? ' (${(_aspectRatio!).toStringAsFixed(2)})' : ''}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),

            // 比例预设按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildRatioButton('自由', null),
                _buildRatioButton('1:1', 1.0),
                _buildRatioButton('4:3', 4 / 3),
                _buildRatioButton('3:2', 3 / 2),
                _buildRatioButton('16:9', 16 / 9),
              ],
            ),
            const SizedBox(height: 12),

            // 尺寸预设按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPresetButton('50%', () => _setCropPreset(0.5)),
                _buildPresetButton('70%', () => _setCropPreset(0.7)),
                _buildPresetButton('85%', () => _setCropPreset(0.85)),
                _buildPresetButton('100%', () => _setCropPreset(1.0)),
              ],
            ),
            const SizedBox(height: 12),

            // 调整裁剪区域大小
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _adjustCrop(-20),
                  icon: const Icon(Icons.remove, color: Colors.white),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('调整裁剪框', style: TextStyle(color: Colors.white70)),
                ),
                IconButton(
                  onPressed: () => _adjustCrop(20),
                  icon: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 比例按钮
  Widget _buildRatioButton(String label, double? ratio) {
    final isSelected = _aspectRatio == ratio;
    return TextButton(
      onPressed: () => _setAspectRatio(ratio),
      style: TextButton.styleFrom(
        backgroundColor: isSelected ? AppTheme.primaryColor : Colors.grey[800],
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  /// 预设裁剪按钮
  Widget _buildPresetButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: Colors.grey[800],
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }

  /// 设置裁剪预设（中心区域）
  void _setCropPreset(double ratio) {
    if (_displaySize == Size.zero) return;

    setState(() {
      final newWidth = _displaySize.width * ratio;
      final newHeight = _displaySize.height * ratio;
      final marginX = (_displaySize.width - newWidth) / 2;
      final marginY = (_displaySize.height - newHeight) / 2;

      _cropRect = Rect.fromLTRB(
        marginX,
        marginY,
        marginX + newWidth,
        marginY + newHeight,
      );
    });
  }

  /// 调整裁剪区域大小（向内或向外扩展）
  void _adjustCrop(double delta) {
    if (_displaySize == Size.zero) return;

    setState(() {
      double newWidth = _cropRect.width + delta;
      double newHeight = _cropRect.height + delta;

      // 如果有比例限制，保持比例
      if (_aspectRatio != null) {
        final ratio = _aspectRatio!;
        // 宽度决定高度，保持比例
        newHeight = newWidth / ratio;
      }

      newWidth = newWidth.clamp(50.0, _displaySize.width);
      newHeight = newHeight.clamp(50.0, _displaySize.height);

      // 保持中心点不变
      final centerX = _cropRect.center.dx;
      final centerY = _cropRect.center.dy;

      var newLeft = centerX - newWidth / 2;
      var newTop = centerY - newHeight / 2;

      // 确保不超出边界
      newLeft = newLeft.clamp(0.0, _displaySize.width - newWidth);
      newTop = newTop.clamp(0.0, _displaySize.height - newHeight);

      _cropRect = Rect.fromLTRB(
        newLeft,
        newTop,
        newLeft + newWidth,
        newTop + newHeight,
      );
    });
  }

  /// 设置裁剪比例
  void _setAspectRatio(double? ratio) {
    if (_displaySize == Size.zero) return;

    setState(() {
      _aspectRatio = ratio;

      if (ratio != null) {
        // 调整当前裁剪框到指定比例
        final currentWidth = _cropRect.width;
        final currentHeight = _cropRect.height;
        final currentRatio = currentWidth / currentHeight;

        double newWidth, newHeight;

        if (ratio > currentRatio) {
          // 目标比例更宽，以宽度为准
          newWidth = currentWidth;
          newHeight = currentWidth / ratio;
        } else {
          // 目标比例更高，以高度为准
          newHeight = currentHeight;
          newWidth = currentHeight * ratio;
        }

        // 确保不超出边界
        newWidth = newWidth.clamp(50.0, _displaySize.width);
        newHeight = newHeight.clamp(50.0, _displaySize.height);

        final centerX = _cropRect.center.dx;
        final centerY = _cropRect.center.dy;

        var newLeft = centerX - newWidth / 2;
        var newTop = centerY - newHeight / 2;

        newLeft = newLeft.clamp(0.0, _displaySize.width - newWidth);
        newTop = newTop.clamp(0.0, _displaySize.height - newHeight);

        _cropRect = Rect.fromLTRB(
          newLeft,
          newTop,
          newLeft + newWidth,
          newTop + newHeight,
        );
      }
    });
  }
}

/// 裁剪叠加层画家
class _CropOverlayPainter extends CustomPainter {
  final Rect cropRect;

  _CropOverlayPainter({required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制半透明遮罩
    final maskPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // 裁剪区域外
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRect(cropRect),
      ),
      maskPaint,
    );

    // 绘制裁剪边框
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(cropRect, borderPaint);

    // 绘制四个角的标记
    final cornerPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    const cornerLength = 20.0;

    // 左上角
    canvas.drawLine(
      Offset(cropRect.left, cropRect.top + cornerLength),
      Offset(cropRect.left, cropRect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.left, cropRect.top),
      Offset(cropRect.left + cornerLength, cropRect.top),
      cornerPaint,
    );

    // 右上角
    canvas.drawLine(
      Offset(cropRect.right - cornerLength, cropRect.top),
      Offset(cropRect.right, cropRect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.right, cropRect.top),
      Offset(cropRect.right, cropRect.top + cornerLength),
      cornerPaint,
    );

    // 左下角
    canvas.drawLine(
      Offset(cropRect.left, cropRect.bottom - cornerLength),
      Offset(cropRect.left, cropRect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.left, cropRect.bottom),
      Offset(cropRect.left + cornerLength, cropRect.bottom),
      cornerPaint,
    );

    // 右下角
    canvas.drawLine(
      Offset(cropRect.right - cornerLength, cropRect.bottom),
      Offset(cropRect.right, cropRect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.right, cropRect.bottom),
      Offset(cropRect.right, cropRect.bottom - cornerLength),
      cornerPaint,
    );

    // 绘制网格线
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // 横线
    final thirdHeight = cropRect.height / 3;
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(cropRect.left, cropRect.top + thirdHeight * i),
        Offset(cropRect.right, cropRect.top + thirdHeight * i),
        gridPaint,
      );
    }

    // 竖线
    final thirdWidth = cropRect.width / 3;
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(cropRect.left + thirdWidth * i, cropRect.top),
        Offset(cropRect.left + thirdWidth * i, cropRect.bottom),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return cropRect != oldDelegate.cropRect;
  }
}
