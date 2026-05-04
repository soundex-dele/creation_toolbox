class FileSystemItem {
  final String name;
  final String path;
  final bool isDirectory;
  final int? size;
  final DateTime lastModified;
  final String? thumbnailUrl;

  FileSystemItem({
    required this.name,
    required this.path,
    required this.isDirectory,
    this.size,
    required this.lastModified,
    this.thumbnailUrl,
  });

  factory FileSystemItem.fromJson(Map<String, dynamic> json) {
    return FileSystemItem(
      name: json['name'] as String,
      path: json['path'] as String,
      isDirectory: json['isDirectory'] as bool,
      size: json['size'] as int?,
      lastModified: DateTime.parse(json['lastModified'] as String),
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'isDirectory': isDirectory,
      'size': size,
      'lastModified': lastModified.toIso8601String(),
      'thumbnailUrl': thumbnailUrl,
    };
  }

  String get extension {
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  bool get isImage => ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(extension);
  bool get isVideo => ['mp4', 'mov', 'avi', 'mkv', 'webm', 'flv'].contains(extension);
}
