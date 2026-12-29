import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'app_exceptions.dart';

/// Pembungkus tipis untuk request HTTP ke Supabase. Semua kegagalan diterjemahkan menjadi salah satu [AppException].
class ApiClient {
  final http.Client _http;
  final Duration timeout;

  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _http = client ?? http.Client();

  Future<dynamic> send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    String? accessToken,
    Map<String, String>? headers,
  }) async {
    if (!AppConfig.isConfigured) throw const NotConfiguredException();

    var base = AppConfig.supabaseUrl;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    final uri = Uri.parse('$base$path').replace(queryParameters: query);

    final request = http.Request(method, uri);
    request.headers['apikey'] = AppConfig.supabaseKey;
    request.headers['Content-Type'] = 'application/json';
    // Header Authorization hanya dikirim bila ada token pengguna.
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (headers != null) request.headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw const NetworkException();
    } catch (_) {
      // Di titik ini hanya pengiriman request yang dijalankan, jadi kegagalan apa pun (tidak ada jaringan, DNS gagal, koneksi terputus) berarti masalah jaringan.
      throw const NetworkException();
    }
    return _handle(response);
  }

  dynamic _handle(http.Response response) {
    final code = response.statusCode;
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        data = null;
      }
    }

    if (code >= 200 && code < 300) return data;
    if (code == 401) throw const SessionExpiredException();
    if (code >= 500) throw ServerErrorException(code);
    throw ServerRejectedException(
      _messageFrom(data),
      code,
      errorCode: _codeFrom(data),
    );
  }

  String _messageFrom(dynamic data) {
    if (data is Map) {
      for (final key in ['msg', 'message', 'error_description', 'error']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return 'Permintaan ditolak server.';
  }

  String? _codeFrom(dynamic data) {
    if (data is Map) {
      final value = data['error_code'] ?? data['code'];
      if (value is String) return value;
    }
    return null;
  }
}
