class FlashcardModel {
  FlashcardModel({
    required this.id,
    required this.materialId,
    required this.subjectId,
    required this.userId,
    required this.frontText,
    required this.backText,
    required this.knownCount,
    required this.unknownCount,
    this.lastReviewed,
    required this.createdAt,
  });

  final int id;
  final int materialId;
  final int subjectId;
  final int userId;
  final String frontText;
  final String backText;
  final int knownCount;
  final int unknownCount;
  final String? lastReviewed;
  final String createdAt;

  factory FlashcardModel.fromMap(Map<String, Object?> map) {
    return FlashcardModel(
      id: map['id'] as int,
      materialId: map['material_id'] as int,
      subjectId: map['subject_id'] as int,
      userId: map['user_id'] as int,
      frontText: map['front_text'] as String? ?? '',
      backText: map['back_text'] as String? ?? '',
      knownCount: (map['known_count'] as int?) ?? 0,
      unknownCount: (map['unknown_count'] as int?) ?? 0,
      lastReviewed: map['last_reviewed'] as String?,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'material_id': materialId,
        'subject_id': subjectId,
        'user_id': userId,
        'front_text': frontText,
        'back_text': backText,
        'known_count': knownCount,
        'unknown_count': unknownCount,
        'last_reviewed': lastReviewed,
        'created_at': createdAt,
      };
}
