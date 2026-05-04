class Project {
  final String name;
  final String path;
  final int fileCount;
  final DateTime lastModified;

  Project({
    required this.name,
    required this.path,
    required this.fileCount,
    required this.lastModified,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      name: json['name'] as String,
      path: json['path'] as String,
      fileCount: json['fileCount'] as int,
      lastModified: DateTime.parse(json['lastModified'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'fileCount': fileCount,
      'lastModified': lastModified.toIso8601String(),
    };
  }
}
