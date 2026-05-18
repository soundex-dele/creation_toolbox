import '../../shared/models/models.dart';

class ScriptService {
  Future<Script> createScript(String title, String projectId) async {
    await Future.delayed(const Duration(seconds: 1));
    return Script(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      projectId: projectId,
      scenes: [],
      createdAt: DateTime.now(),
    );
  }

  Future<List<Script>> getScripts(String projectId) async {
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }

  Future<Script> addScene(Script script, Scene scene) async {
    await Future.delayed(const Duration(seconds: 1));
    return Script(
      id: script.id,
      title: script.title,
      projectId: script.projectId,
      scenes: [...script.scenes, scene],
      createdAt: script.createdAt,
    );
  }

  Future<Script> updateScene(Script script, Scene updatedScene) async {
    await Future.delayed(const Duration(seconds: 1));
    return Script(
      id: script.id,
      title: script.title,
      projectId: script.projectId,
      scenes: script.scenes.map((s) => s.id == updatedScene.id ? updatedScene : s).toList(),
      createdAt: script.createdAt,
    );
  }

  Future<Script> removeScene(Script script, String sceneId) async {
    await Future.delayed(const Duration(seconds: 1));
    return Script(
      id: script.id,
      title: script.title,
      projectId: script.projectId,
      scenes: script.scenes.where((s) => s.id != sceneId).toList(),
      createdAt: script.createdAt,
    );
  }

  Future<String> exportScript(Script script) async {
    await Future.delayed(const Duration(seconds: 1));
    String content = '=== ${script.title} ===\n\n';
    for (var scene in script.scenes) {
      content += '场景 ${scene.order + 1}: ${scene.title}\n';
      content += '时长: ${scene.duration.inSeconds}秒\n';
      content += '描述: ${scene.description}\n\n';
    }
    return content;
  }
}
