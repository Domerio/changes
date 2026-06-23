import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/collection/data/datasources/collection_local_datasource.dart';
import 'features/collection/data/repositories/collection_repository_impl.dart';
import 'features/collection/domain/repositories/collection_repository.dart';
import 'features/alignment/data/datasources/photo_local_datasource.dart';
import 'features/alignment/data/repositories/photo_repository_impl.dart';
import 'features/alignment/domain/repositories/photo_repository.dart';
import 'features/collection/presentation/bloc/collection_bloc.dart';

/// 应用根组件
/// 配置全局依赖注入和主题
class TimeLapseRecordApp extends StatelessWidget {
  const TimeLapseRecordApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 创建数据源实例
    final collectionLocalDataSource = CollectionLocalDataSource();
    final photoLocalDataSource = PhotoLocalDataSource();

    // 创建仓库实例
    final CollectionRepository collectionRepository =
        CollectionRepositoryImpl(collectionLocalDataSource);
    final PhotoRepository photoRepository =
        PhotoRepositoryImpl(photoLocalDataSource);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CollectionRepository>.value(
          value: collectionRepository,
        ),
        RepositoryProvider<PhotoRepository>.value(
          value: photoRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CollectionBloc>(
            create: (context) => CollectionBloc(
              collectionRepository: collectionRepository,
              photoRepository: photoRepository,
            )..add(LoadCollections()),
          ),
        ],
        child: MaterialApp.router(
          title: '时间变化记录',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
