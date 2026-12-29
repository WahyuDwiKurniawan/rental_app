import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pending_op.dart';
import '../models/rental_record.dart';

/// Penyimpanan lokal yang bertahan setelah aplikasi ditutup. Data dipisah per pengguna lewat userId, jadi akun lain tidak melihat data akun ini.
class RentalLocalStorage {
  String _cacheKey(String userId) => 'rentals_cache_$userId';
  String _pendingKey(String userId) => 'rentals_pending_$userId';

  Future<List<RentalRecord>> loadCache(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey(userId));
      if (raw == null) return [];
      return (jsonDecode(raw) as List)
          .map((e) => RentalRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Data rusak atau bentuknya berubah: mulai dari kosong, jangan crash.
      return [];
    }
  }

  Future<void> saveCache(String userId, List<RentalRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _cacheKey(userId), jsonEncode(records.map((r) => r.toJson()).toList()));
  }

  Future<List<PendingOp>> loadPending(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pendingKey(userId));
      if (raw == null) return [];
      return (jsonDecode(raw) as List)
          .map((e) => PendingOp.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePending(String userId, List<PendingOp> ops) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _pendingKey(userId), jsonEncode(ops.map((o) => o.toJson()).toList()));
  }
}
