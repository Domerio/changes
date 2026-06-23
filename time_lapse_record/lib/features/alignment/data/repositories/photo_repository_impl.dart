import '../../domain/repositories/photo_repository.dart';
import '../datasources/photo_local_datasource.dart';
import '../models/photo_model.dart';
import '../../domain/entities/photo.dart';

/// 照片仓库实现
/// 负责照片数据的增删改查操作
class PhotoRepositoryImpl implements PhotoRepository {
  final PhotoLocalDataSource _localDataSource;

  PhotoRepositoryImpl(this._localDataSource);

  @override
  Future<List<Photo>> getPhotosByCollectionId(String collectionId) async {
    final models = await _localDataSource.getPhotosByCollectionId(collectionId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Photo?> getPhotoById(String id) async {
    final model = await _localDataSource.getPhotoById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addPhoto(Photo photo) async {
    final model = PhotoModel.fromEntity(photo);
    await _localDataSource.insertPhoto(model);
  }

  @override
  Future<void> updatePhoto(Photo photo) async {
    final model = PhotoModel.fromEntity(photo);
    await _localDataSource.updatePhoto(model);
  }

  @override
  Future<void> deletePhoto(String id) async {
    await _localDataSource.deletePhoto(id);
  }

  @override
  Future<void> deletePhotosByCollectionId(String collectionId) async {
    await _localDataSource.deletePhotosByCollectionId(collectionId);
  }

  @override
  Future<Photo?> getLastPhoto(String collectionId) async {
    final model = await _localDataSource.getLastPhoto(collectionId);
    return model?.toEntity();
  }
}
