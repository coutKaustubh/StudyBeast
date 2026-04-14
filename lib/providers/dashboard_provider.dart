import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';

class RecentQuizSessionRow {
  RecentQuizSessionRow({
    required this.subjectId,
    required this.subjectName,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.createdAtIso,
  });

  final int subjectId;
  final String subjectName;
  final int totalQuestions;
  final int correctAnswers;
  final String createdAtIso;

  double get scorePercent => totalQuestions == 0 ? 0 : (correctAnswers * 100.0) / totalQuestions;
}

class NearestExamInfo {
  NearestExamInfo({
    required this.subjectId,
    required this.subjectName,
    required this.examDate,
  });

  final int subjectId;
  final String subjectName;
  final DateTime examDate;

  String get examLabel => subjectName;
}

class DashboardProvider extends ChangeNotifier {
  bool loading = true;
  int streakDays = 0;
  List<bool> last7DaysStudied = List.filled(7, false);
  int totalQuestionsPracticed = 0;
  double quizAccuracyPercent = 0;
  int flashcardsReviewed = 0;
  List<RecentQuizSessionRow> recentSessions = [];
  NearestExamInfo? nearestExam;

  Future<void> load(int userId) async {
    loading = true;
    notifyListeners();

    final db = DbHelper.instance;
    streakDays = await db.getCurrentStreakDays(userId);
    last7DaysStudied = await db.getLast7DaysStudyFlags(userId);
    totalQuestionsPracticed = await db.sumTotalQuestionsPracticed(userId);
    quizAccuracyPercent = await db.overallQuizAccuracyPercent(userId);
    flashcardsReviewed = await db.sumFlashcardReviewEvents(userId);

    final rawSessions = await db.getRecentQuizSessionsWithSubject(userId, 3);
    recentSessions = rawSessions
        .map(
          (m) => RecentQuizSessionRow(
            subjectId: m['subject_id'] as int? ?? 0,
            subjectName: (m['subject_name'] as String?)?.trim().isNotEmpty == true
                ? m['subject_name'] as String
                : 'Subject',
            totalQuestions: m['total_questions'] as int? ?? 0,
            correctAnswers: m['correct_answers'] as int? ?? 0,
            createdAtIso: m['created_at'] as String? ?? '',
          ),
        )
        .toList();

    final examRow = await db.getNearestFutureExamForUser(userId);
    if (examRow != null) {
      final raw = examRow['exam_date'] as String? ?? '';
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        nearestExam = NearestExamInfo(
          subjectId: examRow['id'] as int? ?? 0,
          subjectName: examRow['name'] as String? ?? '',
          examDate: parsed,
        );
      } else {
        nearestExam = null;
      }
    } else {
      nearestExam = null;
    }

    loading = false;
    notifyListeners();
  }
}
