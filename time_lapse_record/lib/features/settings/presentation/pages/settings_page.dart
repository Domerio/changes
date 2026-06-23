import 'package:flutter/material.dart';

/// 设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        children: [
          // 拍照设置
          _buildSectionHeader(context, '拍照设置'),
          ListTile(
            leading: const Icon(Icons.grid_on),
            title: const Text('默认基准线类型'),
            subtitle: const Text('网格'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.opacity),
            title: const Text('参考帧默认透明度'),
            subtitle: const Text('50%'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.vibration),
            title: const Text('拍照震动反馈'),
            trailing: Switch(
              value: true,
              onChanged: (value) {},
            ),
          ),

          const Divider(),

          // 提醒设置
          _buildSectionHeader(context, '提醒设置'),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('拍照提醒'),
            trailing: Switch(
              value: false,
              onChanged: (value) {},
            ),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('提醒频率'),
            subtitle: const Text('每天'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const Divider(),

          // 存储设置
          _buildSectionHeader(context, '存储设置'),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('存储位置'),
            subtitle: const Text('本地存储'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: const Text('云端备份'),
            subtitle: const Text('未开启'),
            trailing: Switch(
              value: false,
              onChanged: (value) {},
            ),
          ),

          const Divider(),

          // 关于
          _buildSectionHeader(context, '关于'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('版本'),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('用户协议'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('隐私政策'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
