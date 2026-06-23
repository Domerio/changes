import '../entities/collection.dart';

/// 合集仓库接口
/// 定义合集数据的操作契约
abstract class CollectionRepository {
  /// 获取所有合集
  Future<List<Collection>> getAllCollections();

  /// 根据 ID 获取合集
  Future<Collection?> getCollectionById(String id);

  /// 创建合集
  Future<void> createCollection(Collection collection);

  /// 更新合集
  Future<void> updateCollection(Collection collection);

  /// 删除合集
  Future<void> deleteCollection(String id);

  /// 更新照片数量
  Future<void> updatePhotoCount(String collectionId, int count);

  /// 更新封面图片
  Future<void> updateCoverImage(String collectionId, String? imagePath);
}
