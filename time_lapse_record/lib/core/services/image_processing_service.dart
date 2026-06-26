import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// 对齐评分计算参数
/// 用于在 Isolate 间传递数据
class AlignmentScoreParams {
  final Uint8List baselineBytes;
  final Uint8List currentBytes;
  final double translateX;
  final double translateY;
  final double rotation;
  final double scale;

  AlignmentScoreParams({
    required this.baselineBytes,
    required this.currentBytes,
    required this.translateX,
    required this.translateY,
    required this.rotation,
    required this.scale,
  });
}

/// 图像处理服务
/// 用于计算照片对齐的轮廓评分
class ImageProcessingService {
  /// 计算两张照片的轮廓对齐评分
  /// 返回 0-100 的分数，100表示完美对齐
  static Future<int> calculateAlignmentScore({
    required String baselinePath,
    required String currentPath,
    required double translateX,
    required double translateY,
    required double rotation,
    required double scale,
  }) async {
    try {
      final baselineBytes = await File(baselinePath).readAsBytes();
      final currentBytes = await File(currentPath).readAsBytes();

      final params = AlignmentScoreParams(
        baselineBytes: baselineBytes,
        currentBytes: currentBytes,
        translateX: translateX,
        translateY: translateY,
        rotation: rotation,
        scale: scale,
      );

      // 在后台 Isolate 中计算，避免阻塞主线程
      return await compute(_computeAlignmentScore, params);
    } catch (e) {
      return _calculateSimpleScore(
        translateX: translateX,
        translateY: translateY,
        rotation: rotation,
        scale: scale,
      );
    }
  }

  /// 计算基于参数的简单评分（备用方案）
  static int _calculateSimpleScore({
    required double translateX,
    required double translateY,
    required double rotation,
    required double scale,
  }) {
    const maxRange = 1.0;
    const maxRotation = 0.2;
    const maxScale = 0.2;

    final distanceError = (translateX.abs() + translateY.abs()) / 2;
    final rotationError = rotation.abs();
    final scaleError = (scale - 1.0).abs();

    final distancePenalty = (distanceError / maxRange) * 50;
    final rotationPenalty = (rotationError / maxRotation) * 25;
    final scalePenalty = (scaleError / maxScale) * 25;

    final totalPenalty = distancePenalty + rotationPenalty + scalePenalty;
    return (100 - totalPenalty).clamp(0, 100).toInt();
  }
}

/// 顶级函数：在 Isolate 中计算对齐评分
Future<int> _computeAlignmentScore(AlignmentScoreParams params) async {
  try {
    final baselineImage = img.decodeImage(params.baselineBytes);
    final currentImage = img.decodeImage(params.currentBytes);

    if (baselineImage == null || currentImage == null) {
      return 0;
    }

    // 1. 先按比例裁剪中心区域
    const cropRatio = 0.85;
    final croppedBaseline = _cropCenter(baselineImage, cropRatio);
    final croppedCurrent = _cropCenter(currentImage, cropRatio);

    // 2. 缩小到 200 像素宽度进行快速边缘检测
    const targetWidth = 200;
    final aspectRatio = croppedBaseline.height / croppedBaseline.width;
    final targetHeight = (targetWidth * aspectRatio).round();

    final baseline = img.copyResize(croppedBaseline, width: targetWidth, height: targetHeight);
    final current = img.copyResize(croppedCurrent, width: targetWidth, height: targetHeight);

    // 3. 转换为灰度图
    final baselineGray = img.grayscale(baseline);
    final currentGray = img.grayscale(current);

    // 4. 提取边缘
    final baselineEdges = _detectEdges(baselineGray);
    final currentEdges = _detectEdges(currentGray);

    // 5. 对当前图的边缘做变换（平移、旋转、缩放）
    final transformedCurrentEdges = _transformEdges(
      currentEdges,
      translateX: params.translateX,
      translateY: params.translateY,
      rotation: params.rotation,
      scale: params.scale,
    );

    // 6. 计算边缘重叠率
    final overlapScore = _calculateEdgeOverlap(baselineEdges, transformedCurrentEdges);

    // 转换为 0-100 的分数
    return (overlapScore * 100).clamp(0, 100).toInt();
  } catch (e) {
    return 0;
  }
}

/// 对边缘图进行变换（平移、旋转、缩放）
List<List<bool>> _transformEdges(
  List<List<bool>> edges, {
  required double translateX,
  required double translateY,
  required double rotation,
  required double scale,
}) {
  final height = edges.length;
  final width = edges[0].length;
  final result = List.generate(height, (_) => List.filled(width, false));

  // 中心坐标
  final centerX = width / 2;
  final centerY = height / 2;

  // 平移量（像素）- 1.0 单位对应图片宽度的 10%
  final offsetX = translateX * width * 0.1;
  final offsetY = translateY * height * 0.1;

  // 旋转角度
  final cosAngle = cos(-rotation);
  final sinAngle = sin(-rotation);

  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      // 从结果坐标反推源坐标（反向映射）
      double srcX = (x - centerX) / scale;
      double srcY = (y - centerY) / scale;

      // 逆旋转
      final rotX = srcX * cosAngle - srcY * sinAngle;
      final rotY = srcX * sinAngle + srcY * cosAngle;

      srcX = rotX - offsetX + centerX;
      srcY = rotY - offsetY + centerY;

      // 检查源坐标是否在范围内
      final srcXi = srcX.round();
      final srcYi = srcY.round();

      if (srcXi >= 0 && srcXi < width && srcYi >= 0 && srcYi < height) {
        if (edges[srcYi][srcXi]) {
          result[y][x] = true;
        }
      }
    }
  }

  return result;
}

/// 裁剪图片中心区域
img.Image _cropCenter(img.Image image, double ratio) {
  final cropWidth = (image.width * ratio).round();
  final cropHeight = (image.height * ratio).round();
  final x = (image.width - cropWidth) ~/ 2;
  final y = (image.height - cropHeight) ~/ 2;

  return img.copyCrop(
    image,
    x: x,
    y: y,
    width: cropWidth,
    height: cropHeight,
  );
}

/// 检测图像边缘（使用 Sobel 算子）
List<List<bool>> _detectEdges(img.Image image) {
  final edges = List.generate(
    image.height,
    (_) => List.filled(image.width, false),
  );

  // Sobel 算子
  for (int y = 1; y < image.height - 1; y++) {
    for (int x = 1; x < image.width - 1; x++) {
      final gx = _sobelGx(image, x, y);
      final gy = _sobelGy(image, x, y);

      final magnitude = sqrt(gx * gx + gy * gy);

      // 边缘阈值
      edges[y][x] = magnitude > 20;
    }
  }

  return edges;
}

/// 计算 Sobel 算子 Gx
int _sobelGx(img.Image image, int x, int y) {
  final p1 = _getPixelGray(image, x - 1, y - 1);
  final p2 = _getPixelGray(image, x, y - 1);
  final p3 = _getPixelGray(image, x + 1, y - 1);
  final p4 = _getPixelGray(image, x - 1, y + 1);
  final p5 = _getPixelGray(image, x, y + 1);
  final p6 = _getPixelGray(image, x + 1, y + 1);

  return (p1 + 2 * p2 + p3 - p4 - 2 * p5 - p6).round();
}

/// 计算 Sobel 算子 Gy
int _sobelGy(img.Image image, int x, int y) {
  final p1 = _getPixelGray(image, x - 1, y - 1);
  final p2 = _getPixelGray(image, x - 1, y);
  final p3 = _getPixelGray(image, x - 1, y + 1);
  final p4 = _getPixelGray(image, x + 1, y - 1);
  final p5 = _getPixelGray(image, x + 1, y);
  final p6 = _getPixelGray(image, x + 1, y + 1);

  return (p1 + 2 * p2 + p3 - p4 - 2 * p5 - p6).round();
}

/// 获取像素灰度值
int _getPixelGray(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return img.getLuminance(pixel).round();
}

/// 计算边缘重叠率
double _calculateEdgeOverlap(List<List<bool>> edges1, List<List<bool>> edges2) {
  int matchedEdges = 0;
  int totalBaselineEdges = 0;

  for (int y = 0; y < edges1.length; y++) {
    for (int x = 0; x < edges1[y].length; x++) {
      // 只统计基准图的边缘
      if (edges1[y][x]) {
        totalBaselineEdges++;
        // 如果当前图在相同位置也有边缘，就算匹配
        if (edges2[y][x]) {
          matchedEdges++;
        }
      }
    }
  }

  if (totalBaselineEdges == 0) return 0;
  return matchedEdges / totalBaselineEdges;
}
