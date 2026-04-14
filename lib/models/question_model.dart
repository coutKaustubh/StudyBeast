class QuestionModel {
  QuestionModel({
    required this.id,
    required this.materialId,
    required this.subjectId,
    required this.userId,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    required this.questionType,
    required this.difficulty,
    required this.timesSeen,
    required this.timesCorrect,
    this.lastSeen,
    required this.createdAt,
  });

  final int id;
  final int materialId;
  final int subjectId;
  final int userId;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctAnswer;
  final String questionType;
  final String difficulty;
  final int timesSeen;
  final int timesCorrect;
  final String? lastSeen;
  final String createdAt;

  factory QuestionModel.fromMap(Map<String, Object?> map) {
    return QuestionModel(
      id: map['id'] as int,
      materialId: map['material_id'] as int,
      subjectId: map['subject_id'] as int,
      userId: map['user_id'] as int,
      questionText: map['question_text'] as String? ?? '',
      optionA: map['option_a'] as String? ?? '',
      optionB: map['option_b'] as String? ?? '',
      optionC: map['option_c'] as String? ?? '',
      optionD: map['option_d'] as String? ?? '',
      correctAnswer: map['correct_answer'] as String? ?? 'A',
      questionType: map['question_type'] as String? ?? 'mcq',
      difficulty: map['difficulty'] as String? ?? 'medium',
      timesSeen: (map['times_seen'] as int?) ?? 0,
      timesCorrect: (map['times_correct'] as int?) ?? 0,
      lastSeen: map['last_seen'] as String?,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'material_id': materialId,
        'subject_id': subjectId,
        'user_id': userId,
        'question_text': questionText,
        'option_a': optionA,
        'option_b': optionB,
        'option_c': optionC,
        'option_d': optionD,
        'correct_answer': correctAnswer,
        'question_type': questionType,
        'difficulty': difficulty,
        'times_seen': timesSeen,
        'times_correct': timesCorrect,
        'last_seen': lastSeen,
        'created_at': createdAt,
      };
}
