import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../shared/models/models.dart';

class AudioService {
  final Record _audioRecorder = Record();
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentRecordingPath;

  Future<bool> hasPermission() async {
    return await _audioRecorder.hasPermission();
  }

  Future<void> startRecording(String projectPath) async {
    if (await hasPermission()) {
      _currentRecordingPath = '$projectPath/recording_${DateTime.now().millisecondsSinceEpoch}.wav';
      await _audioRecorder.start(
        path: _currentRecordingPath!,
        encoder: AudioEncoder.wav,
      );
    }
  }

  Future<void> pauseRecording() async {
    await _audioRecorder.pause();
  }

  Future<void> resumeRecording() async {
    await _audioRecorder.resume();
  }

  Future<Recording> stopRecording() async {
    final path = await _audioRecorder.stop();
    final duration = await _audioPlayer.getDuration() ?? Duration.zero;

    return Recording(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: path!.split('/').last,
      path: path,
      duration: duration,
      createdAt: DateTime.now(),
    );
  }

  Future<String> transcribe(Recording recording) async {
    await Future.delayed(const Duration(seconds: 2));
    return "这是一段录音的转文字内容，可以根据实际录音内容进行语音转文字处理。";
  }

  Future<void> playRecording(String path) async {
    await _audioPlayer.play(DeviceFileSource(path));
  }

  Future<void> stopPlaying() async {
    await _audioPlayer.stop();
  }

  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
  }
}
