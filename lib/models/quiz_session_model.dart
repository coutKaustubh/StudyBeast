class QuizSessionModel {
  QuizSessionModel({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeTakenSeconds,
    required this.difficulty,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final int subjectId;
  final int totalQuestions;
  final int correctAnswers;
  final int timeTakenSeconds;
  final String difficulty;
  final String createdAt;

  factory QuizSessionModel.fromMap(Map<String, Object?> map) {
    return QuizSessionModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      subjectId: map['subject_id'] as int,
      totalQuestions: map['total_questions'] as int? ?? 0,
      correctAnswers: map['correct_answers'] as int? ?? 0,
      timeTakenSeconds: map['time_taken_seconds'] as int? ?? 0,
      difficulty: map['difficulty'] as String? ?? 'mixed',
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'subject_id': subjectId,
        'total_questions': totalQuestions,
        'correct_answers': correctAnswers,
        'time_taken_seconds': timeTakenSeconds,
        'difficulty': difficulty,
        'created_at': createdAt,
      };
}
