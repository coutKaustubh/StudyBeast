class SubjectModel {
  SubjectModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.emoji,
    required this.color,
    this.examDate,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String name;
  final String emoji;
  final String color;
  final String? examDate;
  final String createdAt;

  factory SubjectModel.fromMap(Map<String, Object?> map) {
    return SubjectModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      name: map['name'] as String? ?? '',
      emoji: map['emoji'] as String? ?? '📚',
      color: map['color'] as String? ?? '#6C63FF',
      examDate: map['exam_date'] as String?,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'emoji': emoji,
        'color': color,
        'exam_date': examDate,
        'created_at': createdAt,
      };
}
