import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/collection.dart';
import '../../domain/repositories/collection_repository.dart';
import '../../../alignment/domain/repositories/photo_repository.dart';
import '../../../alignment/domain/entities/photo.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'dart:io';

/// 合集详情页面
/// 展示合集中的照片时间线
class CollectionDetailPage extends StatefulWidget {
  final String collectionId;

  const CollectionDetailPage({
    super.key,
    required this.collectionId,
  });

  @override
  State<CollectionDetailPage> createState() => _CollectionDetailPageState();
}

class _CollectionDetailPageState extends State<CollectionDetailPage> with WidgetsBindingObserver {
  Collection? _collection;
  List<Photo> _photos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当应用从后台恢复时刷新数据
    if (state == AppLifecycleState.resumed) {
      _loadData();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 当依赖变化时也尝试刷新（用于从子页面返回时）
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final collectionRepository = context.read<CollectionRepository>();
    final photoRepository = context.read<PhotoRepository>();

    final collection = await collectionRepository.getCollectionById(widget.collectionId);
    final photos = await photoRepository.getPhotosByCollectionId(widget.collectionId);

    if (mounted) {
      setState(() {
        _collection = collection;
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

    if (_collection == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('合集不存在')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_collection!.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view_outlined),
            onPressed: () => context.push('/collection/${widget.collectionId}/stack'),
            tooltip: '堆栈显示',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  // TODO: 导航到编辑页面
                  break;
                case 'baseline':
                  // TODO: 导航到基准线设置页面
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 8),
                    Text('编辑合集'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'baseline',
                child: Row(
                  children: [
                    Icon(Icons.straighten_outlined),
                    SizedBox(width: 8),
                    Text('基准线设置'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _photos.isEmpty ? _buildEmptyState() : _buildPhotoTimeline(),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_photos.isNotEmpty)
            FloatingActionButton(
              heroTag: 'video',
              onPressed: () => context.push('/collection/${widget.collectionId}/video'),
              child: const Icon(Icons.videocam_outlined),
            ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'capture',
            onPressed: () => context.push('/collection/${widget.collectionId}/capture'),
            icon: const Icon(Icons.camera_alt),
            label: const Text('拍照'),
          ),
        ],
      ),
    );
  }

  /// 构建空状态视图
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_camera_outlined,
            size: 80,
            color: AppTheme.primaryColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '还没有照片',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '点击下方按钮拍摄第一张照片',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
          ),
        ],
      ),
    );
  }

  /// 构建照片时间线
  Widget _buildPhotoTimeline() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          final photo = _photos[index];
          final isAligned = photo.isAligned;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => context.push(
                '/collection/${widget.collectionId}/alignment?photoId=${photo.id}',
              ).then((_) {
                // 从对齐页面返回后刷新照片列表（包括裁剪后的更新）
                _clearAllPhotoCache();
                _loadData();
              }),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // 照片缩略图
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 80,
                        height: 80,
                        child: _buildPhotoThumbnail(photo),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 照片信息
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd').format(photo.capturedAt),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(width: 8),
                              if (isAligned)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.successColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '已对齐',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.successColor,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              // 删除按钮
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _confirmDeletePhoto(photo),
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('HH:mm:ss').format(photo.capturedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (isAligned && photo.alignmentScore != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Text(
                                    '对齐评分: ',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '${photo.alignmentScore}',
                                    style: TextStyle(
                                      color: AppTheme.getAlignmentScoreColor(
                                        photo.alignmentScore!,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 确认删除照片
  Future<void> _confirmDeletePhoto(Photo photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除照片'),
        content: const Text('确定要删除这张照片吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final photoRepository = context.read<PhotoRepository>();
        await photoRepository.deletePhoto(photo.id);

        // 删除本地文件前先清除缓存
        PaintingBinding.instance.imageCache.evict(FileImage(File(photo.imagePath)));
        if (photo.alignedImagePath != null) {
          PaintingBinding.instance.imageCache.evict(FileImage(File(photo.alignedImagePath!)));
        }

        // 删除本地文件
        final file = File(photo.imagePath);
        if (file.existsSync()) {
          await file.delete();
        }
        if (photo.alignedImagePath != null) {
          final alignedFile = File(photo.alignedImagePath!);
          if (alignedFile.existsSync()) {
            await alignedFile.delete();
          }
        }

        // 刷新列表
        _loadData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除失败: $e')),
          );
        }
      }
    }
  }

  /// 清除所有照片的图像缓存
  void _clearAllPhotoCache() {
    for (final photo in _photos) {
      PaintingBinding.instance.imageCache.evict(FileImage(File(photo.imagePath)));
      if (photo.alignedImagePath != null) {
        PaintingBinding.instance.imageCache.evict(FileImage(File(photo.alignedImagePath!)));
      }
    }
  }

  /// 构建照片缩略图
  Widget _buildPhotoThumbnail(Photo photo) {
    final imagePath = photo.alignedImagePath ?? photo.imagePath;
    final file = File(imagePath);

    if (file.existsSync()) {
      // 使用文件修改时间作为 key，强制刷新缩略图
      final lastModified = file.lastModifiedSync().millisecondsSinceEpoch;
      return Image.file(
        file,
        fit: BoxFit.cover,
        key: ValueKey('$imagePath-$lastModified'),
      );
    }

    return Container(
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: const Icon(Icons.image_not_supported_outlined),
    );
  }
}
