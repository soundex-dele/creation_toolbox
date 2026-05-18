import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/copywriting_state.dart';
import '../../shared/models/models.dart';

class CopywritingPage extends ConsumerStatefulWidget {
  const CopywritingPage({super.key});

  @override
  ConsumerState<CopywritingPage> createState() => _CopywritingPageState();
}

class _CopywritingPageState extends ConsumerState<CopywritingPage> {
  final TextEditingController _topicController = TextEditingController();
  CopywritingStyle _selectedStyle = CopywritingStyle.funny;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('文案生成'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              final current = ref.read(copywritingProvider).currentCopywriting;
              if (current != null) {
                ref.read(copywritingProvider.notifier).save(current);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('保存成功')),
                );
              }
            },
          ),
        ],
      ),
      body: Consumer(builder: (context, ref, child) {
        final state = ref.watch(copywritingProvider);

        return Column(
          children: [
            _buildInputSection(),
            _buildStyleSelector(),
            _buildGenerateButton(state.isGenerating),
            Expanded(child: _buildContentSection(state)),
          ],
        );
      }),
    );
  }

  Widget _buildInputSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _topicController,
        decoration: const InputDecoration(
          labelText: '输入主题',
          hintText: '例如：分享一个有趣的故事',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildStyleSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('选择风格：'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: CopywritingStyle.values.map((style) {
              return ChoiceChip(
                label: Text(style.label),
                selected: _selectedStyle == style,
                onSelected: (selected) {
                  setState(() => _selectedStyle = style);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton(bool isGenerating) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: isGenerating ? null : () {
          if (_topicController.text.isNotEmpty) {
            ref.read(copywritingProvider.notifier).generate(
              _topicController.text,
              _selectedStyle,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        child: isGenerating
          ? const CircularProgressIndicator()
          : const Text('生成文案', style: TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _buildContentSection(CopywritingState state) {
    if (state.error != null) {
      return Center(child: Text(state.error!));
    }

    if (state.currentCopywriting == null) {
      return const Center(child: Text('生成的文案将显示在这里'));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.currentCopywriting!.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '风格：${state.currentCopywriting!.style.label}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Text(
                  state.currentCopywriting!.content,
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
