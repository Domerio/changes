import '../../domain/repositories/collection_repository.dart';
import '../datasources/collection_local_datasource.dart';
import '../models/collection_model.dart';
import '../../domain/entities/collection.dart';

/// 合集仓库实现
/// 负责合集数据的增删改查操作
class CollectionRepositoryImpl implements CollectionRepository {
  final CollectionLocalDataSource _localDataSource;

  CollectionRepositoryImpl(this._localDataSource);

  @override
  Future<List<Collection>> getAllCollections() async {
    final models = await _localDataSource.getAllCollections();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Collection?> getCollectionById(String id) async {
    final model = await _localDataSource.getCollectionById(id);
    return model?.toEntity();
  }

  @override
  Future<void> createCollection(Collection collection) async {
    final model = CollectionModel.fromEntity(collection);
    await _localDataSource.insertCollection(model);
  }

  @override
  Future<void> updateCollection(Collection collection) async {
    final model = CollectionModel.fromEntity(collection);
    await _localDataSource.updateCollection(model);
  }

  @override
  Future<void> deleteCollection(String id) async {
    await _localDataSource.deleteCollection(id);
  }

  @override
  Future<void> updatePhotoCount(String collectionId, int count) async {
    await _localDataSource.updatePhotoCount(collectionId, count);
  }

  @override
  Future<void> updateCoverImage(String collectionId, String? imagePath) async {
    await _localDataSource.updateCoverImage(collectionId, imagePath);
  }
}
