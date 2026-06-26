import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../alignment/domain/entities/photo.dart';
import '../../../alignment/domain/repositories/photo_repository.dart';
import '../../../collection/domain/repositories/collection_repository.dart';

/// 引导式拍照页面
class CapturePage extends StatefulWidget {
  final String collectionId;

  const CapturePage({
    super.key,
    required this.collectionId,
  });

  @override
  State<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends State<CapturePage> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isTakingPicture = false;
  int _currentCameraIndex = 0;

  // 基准线配置
  BaselineType _baselineType = BaselineType.grid;
  GridDensity _gridDensity = GridDensity.density3x3;
  double _referenceOpacity = AppConstants.defaultReferenceOpacity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('没有可用的相机')),
          );
        }
        return;
      }

      await _setupCameraController(_cameras[_currentCameraIndex]);
    } catch (e) {
      debugPrint('相机初始化失败: $e');
    }
  }

  Future<void> _setupCameraController(CameraDescription camera) async {
    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      
      debugPrint('相机预览尺寸: ${_controller!.value.previewSize}');
      debugPrint('相机宽高比: ${_controller!.value.aspectRatio}');
      debugPrint('相机是否初始化: ${_controller!.value.isInitialized}');
      debugPrint('设备方向: ${_controller!.value.deviceOrientation}');
      debugPrint('预览是否暂停: ${_controller!.value.isPreviewPaused}');
      debugPrint('传感器方向: ${camera.sensorOrientation}');
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('相机设置失败: $e');
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    _currentCameraIndex = (_currentCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_cameras[_currentCameraIndex]);
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isTakingPicture) {
      return;
    }

    setState(() => _isTakingPicture = true);

    try {
      // 拍照
      final XFile image = await _controller!.takePicture();

      // 保存到应用文档目录
      final directory = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${directory.path}/photos');
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = '${photosDir.path}/$fileName';
      await File(image.path).copy(savedPath);

      // 保存到数据库
      final photoRepository = context.read<PhotoRepository>();
      final photo = Photo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        collectionId: widget.collectionId,
        imagePath: savedPath,
        capturedAt: DateTime.now(),
      );
      await photoRepository.addPhoto(photo);

      // 更新合集的封面和照片数量
      final collectionRepository = context.read<CollectionRepository>();
      final collection = await collectionRepository.getCollectionById(widget.collectionId);
      if (collection != null) {
        final photos = await photoRepository.getPhotosByCollectionId(widget.collectionId);
        final updatedCollection = collection.copyWith(
          photoCount: photos.length,
          coverImagePath: savedPath,
          updatedAt: DateTime.now(),
        );
        await collectionRepository.updateCollection(updatedCollection);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('照片已保存: $fileName')),
        );
        context.pop();
      }
    } catch (e) {
      debugPrint('拍照失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('拍照失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTakingPicture = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _controller == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 相机预览（居中，4:3 比例）
          Center(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: CameraPreview(_controller!),
            ),
          ),
          // 网格辅助线（居中，4:3 比例）
          Center(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: _buildGridOverlay(),
            ),
          ),
          // 底部控制栏
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  /// 构建顶部导航栏
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.6),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: _showSettingsSheet,
          ),
        ],
      ),
    );
  }

  /// 构建基准线叠加层
  Widget _buildBaselineOverlay() {
    switch (_baselineType) {
      case BaselineType.grid:
        return _buildGridOverlay();
      case BaselineType.contour:
        return _buildContourOverlay();
      case BaselineType.reference:
        return _buildReferenceOverlay();
    }
  }

  /// 构建网格叠加层
  Widget _buildGridOverlay() {
    return CustomPaint(
      painter: GridPainter(
        density: _gridDensity,
        color: AppTheme.baselineGridColor.withValues(alpha: 0.7),
      ),
      child: Container(),
    );
  }

  /// 构建轮廓线叠加层（占位）
  Widget _buildContourOverlay() {
    return Container(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.baselineGridColor.withValues(alpha: 0.7),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  /// 构建参考图叠加层（占位）
  Widget _buildReferenceOverlay() {
    return Opacity(
      opacity: _referenceOpacity,
      child: Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: const Center(
          child: Icon(
            Icons.image_outlined,
            size: 100,
            color: Colors.white54,
          ),
        ),
      ),
    );
  }

  /// 构建底部控制栏
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.6),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 闪光灯按钮
          IconButton(
            icon: const Icon(Icons.flash_off, color: Colors.white, size: 28),
            onPressed: () {
              // TODO: 切换闪光灯模式
            },
          ),

          // 快门按钮
          GestureDetector(
            onTap: _isTakingPicture ? null : _takePicture,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isTakingPicture ? Colors.grey : Colors.white,
                  ),
                  child: _isTakingPicture
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                ),
              ),
            ),
          ),

          // 切换摄像头按钮
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 28),
            onPressed: _switchCamera,
          ),
        ],
      ),
    );
  }

  /// 显示设置面板
  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '基准线设置',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),

              // 基准线类型选择
              Text(
                '基准线类型',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: BaselineType.values.map((type) {
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: _baselineType == type,
                    onSelected: (selected) {
                      setModalState(() => _baselineType = type);
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // 网格密度选择（仅当基准线类型为网格时显示）
              if (_baselineType == BaselineType.grid) ...[
                Text(
                  '网格密度',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: GridDensity.values.map((density) {
                    return ChoiceChip(
                      label: Text(density.label),
                      selected: _gridDensity == density,
                      onSelected: (selected) {
                        setModalState(() => _gridDensity = density);
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

              // 参考图透明度（仅当基准线类型为参考图时显示）
              if (_baselineType == BaselineType.reference) ...[
                Text(
                  '参考图透明度: ${(_referenceOpacity * 100).toInt()}%',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Slider(
                  value: _referenceOpacity,
                  min: AppConstants.minReferenceOpacity,
                  max: AppConstants.maxReferenceOpacity,
                  onChanged: (value) {
                    setModalState(() => _referenceOpacity = value);
                    setState(() {});
                  },
                ),
              ],

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// 网格绘制画笔
class GridPainter extends CustomPainter {
  final GridDensity density;
  final Color color;

  GridPainter({
    required this.density,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    final cellWidth = size.width / density.value;
    final cellHeight = size.height / density.value;

    // 绘制垂直线
    for (int i = 1; i < density.value; i++) {
      final x = cellWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // 绘制水平线
    for (int i = 1; i < density.value; i++) {
      final y = cellHeight * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // 绘制边框
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
