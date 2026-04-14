import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';

class SubjectAccuracyPoint {
  SubjectAccuracyPoint({required this.name, required this.accuracy, required this.totalAnswered});

  final String name;
  final double accuracy;
  final int totalAnswered;
}

class AnalyticsProvider extends ChangeNotifier {
  bool loading = false;
  int sessionsCount = 0;
  double overallAccuracy = 0;
  List<SubjectAccuracyPoint> subjectPoints = [];
  List<int> studyMinutes7 = List.filled(7, 0);
  List<Map<String, Object?>> weakQuestions = [];
  String? bestSubjectName;
  String? mostImprovedName;
  String aiInsight = '';

  String _filter = 'all'; // week, month, all

  String get timeFilter => _filter;

  void setFilter(String v) {
    if (_filter == v) return;
    _filter = v;
    notifyListeners();
  }

  Future<void> refresh(
    int userId, {
    int? subjectId,
    List<int>? materialIds,
  }) async {
    if (userId <= 0) return;
    loading = true;
    notifyListeners();

    final db = DbHelper.instance;
    final hasMaterialFilter = materialIds != null && materialIds.isNotEmpty;
    final isScoped = subjectId != null || hasMaterialFilter;
    if (!isScoped) {
      final since = _sinceIso(_filter);
      final sessions = since == null ? await db.getAllQuizSessionsForUser(userId) : await db.getQuizSessionsForUserSince(userId, since);

      sessionsCount = sessions.length;
      var totQ = 0, cor = 0;
      for (final s in sessions) {
        totQ += (s['total_questions'] as int?) ?? 0;
        cor += (s['correct_answers'] as int?) ?? 0;
      }
      overallAccuracy = totQ == 0 ? 0 : (cor * 100.0) / totQ;

      final rows = await db.getSubjectAccuracyFromSessions(userId);
      subjectPoints = rows.map((r) {
        final tq = (r['total_q'] as int?) ?? 0;
        final cq = (r['correct_q'] as int?) ?? 0;
        final acc = tq == 0 ? 0.0 : (cq * 100.0) / tq;
        return SubjectAccuracyPoint(name: r['name'] as String? ?? '', accuracy: acc, totalAnswered: tq);
      }).where((p) => p.name.isNotEmpty).toList();
    } else {
      final sqlite = await db.database;
      final args = <Object?>[userId];
      var where = 'q.user_id = ?';
      if (subjectId != null) {
        where += ' AND q.subject_id = ?';
        args.add(subjectId);
      }
      if (hasMaterialFilter) {
        final placeholders = List.filled(materialIds.length, '?').join(',');
        where += ' AND q.material_id IN ($placeholders)';
        args.addAll(materialIds);
      }
      final totals = await sqlite.rawQuery(
        '''
        SELECT COALESCE(SUM(q.times_seen), 0) AS seen,
               COALESCE(SUM(q.times_correct), 0) AS correct
        FROM questions q
        WHERE $where
        ''',
        args,
      );
      final seen = (totals.first['seen'] as int?) ?? 0;
      final correct = (totals.first['correct'] as int?) ?? 0;
      overallAccuracy = seen == 0 ? 0 : (correct * 100.0) / seen;
      sessionsCount = seen;

      final subRows = await sqlite.rawQuery(
        '''
        SELECT s.name AS name,
               COALESCE(SUM(q.times_seen), 0) AS total_q,
               COALESCE(SUM(q.times_correct), 0) AS correct_q
        FROM questions q
        LEFT JOIN subjects s ON s.id = q.subject_id
        WHERE $where
        GROUP BY q.subject_id
        ORDER BY s.name COLLATE NOCASE ASC
        ''',
        args,
      );
      subjectPoints = subRows.map((r) {
        final tq = (r['total_q'] as int?) ?? 0;
        final cq = (r['correct_q'] as int?) ?? 0;
        final acc = tq == 0 ? 0.0 : (cq * 100.0) / tq;
        return SubjectAccuracyPoint(name: r['name'] as String? ?? '', accuracy: acc, totalAnswered: tq);
      }).where((p) => p.name.isNotEmpty).toList();
    }

    studyMinutes7 = await db.getStudyMinutesLast7Days(userId);
    if (isScoped) {
      final sqlite = await db.database;
      final args = <Object?>[userId];
      var where = 'q.user_id = ? AND q.times_seen > 0 AND (q.times_seen - q.times_correct) >= 2';
      if (subjectId != null) {
        where += ' AND q.subject_id = ?';
        args.add(subjectId);
      }
      if (hasMaterialFilter) {
        final placeholders = List.filled(materialIds.length, '?').join(',');
        where += ' AND q.material_id IN ($placeholders)';
        args.addAll(materialIds);
      }
      weakQuestions = await sqlite.rawQuery(
        '''
        SELECT q.*, s.name AS subject_name
        FROM questions q
        LEFT JOIN subjects s ON s.id = q.subject_id
        WHERE $where
        ORDER BY (q.times_seen - q.times_correct) DESC
        LIMIT 25
        ''',
        args,
      );
    } else {
      weakQuestions = await db.getWeakQuestionsForUser(userId, limit: 25);
    }

    SubjectAccuracyPoint? best;
    for (final p in subjectPoints) {
      if (p.totalAnswered < 3) continue;
      if (best == null || p.accuracy > best.accuracy) best = p;
    }
    bestSubjectName = best?.name;

    mostImprovedName = isScoped ? null : await _computeMostImproved(db, userId);

    aiInsight = '';
    loading = false;
    notifyListeners();
  }

  String? _sinceIso(String f) {
    final n = DateTime.now().toUtc();
    if (f == 'week') {
      return n.subtract(const Duration(days: 7)).toIso8601String();
    }
    if (f == 'month') {
      return n.subtract(const Duration(days: 30)).toIso8601String();
    }
    return null;
  }

  Future<String?> _computeMostImproved(DbHelper db, int userId) async {
    final now = DateTime.now().toUtc();
    final thisWeek = await db.getQuizSessionsForUserSince(userId, now.subtract(const Duration(days: 7)).toIso8601String());
    final prevWeekStart = now.subtract(const Duration(days: 14)).toIso8601String();
    final prevWeekEnd = now.subtract(const Duration(days: 7)).toIso8601String();
    final sqlite = await db.database;
    final prev = await sqlite.query(
      'quiz_sessions',
      where: 'user_id = ? AND created_at >= ? AND created_at < ?',
      whereArgs: [userId, prevWeekStart, prevWeekEnd],
    );
    double accFor(List<Map<String, Object?>> list, int sid) {
      var t = 0, c = 0;
      for (final s in list) {
        if ((s['subject_id'] as int?) != sid) continue;
        t += (s['total_questions'] as int?) ?? 0;
        c += (s['correct_answers'] as int?) ?? 0;
      }
      if (t < 3) return -1;
      return (c * 100.0) / t;
    }
    final ids = <int>{};
    for (final s in thisWeek) {
      ids.add((s['subject_id'] as int?) ?? -1);
    }
    double bestJump = 0;
    String? name;
    for (final sid in ids) {
      if (sid < 0) continue;
      final a1 = accFor(prev, sid);
      final a2 = accFor(thisWeek, sid);
      if (a1 < 0 || a2 < 0) continue;
      final j = a2 - a1;
      if (j > bestJump) {
        bestJump = j;
        final sub = await db.getSubjectById(sid);
        name = sub?['name'] as String?;
      }
    }
    return name;
  }

  void setInsight(String s) {
    aiInsight = s;
    notifyListeners();
  }

  String performanceJsonPayload(int userId) {
    return jsonEncode({
      'sessionsCount': sessionsCount,
      'overallAccuracy': overallAccuracy,
      'subjects': subjectPoints.map((e) => {'name': e.name, 'accuracy': e.accuracy, 'answered': e.totalAnswered}).toList(),
      'studyMinutes7': studyMinutes7,
      'weakSample': weakQuestions.take(8).map((w) => w['question_text']).toList(),
    });
  }
}
