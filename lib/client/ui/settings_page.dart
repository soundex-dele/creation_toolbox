import 'package:flutter/material.dart';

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
          ListTile(
            title: const Text('存储位置'),
            subtitle: const Text('设置文件存储目录'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Storage settings coming soon')),
              );
            },
          ),
          ListTile(
            title: const Text('网络设置'),
            subtitle: const Text('配置服务器连接'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Network settings coming soon')),
              );
            },
          ),
          ListTile(
            title: const Text('音频设置'),
            subtitle: const Text('配置录音参数'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Audio settings coming soon')),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('关于'),
            subtitle: const Text('版本 1.0.0'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('关于 Media Sync'),
                  content: const Text('视频资源同步工具\n\n版本 1.0.0\n\n一个跨平台的媒体资源管理应用'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
