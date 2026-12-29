import '../core/api_client.dart';
import '../core/app_exceptions.dart';
import '../models/rental_record.dart';

/// Operasi REST untuk tabel rentals di Supabase (PostgREST), lewat HTTP biasa.
class RentalRemoteSource {
  final ApiClient _api;

  RentalRemoteSource(this._api);

  static const _path = '/rest/v1/rentals';

  /// GET /rest/v1/rentals?select=*&order=created_at.asc
  Future<List<RentalRecord>> fetchAll(String token) async {
    final data = await _api.send(
      'GET',
      _path,
      query: {'select': '*', 'order': 'created_at.asc'},
      accessToken: token,
    );
    try {
      return (data as List)
          .map((e) => RentalRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ServerRejectedException(
          'Data dari server tidak dikenali.', 200);
    }
  }

  /// POST dengan Prefer: resolution=merge-duplicates. Aman dikirim ulang, karena id dibuat di aplikasi: mengirim dua kali tidak membuat duplikat.
  Future<void> upsert(RentalRecord record, String token) async {
    await _api.send(
      'POST',
      _path,
      query: {'on_conflict': 'id'},
      body: record.toApiJson(),
      accessToken: token,
      headers: {'Prefer': 'resolution=merge-duplicates,return=minimal'},
    );
  }

    /// DELETE /rest/v1/rentals?id=eq.`<id>`. Menghapus baris yang tidak ada tetap sukses, jadi aman dikirim ulang.
  Future<void> delete(String id, String token) async {
    await _api.send(
      'DELETE',
      _path,
      query: {'id': 'eq.$id'},
      accessToken: token,
      headers: {'Prefer': 'return=minimal'},
    );
  }
}
