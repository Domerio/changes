import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/collection/presentation/pages/collection_list_page.dart';
import '../../features/collection/presentation/pages/collection_detail_page.dart';
import '../../features/collection/presentation/pages/create_collection_page.dart';
import '../../features/camera/presentation/pages/capture_page.dart';
import '../../features/alignment/presentation/pages/alignment_page.dart';
import '../../features/stack_view/presentation/pages/stack_view_page.dart';
import '../../features/video/presentation/pages/video_generation_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/crop/presentation/pages/crop_page.dart';

/// 应用路由配置
/// 使用 go_router 管理页面导航
class AppRouter {
  AppRouter._();

  /// 路由名称
  static const String home = '/';
  static const String createCollection = '/collection/new';
  static const String collectionDetail = '/collection/:id';
  static const String capture = '/collection/:id/capture';
  static const String alignment = '/collection/:id/alignment';
  static const String crop = '/collection/:id/crop';
  static const String stackView = '/collection/:id/stack';
  static const String videoGeneration = '/collection/:id/video';
  static const String settings = '/settings';

  /// 全局路由导航器键
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  /// 路由配置
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: home,
    routes: [
      // 首页 - 合集列表
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const CollectionListPage(),
      ),

      // 创建合集
      GoRoute(
        path: createCollection,
        name: 'createCollection',
        builder: (context, state) => const CreateCollectionPage(),
      ),

      // 合集详情
      GoRoute(
        path: collectionDetail,
        name: 'collectionDetail',
        builder: (context, state) {
          final collectionId = state.pathParameters['id']!;
          return CollectionDetailPage(collectionId: collectionId);
        },
        routes: [
          // 拍照页面
          GoRoute(
            path: 'capture',
            name: 'capture',
            builder: (context, state) {
              final collectionId = state.pathParameters['id']!;
              return CapturePage(collectionId: collectionId);
            },
          ),

          // 照片对齐页面
          GoRoute(
            path: 'alignment',
            name: 'alignment',
            builder: (context, state) {
              final collectionId = state.pathParameters['id']!;
              final photoId = state.uri.queryParameters['photoId'];
              return AlignmentPage(
                collectionId: collectionId,
                photoId: photoId,
              );
            },
          ),

          // 图片裁剪页面
          GoRoute(
            path: 'crop',
            name: 'crop',
            builder: (context, state) {
              final collectionId = state.pathParameters['id']!;
              final imagePath = state.uri.queryParameters['imagePath']!;
              final photoId = state.uri.queryParameters['photoId']!;
              return CropPage(
                imagePath: imagePath,
                photoId: photoId,
                collectionId: collectionId,
              );
            },
          ),

          // 堆栈显示页面
          GoRoute(
            path: 'stack',
            name: 'stackView',
            builder: (context, state) {
              final collectionId = state.pathParameters['id']!;
              return StackViewPage(collectionId: collectionId);
            },
          ),

          // 视频生成页面
          GoRoute(
            path: 'video',
            name: 'videoGeneration',
            builder: (context, state) {
              final collectionId = state.pathParameters['id']!;
              return VideoGenerationPage(collectionId: collectionId);
            },
          ),
        ],
      ),

      // 设置页面
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}
