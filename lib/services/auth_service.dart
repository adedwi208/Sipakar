import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart'; // sesuaikan path kalau beda

class AuthService {
  static final _db = DatabaseHelper.instance;

  // Data user yang sedang login (pengganti registeredName / registeredEmail)
  static int? currentUserId;
  static String? currentUserName;
  static String? currentUserEmail;

  static String _salt([int len = 16]) {
    final r = Random.secure();
    return base64UrlEncode(List<int>.generate(len, (_) => r.nextInt(256)));
  }

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt$password')).toString();

  /// true = berhasil, false = email sudah terdaftar
  static Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    final salt = _salt();
    try {
      final id = await _db.insertUser({
        'nama': name.trim(),
        'email': email.trim().toLowerCase(),
        'password_hash': '$salt:${_hash(password, salt)}',
      });
      debugPrint('REGISTER OK, id = $id');
      return true;
    } on DatabaseException catch (e) {
      debugPrint('REGISTER ERROR: $e');
      if (e.isUniqueConstraintError()) return false;
      rethrow;
    }
  }

  /// true = login berhasil, false = email atau password salah
  static Future<bool> login(String email, String password) async {
    final row = await _db.getUserByEmail(email.trim().toLowerCase());
    if (row == null) return false;

    final parts = (row['password_hash'] as String).split(':');
    if (parts.length != 2) return false;

    if (_hash(password, parts[0]) != parts[1]) return false;

    currentUserId = row['id'] as int?;
    currentUserName = row['nama'] as String?;
    currentUserEmail = row['email'] as String?;
    return true;
  }

  static void logout() {
    currentUserId = null;
    currentUserName = null;
    currentUserEmail = null;
  }
}
