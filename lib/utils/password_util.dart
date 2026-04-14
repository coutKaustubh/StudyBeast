import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 hash of password (hex string), for local SQLite auth.
String hashPassword(String password) {
  final bytes = utf8.encode(password);
  return sha256.convert(bytes).toString();
}
