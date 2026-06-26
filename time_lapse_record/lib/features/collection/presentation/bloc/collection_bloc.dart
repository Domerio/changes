import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/collection.dart';
import '../../domain/repositories/collection_repository.dart';
import '../../../alignment/domain/repositories/photo_repository.dart';
import '../../../../core/constants/enums.dart';

// Events
abstract class CollectionEvent extends Equatable {
  const CollectionEvent();

  @override
  List<Object?> get props => [];
}

/// 加载所有合集
class LoadCollections extends CollectionEvent {}

/// 创建合集
class CreateCollection extends CollectionEvent {
  final String title;
  final String type;

  const CreateCollection({required this.title, required this.type});

  @override
  List<Object?> get props => [title, type];
}

/// 更新合集
class UpdateCollection extends CollectionEvent {
  final Collection collection;

  const UpdateCollection(this.collection);

  @override
  List<Object?> get props => [collection];
}

/// 删除合集
class DeleteCollection extends CollectionEvent {
  final String collectionId;

  const DeleteCollection(this.collectionId);

  @override
  List<Object?> get props => [collectionId];
}

/// 刷新合集
class RefreshCollections extends CollectionEvent {}

// States
abstract class CollectionState extends Equatable {
  const CollectionState();

  @override
  List<Object?> get props => [];
}

/// 初始状态
class CollectionInitial extends CollectionState {}

/// 加载中状态
class CollectionLoading extends CollectionState {}

/// 加载成功状态
class CollectionLoaded extends CollectionState {
  final List<Collection> collections;

  const CollectionLoaded(this.collections);

  @override
  List<Object?> get props => [collections];
}

/// 加载失败状态
class CollectionError extends CollectionState {
  final String message;

  const CollectionError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 操作成功状态
class CollectionOperationSuccess extends CollectionState {
  final String message;

  const CollectionOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class CollectionBloc extends Bloc<CollectionEvent, CollectionState> {
  final CollectionRepository collectionRepository;
  final PhotoRepository photoRepository;

  CollectionBloc({
    required this.collectionRepository,
    required this.photoRepository,
  }) : super(CollectionInitial()) {
    on<LoadCollections>(_onLoadCollections);
    on<CreateCollection>(_onCreateCollection);
    on<UpdateCollection>(_onUpdateCollection);
    on<DeleteCollection>(_onDeleteCollection);
    on<RefreshCollections>(_onRefreshCollections);
  }

  Future<void> _onLoadCollections(
    LoadCollections event,
    Emitter<CollectionState> emit,
  ) async {
    emit(CollectionLoading());
    try {
      final collections = await collectionRepository.getAllCollections();
      emit(CollectionLoaded(collections));
    } catch (e) {
      emit(CollectionError('加载合集失败: $e'));
    }
  }

  Future<void> _onCreateCollection(
    CreateCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final collection = Collection(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: event.title,
        type: _parseCollectionType(event.type),
        createdAt: now,
        updatedAt: now,
      );
      await collectionRepository.createCollection(collection);
      add(LoadCollections());
    } catch (e) {
      emit(CollectionError('创建合集失败: $e'));
    }
  }

  Future<void> _onUpdateCollection(
    UpdateCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await collectionRepository.updateCollection(event.collection);
      add(LoadCollections());
    } catch (e) {
      emit(CollectionError('更新合集失败: $e'));
    }
  }

  Future<void> _onDeleteCollection(
    DeleteCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      // 先删除合集中的所有照片
      await photoRepository.deletePhotosByCollectionId(event.collectionId);
      // 再删除合集
      await collectionRepository.deleteCollection(event.collectionId);
      add(LoadCollections());
    } catch (e) {
      emit(CollectionError('删除合集失败: $e'));
    }
  }

  Future<void> _onRefreshCollections(
    RefreshCollections event,
    Emitter<CollectionState> emit,
  ) async {
    add(LoadCollections());
  }

  CollectionType _parseCollectionType(String type) {
    return CollectionType.values.firstWhere(
      (t) => t.name == type,
      orElse: () => CollectionType.custom,
    );
  }
}
