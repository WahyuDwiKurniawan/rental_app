import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/app_exceptions.dart';
import '../data/session_storage.dart';
import '../models/auth_session.dart';

/// Mengurus daftar, masuk, keluar, dan menjaga token tetap valid.
class AuthService extends ChangeNotifier {
  final ApiClient _api;
  final SessionStorage _storage;
  AuthSession? _session;
  SessionExpiredException? _expiredNotice;

  AuthService(this._api, this._storage);

  AuthSession? get session => _session;
  bool get isSignedIn => _session != null;
  String? get userId => _session?.userId;

  /// Terisi bila pengguna keluar karena sesi berakhir (bukan keluar sendiri), supaya layar masuk bisa menjelaskan alasannya.
  SessionExpiredException? get expiredNotice => _expiredNotice;

  /// Dipanggil sekali saat aplikasi dibuka: memuat sesi yang tersimpan.
  Future<void> restore() async {
    _session = await _storage.read();
    notifyListeners();
  }

  /// Mengembalikan true bila langsung masuk, false bila server meminta konfirmasi email lebih dulu.
  Future<bool> signUp(String email, String password) async {
    try {
      final data = await _api.send(
        'POST',
        '/auth/v1/signup',
        body: {'email': email, 'password': password},
      );
      if (data is Map<String, dynamic> && data['access_token'] != null) {
        await _setSession(AuthSession.fromAuthResponse(data));
        return true;
      }
      return false;
    } on ServerRejectedException catch (e) {
      throw _translate(e);
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      final data = await _api.send(
        'POST',
        '/auth/v1/token',
        query: {'grant_type': 'password'},
        body: {'email': email, 'password': password},
      );
      await _setSession(
          AuthSession.fromAuthResponse(data as Map<String, dynamic>));
    } on ServerRejectedException catch (e) {
      throw _translate(e);
    }
  }

  Future<void> signOut() => _end(null);

  Future<void> _end(SessionExpiredException? notice) async {
    _session = null;
    _expiredNotice = notice;
    await _storage.clear();
    notifyListeners();
  }

  /// Mengembalikan token yang masih berlaku, memperbaruinya bila hampir kedaluwarsa. Melempar [SessionExpiredException] bila sesi tidak bisa dipulihkan, dan [NetworkException] bila sedang offline.
  Future<String> validAccessToken() async {
    final current = _session;
    if (current == null) throw const SessionExpiredException();
    if (!current.isExpiringSoon) return current.accessToken;

    try {
      final data = await _api.send(
        'POST',
        '/auth/v1/token',
        query: {'grant_type': 'refresh_token'},
        body: {'refresh_token': current.refreshToken},
      );
      final fresh =
          AuthSession.fromAuthResponse(data as Map<String, dynamic>);
      await _setSession(fresh);
      return fresh.accessToken;
    } on ServerRejectedException {
      await expireSession();
      throw const SessionExpiredException();
    }
  }

  /// Dipanggil saat server menjawab 401: sesi dianggap berakhir.
  Future<void> expireSession() => _end(const SessionExpiredException());

  /// Hanya untuk pengujian di mode debug: merusak token supaya request berikutnya ditolak dengan 401 dan jalur "sesi berakhir" bisa dicoba.
  Future<void> debugCorruptSession() async {
    final current = _session;
    if (current == null) return;
    await _setSession(current.copyWith(
      accessToken: 'token-rusak',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    ));
  }

  Future<void> _setSession(AuthSession session) async {
    _session = session;
    _expiredNotice = null;
    await _storage.write(session);
    notifyListeners();
  }

  ServerRejectedException _translate(ServerRejectedException e) {
    final text = switch (e.errorCode) {
      'invalid_credentials' => 'Email atau kata sandi salah.',
      'user_already_exists' => 'Email sudah terdaftar. Silakan masuk.',
      'email_exists' => 'Email sudah terdaftar. Silakan masuk.',
      'weak_password' => 'Kata sandi terlalu lemah (minimal 6 karakter).',
      'validation_failed' => 'Format email tidak valid.',
      'email_not_confirmed' => 'Email belum dikonfirmasi. Periksa kotak masuk.',
      'over_request_rate_limit' ||
      'over_email_send_rate_limit' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
      _ => e.message,
    };
    return ServerRejectedException(text, e.statusCode, errorCode: e.errorCode);
  }
}
