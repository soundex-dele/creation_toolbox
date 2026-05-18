import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/script_service.dart';
import '../../shared/models/models.dart';

class ScriptState {
  final List<Script> scripts;
  final Script? currentScript;
  final bool isLoading;
  final String? error;

  ScriptState({
    this.scripts = const [],
    this.currentScript,
    this.isLoading = false,
    this.error,
  });

  ScriptState copyWith({
    List<Script>? scripts,
    Script? currentScript,
    bool? isLoading,
    String? error,
  }) {
    return ScriptState(
      scripts: scripts ?? this.scripts,
      currentScript: currentScript ?? this.currentScript,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ScriptNotifier extends StateNotifier<ScriptState> {
  final ScriptService _service;

  ScriptNotifier(this._service) : super(ScriptState());

  Future<void> createScript(String title, String projectId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final script = await _service.createScript(title, projectId);
      state = state.copyWith(
        isLoading: false,
        scripts: [...state.scripts, script],
        currentScript: script,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadScripts(String projectId) async {
    state = state.copyWith(isLoading: true);
    final scripts = await _service.getScripts(projectId);
    state = state.copyWith(isLoading: false, scripts: scripts);
  }

  void selectScript(Script script) {
    state = state.copyWith(currentScript: script);
  }

  Future<void> addScene(String title, String description, Duration duration) async {
    if (state.currentScript == null) return;

    final scene = Scene(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      duration: duration,
      order: state.currentScript!.scenes.length,
    );

    final updated = await _service.addScene(state.currentScript!, scene);
    state = state.copyWith(currentScript: updated);
  }

  Future<void> updateScene(Scene scene) async {
    if (state.currentScript == null) return;

    final updated = await _service.updateScene(state.currentScript!, scene);
    state = state.copyWith(currentScript: updated);
  }

  Future<void> removeScene(String sceneId) async {
    if (state.currentScript == null) return;

    final updated = await _service.removeScene(state.currentScript!, sceneId);
    state = state.copyWith(currentScript: updated);
  }

  Future<String> exportScript() async {
    if (state.currentScript == null) return '';
    return await _service.exportScript(state.currentScript!);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final scriptProvider = StateNotifierProvider<ScriptNotifier, ScriptState>(
  (ref) => ScriptNotifier(ScriptService()),
);
