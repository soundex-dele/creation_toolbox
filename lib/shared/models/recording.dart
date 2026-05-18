class Recording {
  final String id;
  final String name;
  final String path;
  final Duration duration;
  final DateTime createdAt;
  final String? transcription;

  Recording({
    required this.id,
    required this.name,
    required this.path,
    required this.duration,
    required this.createdAt,
    this.transcription,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'duration': duration.inMilliseconds,
      'createdAt': createdAt.toIso8601String(),
      'transcription': transcription,
    };
  }

  static Recording fromJson(Map<String, dynamic> json) {
    return Recording(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      duration: Duration(milliseconds: json['duration']),
      createdAt: DateTime.parse(json['createdAt']),
      transcription: json['transcription'],
    );
  }
}
