class ExamCountdownModel {
  ExamCountdownModel({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.examDate,
    required this.examName,
  });

  final int id;
  final int userId;
  final int subjectId;
  final String examDate;
  final String examName;

  factory ExamCountdownModel.fromMap(Map<String, Object?> map) {
    return ExamCountdownModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      subjectId: map['subject_id'] as int,
      examDate: map['exam_date'] as String? ?? '',
      examName: map['exam_name'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'subject_id': subjectId,
        'exam_date': examDate,
        'exam_name': examName,
      };
}
