class Script {
  final String id;
  final String title;
  final String projectId;
  final List<Scene> scenes;
  final DateTime createdAt;

  Script({
    required this.id,
    required this.title,
    required this.projectId,
    this.scenes = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'projectId': projectId,
      'scenes': scenes.map((s) => s.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Script fromJson(Map<String, dynamic> json) {
    return Script(
      id: json['id'],
      title: json['title'],
      projectId: json['projectId'],
      scenes: (json['scenes'] as List).map((s) => Scene.fromJson(s)).toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class Scene {
  final String id;
  final String title;
  final String description;
  final String? imagePath;
  final Duration duration;
  final int order;

  Scene({
    required this.id,
    required this.title,
    required this.description,
    this.imagePath,
    this.duration = const Duration(seconds: 5),
    required this.order,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'duration': duration.inSeconds,
      'order': order,
    };
  }

  static Scene fromJson(Map<String, dynamic> json) {
    return Scene(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      imagePath: json['imagePath'],
      duration: Duration(seconds: json['duration'] ?? 5),
      order: json['order'],
    );
  }
}
