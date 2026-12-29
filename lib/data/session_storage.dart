import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_session.dart';

/// Menyimpan sesi (token) di penyimpanan aman milik platform, bukan di SharedPreferences biasa, supaya tidak tersimpan sebagai teks polos.
class SessionStorage {
  static const _key = 'auth_session';
  final FlutterSecureStorage _storage;

  const SessionStorage([this._storage = const FlutterSecureStorage()]);

  Future<AuthSession?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Data rusak atau tidak bisa dibaca: anggap belum masuk.
      return null;
    }
  }

  Future<void> write(AuthSession session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
