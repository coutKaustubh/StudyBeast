import 'package:flutter/foundation.dart';
import 'dart:math';

import '../database/db_helper.dart';
import '../models/question_model.dart';

class QuizAnswerReview {
  QuizAnswerReview({
    required this.question,
    required this.userAnswer,
    required this.wasCorrect,
    required this.skipped,
  });

  final QuestionModel question;
  final String? userAnswer;
  final bool wasCorrect;
  final bool skipped;
}

class QuizSessionSummary {
  QuizSessionSummary({
    required this.subjectId,
    required this.subjectName,
    required this.correct,
    required this.total,
    required this.skipped,
    required this.seconds,
    required this.reviews,
    required this.difficulty,
    this.motivationalLine = '',
  });

  final int subjectId;
  final String subjectName;
  final int correct;
  final int total;
  final int skipped;
  final int seconds;
  final List<QuizAnswerReview> reviews;
  final String difficulty;
  final String motivationalLine;

  double get accuracyPercent => total == 0 ? 0 : (correct * 100.0) / total;
}

class QuizProvider extends ChangeNotifier {
  int? _subjectId;
  String _subjectName = '';
  int _userId = 0;
  List<QuestionModel> _questions = [];
  int _index = 0;
  final List<QuizAnswerReview> _reviews = [];
  String _difficulty = 'mixed';

  QuizSessionSummary? lastSummary;

  int get currentIndex => _index;
  int get total => _questions.length;
  QuestionModel? get currentQuestion => _index >= 0 && _index < _questions.length ? _questions[_index] : null;
  bool get hasNext => _index < _questions.length - 1;
  bool get isDone => _questions.isNotEmpty && _index >= _questions.length;
  String get subjectName => _subjectName;
  int? get subjectId => _subjectId;

  void clearLastSummary() {
    lastSummary = null;
    notifyListeners();
  }

  Future<void> prepareQuiz({
    required int userId,
    required int subjectId,
    required String subjectName,
    required int questionCount,
    required String difficultyFilter,
    required List<String> types,
    List<int>? materialIds,
  }) async {
    _userId = userId;
    _subjectId = subjectId;
    _subjectName = subjectName;
    _difficulty = difficultyFilter;
    _index = 0;
    _reviews.clear();
    late final List<Map<String, Object?>> rows;
    if (materialIds != null && materialIds.isNotEmpty) {
      final all = await DbHelper.instance.getQuestionsForMaterials(materialIds);
      final typeSet = (types.isEmpty ? <String>{'mcq', 'truefalse', 'fillinblank'} : types.map((e) => e.toLowerCase()).toSet());
      final filtered = all.where((r) {
        final sid = (r['subject_id'] as int?) ?? -1;
        final uid = (r['user_id'] as int?) ?? -1;
        if (sid != subjectId || uid != userId) return false;
        if (difficultyFilter != 'all' && difficultyFilter.isNotEmpty) {
          final d = (r['difficulty'] as String? ?? '').toLowerCase();
          if (d != difficultyFilter.toLowerCase()) return false;
        }
        final t = (r['question_type'] as String? ?? '').toLowerCase();
        return typeSet.contains(t);
      }).toList();
      filtered.shuffle(Random());
      rows = filtered.take(questionCount).toList();
    } else {
      rows = await DbHelper.instance.pickQuestionsForQuiz(
        subjectId: subjectId,
        userId: userId,
        limit: questionCount,
        difficultyFilter: difficultyFilter,
        types: types,
      );
    }
    _questions = rows.map(QuestionModel.fromMap).toList();
    notifyListeners();
  }

  void reset() {
    _questions = [];
    _index = 0;
    _reviews.clear();
    _subjectId = null;
    _subjectName = '';
    lastSummary = null;
    notifyListeners();
  }

  Future<void> submitAnswer({
    required QuestionModel q,
    required String? userAnswer,
    required bool skipped,
    required bool timedOut,
  }) async {
    if (skipped || timedOut) {
      await DbHelper.instance.recordQuestionAttempt(q.id, false);
      _reviews.add(QuizAnswerReview(question: q, userAnswer: userAnswer, wasCorrect: false, skipped: true));
      return;
    }
    final correct = _gradeQuestion(q, userAnswer);
    await DbHelper.instance.recordQuestionAttempt(q.id, correct);
    _reviews.add(QuizAnswerReview(question: q, userAnswer: userAnswer, wasCorrect: correct, skipped: false));
  }

  bool _gradeQuestion(QuestionModel q, String? ans) {
    if (ans == null) return false;
    final a = ans.trim();
    final t = q.questionType.toLowerCase();
    final ca = q.correctAnswer.trim();
    if (t == 'truefalse') {
      return a.toLowerCase() == ca.toLowerCase();
    }
    if (t == 'fillinblank') {
      return a.toLowerCase() == ca.toLowerCase();
    }
    return a.toUpperCase() == ca.toUpperCase();
  }

  void advance() {
    if (_index < _questions.length) {
      _index++;
    }
    notifyListeners();
  }

  Future<void> finalizeSession(int secondsElapsed) async {
    if (_subjectId == null || _userId == 0) return;
    final correct = _reviews.where((r) => r.wasCorrect && !r.skipped).length;
    final skipped = _reviews.where((r) => r.skipped).length;
    final total = _reviews.length;
    final now = DateTime.now().toUtc().toIso8601String();
    await DbHelper.instance.insertQuizSession({
      'user_id': _userId,
      'subject_id': _subjectId,
      'total_questions': total,
      'correct_answers': correct,
      'time_taken_seconds': secondsElapsed,
      'difficulty': _difficulty,
      'created_at': now,
    });
    final mins = (secondsElapsed / 60).ceil().clamp(1, 240);
    await DbHelper.instance.upsertStudyStreakDay(_userId, _dateKeyLocal(), mins);
    lastSummary = QuizSessionSummary(
      subjectId: _subjectId!,
      subjectName: _subjectName,
      correct: correct,
      total: total,
      skipped: skipped,
      seconds: secondsElapsed,
      reviews: List.unmodifiable(_reviews),
      difficulty: _difficulty,
    );
    notifyListeners();
  }

  static String _dateKeyLocal() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
