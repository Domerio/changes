import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import '../../../alignment/domain/entities/photo.dart';
import '../../../alignment/domain/repositories/photo_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 堆栈显示页面
/// 多种照片叠加显示，对比时间变化
class StackViewPage extends StatefulWidget {
  final String collectionId;

  const StackViewPage({
    super.key,
    required this.collectionId,
  });

  @override
  State<StackViewPage> createState() => _StackViewPageState();
}

class _StackViewPageState extends State<StackViewPage> {
  List<Photo> _photos = [];
  bool _isLoading = true;

  // 当前显示模式
  DisplayMode _displayMode = DisplayMode.stack;
  double _opacity = 0.5;
  int _currentPhotoIndex = 0;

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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_photos.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('堆栈显示')),
        body: const Center(child: Text('没有可显示的照片')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('堆栈显示'),
        actions: [
          // 显示模式切换
          PopupMenuButton<DisplayMode>(
            icon: const Icon(Icons.view_module),
            onSelected: (mode) {
              setState(() => _displayMode = mode);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: DisplayMode.stack,
                child: Row(
                  children: [
                    Icon(
                      Icons.layers,
                      color: _displayMode == DisplayMode.stack
                          ? AppTheme.primaryColor
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('堆栈模式'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: DisplayMode.sideBySide,
                child: Row(
                  children: [
                    Icon(
                      Icons.compare,
                      color: _displayMode == DisplayMode.sideBySide
                          ? AppTheme.primaryColor
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('并排对比'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: DisplayMode.slider,
                child: Row(
                  children: [
                    Icon(
                      Icons.drag_handle,
                      color: _displayMode == DisplayMode.slider
                          ? AppTheme.primaryColor
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('滑块对比'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 主显示区域
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              child: _buildMainDisplay(),
            ),
          ),

          // 照片选择器
          if (_displayMode == DisplayMode.stack)
            _buildPhotoSelector(),

          // 控制面板
          _buildControlPanel(),
        ],
      ),
    );
  }

  /// 构建主显示区域
  Widget _buildMainDisplay() {
    switch (_displayMode) {
      case DisplayMode.stack:
        return _buildStackDisplay();
      case DisplayMode.sideBySide:
        return _buildSideBySideDisplay();
      case DisplayMode.slider:
        return _buildSliderDisplay();
    }
  }

  /// 堆栈模式显示
  Widget _buildStackDisplay() {
    final displayPhotos = _getDisplayPhotos();

    return Stack(
      fit: StackFit.expand,
      children: displayPhotos.asMap().entries.map((entry) {
        final index = entry.key;
        final photo = entry.value;
        final photoOpacity = (index + 1) / displayPhotos.length * _opacity;
        final file = File(photo.alignedImagePath ?? photo.imagePath);

        return Opacity(
          opacity: photoOpacity,
          child: file.existsSync()
              ? Image.file(
                  file,
                  fit: BoxFit.contain,
                )
              : Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                  ),
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined, size: 64, color: Colors.grey),
                  ),
                ),
        );
      }).toList(),
    );
  }

  /// 并排对比显示
  Widget _buildSideBySideDisplay() {
    if (_photos.length < 2) {
      return const Center(child: Text('至少需要2张照片'));
    }

    final photo1 = _photos[_currentPhotoIndex];
    final photo2 = _photos[(_currentPhotoIndex + 1) % _photos.length];
    final file1 = File(photo1.alignedImagePath ?? photo1.imagePath);
    final file2 = File(photo2.alignedImagePath ?? photo2.imagePath);

    return Row(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: file1.existsSync()
                        ? Image.file(
                            file1,
                            fit: BoxFit.contain,
                          )
                        : const Center(
                            child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                          ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  child: Text(
                    'Before - 第${_currentPhotoIndex + 1}张',
                    style: TextStyle(color: AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: file2.existsSync()
                        ? Image.file(
                            file2,
                            fit: BoxFit.contain,
                          )
                        : const Center(
                            child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                          ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  child: Text(
                    'After - 第${(_currentPhotoIndex + 2) % _photos.length + 1}张',
                    style: TextStyle(color: AppTheme.accentColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 滑块对比显示（占位）
  Widget _buildSliderDisplay() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[200],
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.drag_handle, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('滑块对比功能'),
            Text('拖动滑块查看变化', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  /// 获取要显示的照片列表
  List<Photo> _getDisplayPhotos() {
    if (_photos.length <= AppConstants.maxStackPhotos) {
      return _photos;
    }

    // 如果照片过多，选取中间部分
    final startIndex = (_photos.length - AppConstants.maxStackPhotos) ~/ 2;
    return _photos.sublist(
      startIndex,
      startIndex + AppConstants.maxStackPhotos,
    );
  }

  /// 构建照片选择器
  Widget _buildPhotoSelector() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          final isSelected = index == _currentPhotoIndex;
          final photo = _photos[index];
          final file = File(photo.alignedImagePath ?? photo.imagePath);
          
          return GestureDetector(
            onTap: () => setState(() => _currentPhotoIndex = index),
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: file.existsSync()
                    ? Image.file(
                        file,
                        fit: BoxFit.cover,
                        width: 60,
                        height: 80,
                      )
                    : Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppTheme.primaryColor : Colors.grey,
                          ),
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 构建控制面板
  Widget _buildControlPanel() {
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
          // 透明度控制（仅堆栈模式显示）
          if (_displayMode == DisplayMode.stack) ...[
            Row(
              children: [
                const SizedBox(width: 70, child: Text('透明度')),
                Expanded(
                  child: Slider(
                    value: _opacity,
                    min: 0.1,
                    max: 1.0,
                    onChanged: (value) => setState(() => _opacity = value),
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    '${(_opacity * 100).toInt()}%',
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],

          // 照片信息
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '共 ${_photos.length} 张照片',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// 显示模式枚举
enum DisplayMode {
  stack,
  sideBySide,
  slider,
}
