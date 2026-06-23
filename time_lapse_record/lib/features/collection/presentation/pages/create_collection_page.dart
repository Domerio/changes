import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/collection_bloc.dart';
import '../../../../core/constants/enums.dart';

/// 创建合集页面
class CreateCollectionPage extends StatefulWidget {
  const CreateCollectionPage({super.key});

  @override
  State<CreateCollectionPage> createState() => _CreateCollectionPageState();
}

class _CreateCollectionPageState extends State<CreateCollectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  CollectionType _selectedType = CollectionType.plantGrowth;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('创建合集'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 标题输入
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '合集名称',
                hintText: '输入合集名称',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入合集名称';
                }
                if (value.length < 2 || value.length > 30) {
                  return '合集名称长度应为2-30个字符';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // 类型选择
            Text(
              '选择合集类型',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CollectionType.values.map((type) {
                final isSelected = type == _selectedType;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(type.emoji),
                      const SizedBox(width: 4),
                      Text(type.label),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedType = type;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // 创建按钮
            ElevatedButton(
              onPressed: _createCollection,
              child: const Text('创建合集'),
            ),
          ],
        ),
      ),
    );
  }

  void _createCollection() {
    if (_formKey.currentState!.validate()) {
      context.read<CollectionBloc>().add(
            CreateCollection(
              title: _titleController.text.trim(),
              type: _selectedType.name,
            ),
          );
      context.pop();
    }
  }
}
