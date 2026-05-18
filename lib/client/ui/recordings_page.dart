import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/audio_state.dart';
import '../../shared/models/models.dart';

class RecordingsPage extends ConsumerStatefulWidget {
  const RecordingsPage({super.key});

  @override
  ConsumerState<RecordingsPage> createState() => _RecordingsPageState();
}

class _RecordingsPageState extends ConsumerState<RecordingsPage> {
  Timer? _timer;
  String _projectPath = 'projects/default';

  @override
  void initState() {
    super.initState();
    _startDurationTimer();
  }

  void _startDurationTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      ref.read(audioProvider.notifier).tickDuration();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}.${twoDigits(duration.inMilliseconds.remainder(1000) ~/ 10)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('录音管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer(builder: (context, ref, child) {
        final state = ref.watch(audioProvider);

        return Column(
          children: [
            _buildRecordingControls(state),
            _buildDurationDisplay(state.duration),
            _buildWaveform(),
            Expanded(child: _buildRecordingList(state.recordings)),
          ],
        );
      }),
    );
  }

  Widget _buildRecordingControls(AudioState state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (state.status == RecordingStatus.idle || state.status == RecordingStatus.stopped)
            FloatingActionButton(
              onPressed: () => ref.read(audioProvider.notifier).startRecording(_projectPath),
              child: const Icon(Icons.mic),
            ),
          if (state.status == RecordingStatus.recording)
            Row(children: [
              FloatingActionButton(
                onPressed: () => ref.read(audioProvider.notifier).pauseRecording(),
                child: const Icon(Icons.pause),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                backgroundColor: Colors.red,
                onPressed: () => ref.read(audioProvider.notifier).stopRecording(),
                child: const Icon(Icons.stop),
              ),
            ]),
          if (state.status == RecordingStatus.paused)
            Row(children: [
              FloatingActionButton(
                onPressed: () => ref.read(audioProvider.notifier).resumeRecording(),
                child: const Icon(Icons.play_arrow),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                backgroundColor: Colors.red,
                onPressed: () => ref.read(audioProvider.notifier).stopRecording(),
                child: const Icon(Icons.stop),
              ),
            ]),
        ],
      ),
    );
  }

  Widget _buildDurationDisplay(Duration duration) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        _formatDuration(duration),
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildWaveform() {
    return Container(
      height: 80,
      color: Colors.grey[100],
      child: const Center(child: Text('波形可视化区域')),
    );
  }

  Widget _buildRecordingList(List<Recording> recordings) {
    if (recordings.isEmpty) {
      return const Center(child: Text('暂无录音'));
    }
    return ListView.builder(
      itemCount: recordings.length,
      itemBuilder: (context, index) {
        final recording = recordings[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.audio_file),
            title: Text(recording.name),
            subtitle: Text(_formatDuration(recording.duration)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: () => ref.read(audioProvider.notifier).playRecording(recording.path),
              ),
              IconButton(
                icon: const Icon(Icons.text_fields),
                onPressed: () => ref.read(audioProvider.notifier).transcribeRecording(recording),
              ),
            ]),
          ),
        );
      },
    );
  }
}
