import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/audio_service.dart';
import '../../shared/models/models.dart';

enum RecordingStatus { idle, recording, paused, stopped }

class AudioState {
  final RecordingStatus status;
  final Duration duration;
  final List<Recording> recordings;
  final String? error;

  AudioState({
    this.status = RecordingStatus.idle,
    this.duration = Duration.zero,
    this.recordings = const [],
    this.error,
  });

  AudioState copyWith({
    RecordingStatus? status,
    Duration? duration,
    List<Recording>? recordings,
    String? error,
  }) {
    return AudioState(
      status: status ?? this.status,
      duration: duration ?? this.duration,
      recordings: recordings ?? this.recordings,
      error: error ?? this.error,
    );
  }
}

class AudioNotifier extends StateNotifier<AudioState> {
  final AudioService _audioService;

  AudioNotifier(this._audioService) : super(AudioState());

  Future<void> startRecording(String projectPath) async {
    try {
      await _audioService.startRecording(projectPath);
      state = state.copyWith(status: RecordingStatus.recording);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> pauseRecording() async {
    await _audioService.pauseRecording();
    state = state.copyWith(status: RecordingStatus.paused);
  }

  Future<void> resumeRecording() async {
    await _audioService.resumeRecording();
    state = state.copyWith(status: RecordingStatus.recording);
  }

  Future<void> stopRecording() async {
    final recording = await _audioService.stopRecording();
    state = state.copyWith(
      status: RecordingStatus.stopped,
      recordings: [...state.recordings, recording],
    );
  }

  Future<void> transcribeRecording(Recording recording) async {
    final transcription = await _audioService.transcribe(recording);
    final updated = state.recordings.map((r) =>
      r.id == recording.id ? Recording(
        id: r.id,
        name: r.name,
        path: r.path,
        duration: r.duration,
        createdAt: r.createdAt,
        transcription: transcription,
      ) : r
    ).toList();
    state = state.copyWith(recordings: updated);
  }

  Future<void> playRecording(String path) async {
    await _audioService.playRecording(path);
  }

  void stopPlaying() {
    _audioService.stopPlaying();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void tickDuration() {
    if (state.status == RecordingStatus.recording) {
      state = state.copyWith(
        duration: state.duration + const Duration(milliseconds: 100)
      );
    }
  }
}

final audioProvider = StateNotifierProvider<AudioNotifier, AudioState>(
  (ref) => AudioNotifier(AudioService()),
);
