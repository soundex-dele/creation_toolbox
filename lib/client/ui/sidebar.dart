import 'package:flutter/material.dart';

enum MenuItem {
  projects,
  files,
  recordings,
  copywriting,
  script,
  settings,
}

extension MenuItemExtension on MenuItem {
  String get label {
    switch (this) {
      case MenuItem.projects: return '工程管理';
      case MenuItem.files: return '文件浏览';
      case MenuItem.recordings: return '录音';
      case MenuItem.copywriting: return '文案生成';
      case MenuItem.script: return '脚本创作';
      case MenuItem.settings: return '设置';
    }
  }

  IconData get icon {
    switch (this) {
      case MenuItem.projects: return Icons.folder_open;
      case MenuItem.files: return Icons.file_copy;
      case MenuItem.recordings: return Icons.mic;
      case MenuItem.copywriting: return Icons.edit_note;
      case MenuItem.script: return Icons.description;
      case MenuItem.settings: return Icons.settings;
    }
  }
}

class Sidebar extends StatelessWidget {
  final MenuItem selectedItem;
  final ValueChanged<MenuItem> onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedItem,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.video_library, size: 48, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  '短视频创作工具',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '一站式视频创作平台',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ...MenuItem.values.map((item) {
            return _buildMenuItem(
              icon: item.icon,
              label: item.label,
              item: item,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required MenuItem item,
  }) {
    final isSelected = selectedItem == item;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.blue : null),
      title: Text(label),
      selected: isSelected,
      selectedColor: Colors.blue,
      onTap: () => onItemSelected(item),
    );
  }
}
