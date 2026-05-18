import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'sidebar.dart';
import 'projects_page.dart';
import 'file_browser_page.dart';
import 'recordings_page.dart';
import 'copywriting_page.dart';
import 'script_page.dart';
import 'settings_page.dart';
import '../../shared/models/models.dart';
import '../state/connection_state.dart';
import '../state/project_state.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  MenuItem _selectedItem = MenuItem.projects;
  Project? _selectedProject;

  void _onMenuItemSelected(MenuItem item) {
    setState(() {
      _selectedItem = item;
      if (item != MenuItem.files) {
        _selectedProject = null;
      }
    });
  }

  void _onProjectSelected(Project project) {
    setState(() {
      _selectedProject = project;
      _selectedItem = MenuItem.files;
    });
  }

  Widget _buildCurrentPage() {
    switch (_selectedItem) {
      case MenuItem.projects:
        return ProjectsPage(
          onProjectSelected: _onProjectSelected,
        );
      case MenuItem.files:
        if (_selectedProject != null) {
          return FileBrowserPage(project: _selectedProject!);
        }
        return ProjectsPage(
          onProjectSelected: _onProjectSelected,
        );
      case MenuItem.recordings:
        return const RecordingsPage();
      case MenuItem.copywriting:
        return const CopywritingPage();
      case MenuItem.script:
        return const ScriptPage();
      case MenuItem.settings:
        return const SettingsPage();
      default:
        return ProjectsPage(
          onProjectSelected: _onProjectSelected,
        );
    }
  }

  Widget? _buildFloatingActionButton() {
    switch (_selectedItem) {
      case MenuItem.projects:
        return FloatingActionButton(
          onPressed: () => _showCreateProjectDialog(),
          child: const Icon(Icons.add),
        );
      case MenuItem.files:
        if (_selectedProject != null) {
          return FloatingActionButton(
            onPressed: () => _openFileBrowser(),
            child: const Icon(Icons.upload_file),
          );
        }
        return null;
      case MenuItem.recordings:
      case MenuItem.copywriting:
      case MenuItem.script:
        return null;
      default:
        return null;
    }
  }

  void _showCreateProjectDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建工程'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '工程名称',
            hintText: '我的视频工程',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              Navigator.pop(context);

              try {
                await ref.read(projectProvider.notifier).createProject(name);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('工程 "$name" 已创建')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('创建工程失败: $e')),
                  );
                }
              }
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _openFileBrowser() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('上传文件到工程')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serverUrl = ref.watch(connectionProvider).serverUrl;

    return Scaffold(
      appBar: AppBar(
        title: _buildTitle(),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
          if (serverUrl != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.cloud, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    serverUrl.replaceFirst('http://', ''),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
      drawer: Sidebar(
        selectedItem: _selectedItem,
        onItemSelected: _onMenuItemSelected,
      ),
      body: _buildCurrentPage(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildTitle() {
    switch (_selectedItem) {
      case MenuItem.projects:
        return const Text('工程管理');
      case MenuItem.files:
        return _selectedProject != null
            ? Text(_selectedProject!.name)
            : const Text('文件管理');
      case MenuItem.recordings:
        return const Text('录音管理');
      case MenuItem.copywriting:
        return const Text('文案生成');
      case MenuItem.script:
        return const Text('脚本创作');
      case MenuItem.settings:
        return const Text('设置');
      default:
        return const Text('短视频创作工具');
    }
  }
}
