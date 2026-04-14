import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../database/db_helper.dart';
import '../models/user_model.dart';
import '../utils/password_util.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider();

  int? _userId;
  UserModel? _user;

  int? get userId => _userId;
  UserModel? get user => _user;

  static const _prefsUserIdKey = 'user_id';

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_prefsUserIdKey);
    _userId = id;
    if (id != null) {
      await _loadUserRow(id);
    } else {
      _user = null;
    }
    notifyListeners();
  }

  Future<void> _loadUserRow(int id) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) {
      _user = null;
      _userId = null;
      return;
    }
    _user = UserModel.fromMap(rows.first);
  }

  Future<void> _persistUserId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefsUserIdKey, id);
    _userId = id;
    await _loadUserRow(id);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsUserIdKey);
    _userId = null;
    _user = null;
    notifyListeners();
  }

  /// Returns null on success, or error message.
  Future<String?> login(String email, String password) async {
    final hash = hashPassword(password);
    final row = await DbHelper.instance.verifyCredentials(email, hash);
    if (row == null) return 'Invalid email or password.';
    final id = row['id'] as int;
    await _persistUserId(id);
    return null;
  }

  /// Returns null on success, or error message (e.g. email taken).
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (await DbHelper.instance.emailExists(trimmedEmail)) {
      return 'This email is already registered.';
    }
    final color = kAvatarColorPresets[Random().nextInt(kAvatarColorPresets.length)];
    final now = DateTime.now().toUtc().toIso8601String();
    final row = <String, Object?>{
      'name': name.trim(),
      'email': trimmedEmail,
      'password_hash': hashPassword(password),
      'avatar_color': color,
      'created_at': now,
    };
    try {
      final id = await DbHelper.instance.insertUser(row);
      await _persistUserId(id);
      return null;
    } catch (e) {
      final s = e.toString();
      if (s.contains('UNIQUE') || s.contains('unique constraint')) {
        return 'This email is already registered.';
      }
      rethrow;
    }
  }

  Future<String?> updateProfileName(int id, String name) async {
    if (name.trim().length < 2) return 'Name must be at least 2 characters.';
    await DbHelper.instance.updateUser(id, {'name': name.trim()});
    await _loadUserRow(id);
    notifyListeners();
    return null;
  }

  Future<String?> updateProfileEmail(int id, String newEmail) async {
    final trimmed = newEmail.trim();
    if (trimmed.isEmpty || !trimmed.contains('@') || !trimmed.contains('.')) {
      return 'Enter a valid email address.';
    }
    if (_user != null && _user!.email.toLowerCase() == trimmed.toLowerCase()) return null;
    if (await DbHelper.instance.emailExists(trimmed)) return 'This email is already in use.';
    await DbHelper.instance.updateUser(id, {'email': trimmed});
    await _loadUserRow(id);
    notifyListeners();
    return null;
  }

  Future<String?> updateProfilePassword(int id, String current, String next) async {
    if (_user == null) return 'Not signed in.';
    if (hashPassword(current) != _user!.passwordHash) return 'Current password is incorrect.';
    if (next.length < 6) return 'Password must be at least 6 characters.';
    if (!RegExp(r'\d').hasMatch(next)) return 'Password must contain at least one number.';
    await DbHelper.instance.updateUser(id, {'password_hash': hashPassword(next)});
    await _loadUserRow(id);
    notifyListeners();
    return null;
  }

  Future<void> updateAvatarColor(int id, String hex) async {
    await DbHelper.instance.updateUser(id, {'avatar_color': hex});
    await _loadUserRow(id);
    notifyListeners();
  }
}
