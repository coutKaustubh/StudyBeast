import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

String _dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'studybeast.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  email TEXT UNIQUE,
  password_hash TEXT,
  avatar_color TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE subjects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  name TEXT,
  emoji TEXT,
  color TEXT,
  exam_date TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE study_materials (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  subject_id INTEGER,
  title TEXT,
  raw_text TEXT,
  image_path TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  material_id INTEGER,
  subject_id INTEGER,
  user_id INTEGER,
  question_text TEXT,
  option_a TEXT,
  option_b TEXT,
  option_c TEXT,
  option_d TEXT,
  correct_answer TEXT,
  question_type TEXT,
  difficulty TEXT,
  times_seen INTEGER DEFAULT 0,
  times_correct INTEGER DEFAULT 0,
  last_seen TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE flashcards (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  material_id INTEGER,
  subject_id INTEGER,
  user_id INTEGER,
  front_text TEXT,
  back_text TEXT,
  known_count INTEGER DEFAULT 0,
  unknown_count INTEGER DEFAULT 0,
  last_reviewed TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE quiz_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  subject_id INTEGER,
  total_questions INTEGER,
  correct_answers INTEGER,
  time_taken_seconds INTEGER,
  difficulty TEXT,
  created_at TEXT
)''');
        await db.execute('''
CREATE TABLE study_streaks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  date TEXT,
  minutes_studied INTEGER
)''');
        await db.execute('''
CREATE TABLE exam_countdowns (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  subject_id INTEGER,
  exam_date TEXT,
  exam_name TEXT
)''');
      },
    );
  }

  Future<int> insertUser(Map<String, Object?> row) async {
    final db = await database;
    return db.insert('users', row);
  }

  Future<Map<String, Object?>?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<bool> emailExists(String email) async {
    final u = await getUserByEmail(email);
    return u != null;
  }

  Future<Map<String, Object?>?> verifyCredentials(String email, String passwordHash) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = LOWER(?) AND password_hash = ?',
      whereArgs: [email.trim(), passwordHash],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  // ——— Subjects ———

  Future<List<Map<String, Object?>>> getSubjectsForUser(int userId) async {
    final db = await database;
    return db.query('subjects', where: 'user_id = ?', whereArgs: [userId], orderBy: 'name COLLATE NOCASE ASC');
  }

  Future<Map<String, Object?>?> getSubjectById(int id) async {
    final db = await database;
    final rows = await db.query('subjects', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<int> insertSubject(Map<String, Object?> row) async {
    final db = await database;
    return db.insert('subjects', row);
  }

  Future<void> updateSubject(int id, Map<String, Object?> row) async {
    final db = await database;
    await db.update('subjects', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteSubject(int id) async {
    final db = await database;
    await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countMaterialsForSubject(int subjectId) async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM study_materials WHERE subject_id = ?', [subjectId]);
    final n = r.first['c'];
    return (n is int) ? n : (n as num?)?.toInt() ?? 0;
  }

  Future<int> countQuestionsForSubject(int subjectId) async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM questions WHERE subject_id = ?', [subjectId]);
    final n = r.first['c'];
    return (n is int) ? n : (n as num?)?.toInt() ?? 0;
  }

  /// Accuracy from question attempts (times_seen > 0).
  Future<double> accuracyForSubject(int subjectId) async {
    final db = await database;
    final r = await db.rawQuery(
      '''
      SELECT SUM(times_seen) as seen, SUM(times_correct) as correct
      FROM questions WHERE subject_id = ? AND times_seen > 0
      ''',
      [subjectId],
    );
    final seenRaw = r.first['seen'];
    final seen = (seenRaw is int) ? seenRaw : (seenRaw as num?)?.toInt() ?? 0;
    if (seen == 0) return 0;
    final correctRaw = r.first['correct'];
    final correct = (correctRaw is int) ? correctRaw : (correctRaw as num?)?.toInt() ?? 0;
    return (correct * 100.0) / seen;
  }

  /// Nearest future exam from `subjects.exam_date` (ISO date string).
  Future<Map<String, Object?>?> getNearestFutureExamForUser(int userId) async {
    final db = await database;
    final today = _dateKey(DateTime.now());
    final rows = await db.rawQuery(
      '''
      SELECT id, name, emoji, exam_date
      FROM subjects
      WHERE user_id = ? AND exam_date IS NOT NULL AND TRIM(exam_date) != '' AND exam_date >= ?
      ORDER BY exam_date ASC
      LIMIT 1
      ''',
      [userId, today],
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  // ——— Quiz sessions ———

  Future<int> insertQuizSession(Map<String, Object?> row) async {
    final db = await database;
    return db.insert('quiz_sessions', row);
  }

  Future<List<Map<String, Object?>>> getRecentQuizSessionsWithSubject(int userId, int limit) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT qs.id, qs.user_id, qs.subject_id, qs.total_questions, qs.correct_answers,
             qs.time_taken_seconds, qs.difficulty, qs.created_at,
             s.name AS subject_name
      FROM quiz_sessions qs
      LEFT JOIN subjects s ON s.id = qs.subject_id
      WHERE qs.user_id = ?
      ORDER BY qs.created_at DESC
      LIMIT ?
      ''',
      [userId, limit],
    );
  }

  Future<int> sumTotalQuestionsPracticed(int userId) async {
    final db = await database;
    final r = await db.rawQuery(
      'SELECT COALESCE(SUM(total_questions), 0) as t FROM quiz_sessions WHERE user_id = ?',
      [userId],
    );
    final t = r.first['t'];
    return (t is int) ? t : (t as num?)?.toInt() ?? 0;
  }

  Future<double> overallQuizAccuracyPercent(int userId) async {
    final db = await database;
    final r = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(total_questions), 0) as total,
             COALESCE(SUM(correct_answers), 0) as correct
      FROM quiz_sessions WHERE user_id = ?
      ''',
      [userId],
    );
    final totalRaw = r.first['total'];
    final total = (totalRaw is int) ? totalRaw : (totalRaw as num?)?.toInt() ?? 0;
    if (total == 0) return 0;
    final correctRaw = r.first['correct'];
    final correct = (correctRaw is int) ? correctRaw : (correctRaw as num?)?.toInt() ?? 0;
    return (correct * 100.0) / total;
  }

  // ——— Flashcards ———

  Future<int> sumFlashcardReviewEvents(int userId) async {
    final db = await database;
    final r = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(known_count + unknown_count), 0) as n
      FROM flashcards WHERE user_id = ?
      ''',
      [userId],
    );
    final n = r.first['n'];
    return (n is int) ? n : (n as num?)?.toInt() ?? 0;
  }

  // ——— Study streaks ———

  Future<Set<String>> getStudyDatesWithActivity(int userId) async {
    final db = await database;
    final rows = await db.query(
      'study_streaks',
      columns: ['date'],
      where: 'user_id = ? AND minutes_studied > 0',
      whereArgs: [userId],
    );
    return rows.map((e) => e['date'] as String).toSet();
  }

  Future<int> getCurrentStreakDays(int userId) async {
    final active = await getStudyDatesWithActivity(userId);
    if (active.isEmpty) return 0;
    var d = _stripTime(DateTime.now());
    var key = _dateKey(d);
    if (!active.contains(key)) {
      d = d.subtract(const Duration(days: 1));
      key = _dateKey(d);
      if (!active.contains(key)) return 0;
    }
    var streak = 0;
    while (active.contains(key)) {
      streak++;
      d = d.subtract(const Duration(days: 1));
      key = _dateKey(d);
    }
    return streak;
  }

  /// Index 0 = six days ago, index 6 = today.
  Future<List<bool>> getLast7DaysStudyFlags(int userId) async {
    final active = await getStudyDatesWithActivity(userId);
    final out = <bool>[];
    for (var i = 6; i >= 0; i--) {
      final day = _stripTime(DateTime.now()).subtract(Duration(days: i));
      out.add(active.contains(_dateKey(day)));
    }
    return out;
  }

  Future<void> upsertStudyStreakDay(int userId, String dateYyyyMmDd, int minutesDelta) async {
    final db = await database;
    final existing = await db.query(
      'study_streaks',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, dateYyyyMmDd],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('study_streaks', {
        'user_id': userId,
        'date': dateYyyyMmDd,
        'minutes_studied': minutesDelta,
      });
    } else {
      final p = existing.first['minutes_studied'];
      final prev = (p is int) ? p : (p as num?)?.toInt() ?? 0;
      await db.update(
        'study_streaks',
        {'minutes_studied': prev + minutesDelta},
        where: 'user_id = ? AND date = ?',
        whereArgs: [userId, dateYyyyMmDd],
      );
    }
  }

  // ——— Study materials (dashboard / subject detail) ———

  Future<List<Map<String, Object?>>> getMaterialsForSubject(int subjectId, {int limit = 20}) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT m.id, m.title, m.created_at,
             COALESCE(COUNT(q.id), 0) AS question_count
      FROM study_materials m
      LEFT JOIN questions q ON q.material_id = m.id
      WHERE m.subject_id = ?
      GROUP BY m.id
      ORDER BY m.created_at DESC
      LIMIT ?
      ''',
      [subjectId, limit],
    );
  }

  Future<int> countQuestionsForMaterial(int materialId) async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM questions WHERE material_id = ?', [materialId]);
    final n = r.first['c'];
    return (n is int) ? n : (n as num?)?.toInt() ?? 0;
  }

  // ——— Users ———

  Future<void> updateUser(int id, Map<String, Object?> row) async {
    final db = await database;
    await db.update('users', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, Object?>?> getUserRowById(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  /// Deletes all study data for [userId] but keeps the `users` row.
  Future<void> clearAllUserStudyData(int userId) async {
    final db = await database;
    await db.delete('quiz_sessions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('questions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('flashcards', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('study_materials', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('study_streaks', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('exam_countdowns', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('subjects', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<void> deleteSubjectCascade(int subjectId) async {
    final db = await database;
    await db.delete('questions', where: 'subject_id = ?', whereArgs: [subjectId]);
    await db.delete('flashcards', where: 'subject_id = ?', whereArgs: [subjectId]);
    await db.delete('study_materials', where: 'subject_id = ?', whereArgs: [subjectId]);
    await db.delete('exam_countdowns', where: 'subject_id = ?', whereArgs: [subjectId]);
    await db.delete('quiz_sessions', where: 'subject_id = ?', whereArgs: [subjectId]);
    await db.delete('subjects', where: 'id = ?', whereArgs: [subjectId]);
  }

  // ——— Generated content (transaction) ———

  Future<int> insertMaterialWithQuestionsAndFlashcards({
    required int userId,
    required int subjectId,
    required String title,
    required String rawText,
    String? imagePath,
    required List<Map<String, Object?>> questionRows,
    required List<Map<String, Object?>> flashcardRows,
  }) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    return db.transaction((txn) async {
      final mid = await txn.insert('study_materials', {
        'user_id': userId,
        'subject_id': subjectId,
        'title': title,
        'raw_text': rawText,
        'image_path': imagePath,
        'created_at': now,
      });
      for (final q in questionRows) {
        final row = Map<String, Object?>.from(q);
        row['material_id'] = mid;
        row['subject_id'] = subjectId;
        row['user_id'] = userId;
        row.putIfAbsent('created_at', () => now);
        row.putIfAbsent('times_seen', () => 0);
        row.putIfAbsent('times_correct', () => 0);
        await txn.insert('questions', row);
      }
      for (final f in flashcardRows) {
        final row = Map<String, Object?>.from(f);
        row['material_id'] = mid;
        row['subject_id'] = subjectId;
        row['user_id'] = userId;
        row.putIfAbsent('created_at', () => now);
        row.putIfAbsent('known_count', () => 0);
        row.putIfAbsent('unknown_count', () => 0);
        await txn.insert('flashcards', row);
      }
      return mid;
    });
  }

  Future<List<Map<String, Object?>>> pickQuestionsForQuiz({
    required int subjectId,
    required int userId,
    required int limit,
    required String difficultyFilter,
    required List<String> types,
    List<int>? materialIds,
  }) async {
    final db = await database;
    final typeList = types.isEmpty ? <String>['mcq', 'truefalse', 'fillinblank'] : types;
    final placeholders = List.filled(typeList.length, '?').join(',');
    final args = <Object?>[subjectId, userId];
    var diffClause = '';
    if (difficultyFilter != 'all' && difficultyFilter.isNotEmpty) {
      diffClause = ' AND difficulty = ?';
      args.add(difficultyFilter);
    }
    var materialClause = '';
    if (materialIds != null && materialIds.isNotEmpty) {
      final materialPlaceholders = List.filled(materialIds.length, '?').join(',');
      materialClause = ' AND material_id IN ($materialPlaceholders)';
      args.addAll(materialIds);
    }
    args.addAll(typeList);
    args.add(limit);
    return db.rawQuery(
      '''
      SELECT * FROM questions
      WHERE subject_id = ? AND user_id = ?
      $diffClause
      $materialClause
      AND question_type IN ($placeholders)
      ORDER BY RANDOM()
      LIMIT ?
      ''',
      args,
    );
  }

  Future<void> recordQuestionAttempt(int questionId, bool correct) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.rawUpdate(
      '''
      UPDATE questions
      SET times_seen = times_seen + 1,
          times_correct = times_correct + ?,
          last_seen = ?
      WHERE id = ?
      ''',
      [correct ? 1 : 0, now, questionId],
    );
  }

  Future<List<Map<String, Object?>>> getFlashcardsForSubject(int subjectId) async {
    final db = await database;
    return db.query('flashcards', where: 'subject_id = ?', whereArgs: [subjectId], orderBy: 'id ASC');
  }

  Future<List<Map<String, Object?>>> getQuestionsForMaterials(List<int> materialIds) async {
    if (materialIds.isEmpty) return [];
    final db = await database;
    final placeholders = List.filled(materialIds.length, '?').join(',');
    return db.rawQuery(
      'SELECT * FROM questions WHERE material_id IN ($placeholders) ORDER BY id ASC',
      materialIds,
    );
  }

  Future<List<Map<String, Object?>>> getFlashcardsForMaterials(List<int> materialIds) async {
    if (materialIds.isEmpty) return [];
    final db = await database;
    final placeholders = List.filled(materialIds.length, '?').join(',');
    return db.rawQuery(
      'SELECT * FROM flashcards WHERE material_id IN ($placeholders) ORDER BY id ASC',
      materialIds,
    );
  }

  Future<void> incrementFlashcardKnown(int id) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.rawUpdate(
      'UPDATE flashcards SET known_count = known_count + 1, last_reviewed = ? WHERE id = ?',
      [now, id],
    );
  }

  Future<void> incrementFlashcardUnknown(int id) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.rawUpdate(
      'UPDATE flashcards SET unknown_count = unknown_count + 1, last_reviewed = ? WHERE id = ?',
      [now, id],
    );
  }

  Future<List<Map<String, Object?>>> getWeakQuestionsForUser(int userId, {int limit = 40}) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT q.*, s.name AS subject_name
      FROM questions q
      LEFT JOIN subjects s ON s.id = q.subject_id
      WHERE q.user_id = ? AND q.times_seen > 0 AND (q.times_seen - q.times_correct) >= 2
      ORDER BY (q.times_seen - q.times_correct) DESC
      LIMIT ?
      ''',
      [userId, limit],
    );
  }

  Future<List<Map<String, Object?>>> getQuizSessionsForUserSince(int userId, String sinceIso) async {
    final db = await database;
    return db.query(
      'quiz_sessions',
      where: 'user_id = ? AND created_at >= ?',
      whereArgs: [userId, sinceIso],
      orderBy: 'created_at DESC',
    );
  }

  Future<List<Map<String, Object?>>> getAllQuizSessionsForUser(int userId) async {
    final db = await database;
    return db.query('quiz_sessions', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
  }

  /// Per-subject accuracy from quiz_sessions aggregates.
  Future<List<Map<String, Object?>>> getSubjectAccuracyFromSessions(int userId) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT s.id AS subject_id, s.name, s.emoji, s.color,
        COALESCE(SUM(qs.total_questions), 0) AS total_q,
        COALESCE(SUM(qs.correct_answers), 0) AS correct_q
      FROM subjects s
      LEFT JOIN quiz_sessions qs ON qs.subject_id = s.id
      WHERE s.user_id = ?
      GROUP BY s.id
      ORDER BY s.name COLLATE NOCASE ASC
      ''',
      [userId],
    );
  }

  /// Minutes studied per calendar day for last 7 days (index 0 = 6 days ago).
  Future<List<int>> getStudyMinutesLast7Days(int userId) async {
    final db = await database;
    final out = List<int>.filled(7, 0);
    for (var i = 0; i < 7; i++) {
      final day = _stripTime(DateTime.now()).subtract(Duration(days: 6 - i));
      final key = _dateKey(day);
      final rows = await db.query(
        'study_streaks',
        columns: ['minutes_studied'],
        where: 'user_id = ? AND date = ?',
        whereArgs: [userId, key],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final m = rows.first['minutes_studied'];
        out[i] = (m is int) ? m : (m as num?)?.toInt() ?? 0;
      }
    }
    return out;
  }

  Future<int> countDistinctStudyDays(int userId) async {
    final db = await database;
    final r = await db.rawQuery(
      'SELECT COUNT(DISTINCT date) as c FROM study_streaks WHERE user_id = ? AND minutes_studied > 0',
      [userId],
    );
    final n = r.first['c'];
    return (n is int) ? n : (n as num?)?.toInt() ?? 0;
  }

  Future<int> getMaxHistoricalStreakDays(int userId) async {
    final db = await database;
    final rows = await db.query(
      'study_streaks',
      columns: ['date'],
      where: 'user_id = ? AND minutes_studied > 0',
      whereArgs: [userId],
    );
    if (rows.isEmpty) return 0;
    final dates = rows.map((e) => e['date'] as String).toSet().toList()..sort();
    var best = 1;
    var cur = 1;
    for (var i = 1; i < dates.length; i++) {
      final a = DateTime.tryParse(dates[i - 1]);
      final b = DateTime.tryParse(dates[i]);
      if (a == null || b == null) continue;
      final da = _stripTime(a);
      final dbi = _stripTime(b);
      if (dbi.difference(da).inDays == 1) {
        cur++;
        if (cur > best) best = cur;
      } else {
        cur = 1;
      }
    }
    return best;
  }

  Future<Map<String, Object?>?> getFavoriteSubjectByVolume(int userId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT s.id, s.name, s.emoji,
        COALESCE(SUM(qs.total_questions), 0) AS vol
      FROM subjects s
      LEFT JOIN quiz_sessions qs ON qs.subject_id = s.id
      WHERE s.user_id = ?
      GROUP BY s.id
      ORDER BY vol DESC
      LIMIT 1
      ''',
      [userId],
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }
}
