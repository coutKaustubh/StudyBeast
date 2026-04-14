class MaterialModel {
  MaterialModel({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.title,
    required this.rawText,
    this.imagePath,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final int subjectId;
  final String title;
  final String rawText;
  final String? imagePath;
  final String createdAt;

  factory MaterialModel.fromMap(Map<String, Object?> map) {
    return MaterialModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      subjectId: map['subject_id'] as int,
      title: map['title'] as String? ?? '',
      rawText: map['raw_text'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'subject_id': subjectId,
        'title': title,
        'raw_text': rawText,
        'image_path': imagePath,
        'created_at': createdAt,
      };
}
