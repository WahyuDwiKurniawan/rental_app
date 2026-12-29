/// Kegagalan dibedakan menjadi jenis yang berbeda supaya layar bisa menampilkannya secara berbeda, bukan satu "terjadi kesalahan".
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Tidak ada jaringan, server tidak terjangkau, atau waktu habis.
class NetworkException extends AppException {
  const NetworkException()
      : super('Tidak ada koneksi internet. Periksa jaringan Anda.');
}

/// Token ditolak server (401) dan tidak bisa diperbarui.
class SessionExpiredException extends AppException {
  const SessionExpiredException()
      : super('Sesi Anda berakhir. Silakan masuk lagi.');
}

/// Server menjawab, tetapi menolak data atau permintaannya (4xx selain 401).
class ServerRejectedException extends AppException {
  final int statusCode;
  final String? errorCode;
  const ServerRejectedException(super.message, this.statusCode,
      {this.errorCode});
}

/// Server bermasalah (5xx).
class ServerErrorException extends AppException {
  final int statusCode;
  ServerErrorException(this.statusCode)
      : super('Server sedang bermasalah (kode $statusCode). Coba lagi nanti.');
}

/// SUPABASE_URL atau SUPABASE_KEY belum diberikan saat menjalankan aplikasi.
class NotConfiguredException extends AppException {
  const NotConfiguredException()
      : super('Aplikasi belum dikonfigurasi. Jalankan dengan '
            '--dart-define-from-file=env.json.');
}
