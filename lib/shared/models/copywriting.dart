enum CopywritingStyle {
  funny,
  emotional,
  informative,
  science,
  marketing,
}

extension CopywritingStyleExtension on CopywritingStyle {
  String get label {
    switch (this) {
      case CopywritingStyle.funny: return '搞笑';
      case CopywritingStyle.emotional: return '情感';
      case CopywritingStyle.informative: return '干货';
      case CopywritingStyle.science: return '科普';
      case CopywritingStyle.marketing: return '营销';
    }
  }
}

class Copywriting {
  final String id;
  final String title;
  final String content;
  final CopywritingStyle style;
  final DateTime createdAt;
  final String? projectId;

  Copywriting({
    required this.id,
    required this.title,
    required this.content,
    required this.style,
    required this.createdAt,
    this.projectId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'style': style.name,
      'createdAt': createdAt.toIso8601String(),
      'projectId': projectId,
    };
  }

  static Copywriting fromJson(Map<String, dynamic> json) {
    return Copywriting(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      style: CopywritingStyle.values.byName(json['style']),
      createdAt: DateTime.parse(json['createdAt']),
      projectId: json['projectId'],
    );
  }
}
