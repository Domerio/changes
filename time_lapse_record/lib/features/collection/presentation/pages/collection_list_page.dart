import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/collection_bloc.dart';
import '../widgets/collection_card.dart';
import '../../../../core/constants/enums.dart';

/// 合集列表页面
/// 首页展示所有合集卡片
class CollectionListPage extends StatefulWidget {
  const CollectionListPage({super.key});

  @override
  State<CollectionListPage> createState() => _CollectionListPageState();
}

class _CollectionListPageState extends State<CollectionListPage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当应用从后台恢复时刷新列表
    if (state == AppLifecycleState.resumed) {
      context.read<CollectionBloc>().add(LoadCollections());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('时间变化记录'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<CollectionBloc, CollectionState>(
        builder: (context, state) {
          if (state is CollectionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CollectionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<CollectionBloc>().add(LoadCollections()),
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          if (state is CollectionLoaded) {
            if (state.collections.isEmpty) {
              return _buildEmptyState(context);
            }
            return _buildCollectionGrid(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/collection/new'),
        icon: const Icon(Icons.add),
        label: const Text('新建合集'),
      ),
    );
  }

  /// 构建空状态视图
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '还没有合集',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '创建第一个合集，开始记录变化',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/collection/new'),
            icon: const Icon(Icons.add),
            label: const Text('创建合集'),
          ),
        ],
      ),
    );
  }

  /// 构建合集网格
  Widget _buildCollectionGrid(BuildContext context, CollectionLoaded state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<CollectionBloc>().add(RefreshCollections());
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: state.collections.length,
        itemBuilder: (context, index) {
          final collection = state.collections[index];
          return CollectionCard(
            collection: collection,
            onTap: () {
              context.push('/collection/${collection.id}').then((_) {
                context.read<CollectionBloc>().add(LoadCollections());
              });
            },
            onDelete: () => _showDeleteDialog(context, collection.id),
          );
        },
      ),
    );
  }

  /// 显示删除确认对话框
  void _showDeleteDialog(BuildContext context, String collectionId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除合集'),
        content: const Text('确定要删除这个合集吗？删除后无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<CollectionBloc>()
                  .add(DeleteCollection(collectionId));
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
