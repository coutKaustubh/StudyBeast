import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';
import '../models/subject_model.dart';

class SubjectProvider extends ChangeNotifier {
  final List<SubjectModel> _subjects = [];
  bool loading = false;

  List<SubjectModel> get subjects => List.unmodifiable(_subjects);

  Future<void> loadForUser(int userId) async {
    if (userId <= 0) {
      _subjects.clear();
      notifyListeners();
      return;
    }
    loading = true;
    notifyListeners();
    final rows = await DbHelper.instance.getSubjectsForUser(userId);
    _subjects
      ..clear()
      ..addAll(rows.map(SubjectModel.fromMap));
    loading = false;
    notifyListeners();
  }

  Future<int?> addSubject({
    required int userId,
    required String name,
    required String emoji,
    required String color,
    String? examDate,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final now = DateTime.now().toUtc().toIso8601String();
    final ex = examDate?.trim();
    final id = await DbHelper.instance.insertSubject({
      'user_id': userId,
      'name': trimmed,
      'emoji': emoji,
      'color': color,
      'exam_date': (ex == null || ex.isEmpty) ? null : ex,
      'created_at': now,
    });
    await loadForUser(userId);
    return id;
  }

  Future<void> updateSubject({
    required int id,
    required int userId,
    required String name,
    required String emoji,
    required String color,
    String? examDate,
  }) async {
    final ex = examDate?.trim();
    await DbHelper.instance.updateSubject(id, {
      'name': name.trim(),
      'emoji': emoji,
      'color': color,
      'exam_date': (ex == null || ex.isEmpty) ? null : ex,
    });
    await loadForUser(userId);
  }

  Future<void> deleteSubject({required int id, required int userId}) async {
    await DbHelper.instance.deleteSubjectCascade(id);
    await loadForUser(userId);
  }
}
