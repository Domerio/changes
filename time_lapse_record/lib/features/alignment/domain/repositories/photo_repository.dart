import 'package:equatable/equatable.dart';
import '../../domain/entities/photo.dart';

/// 照片仓库接口
/// 定义照片数据的操作契约
abstract class PhotoRepository {
  /// 获取合集的所有照片
  Future<List<Photo>> getPhotosByCollectionId(String collectionId);

  /// 根据 ID 获取照片
  Future<Photo?> getPhotoById(String id);

  /// 添加照片
  Future<void> addPhoto(Photo photo);

  /// 更新照片
  Future<void> updatePhoto(Photo photo);

  /// 删除照片
  Future<void> deletePhoto(String id);

  /// 删除合集的所有照片
  Future<void> deletePhotosByCollectionId(String collectionId);

  /// 获取上一张照片（用于参考帧）
  Future<Photo?> getLastPhoto(String collectionId);
}
