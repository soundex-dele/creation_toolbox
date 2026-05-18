import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/script_state.dart';
import '../../shared/models/models.dart';

class ScriptPage extends ConsumerStatefulWidget {
  const ScriptPage({super.key});

  @override
  ConsumerState<ScriptPage> createState() => _ScriptPageState();
}

class _ScriptPageState extends ConsumerState<ScriptPage> {
  final TextEditingController _titleController = TextEditingController();

  void _showCreateScriptDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建脚本'),
        content: TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: '脚本标题'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                ref.read(scriptProvider.notifier).createScript(
                  _titleController.text,
                  'default',
                );
                _titleController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _showAddSceneDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加场景'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: '场景标题'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: '场景描述'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                ref.read(scriptProvider.notifier).addScene(
                  titleController.text,
                  descController.text,
                  const Duration(seconds: 5),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('脚本创作'),
        actions: [
          Consumer(builder: (context, ref, child) {
            final script = ref.watch(scriptProvider).currentScript;
            return IconButton(
              icon: const Icon(Icons.download),
              onPressed: script != null ? () async {
                await ref.read(scriptProvider.notifier).exportScript();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('脚本已导出，共${script.scenes.length}个场景')),
                  );
                }
              } : null,
            );
          }),
        ],
      ),
      body: Consumer(builder: (context, ref, child) {
        final state = ref.watch(scriptProvider);

        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.currentScript == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('暂无脚本'),
                ElevatedButton(
                  onPressed: _showCreateScriptDialog,
                  child: const Text('创建脚本'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildScriptHeader(state.currentScript!),
            Expanded(child: _buildSceneList(state.currentScript!.scenes)),
          ],
        );
      }),
      floatingActionButton: Consumer(builder: (context, ref, child) {
        final hasScript = ref.watch(scriptProvider).currentScript != null;
        if (!hasScript) return const SizedBox.shrink();
        return FloatingActionButton(
          onPressed: _showAddSceneDialog,
          child: const Icon(Icons.add),
        );
      }),
    );
  }

  Widget _buildScriptHeader(Script script) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              script.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('场景数量: ${script.scenes.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildSceneList(List<Scene> scenes) {
    if (scenes.isEmpty) {
      return const Center(child: Text('点击下方按钮添加场景'));
    }

    return ListView.builder(
      itemCount: scenes.length,
      itemBuilder: (context, index) {
        final scene = scenes[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Text('${index + 1}'),
            ),
            title: Text(scene.title),
            subtitle: Text(scene.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${scene.duration.inSeconds}秒'),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => ref.read(scriptProvider.notifier).removeScene(scene.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
