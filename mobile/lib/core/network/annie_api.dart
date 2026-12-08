import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_service.dart';
import '../config/app_config.dart';
import 'http_request_io.dart'
    if (dart.library.js_interop) 'http_request_web.dart';
import 'http_response.dart';

/// Cliente del backend de ANNIE. Agrega el token de la sesión a cada
/// petición (si hay sesión) para que el servidor sepa de quién son los datos.
class AnnieApi {
  AnnieApi({
    String baseUrl = AppConfig.apiBaseUrl,
    this._request = httpRequest,
    this._accessToken,
  }) : _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl;

  final String _baseUrl;
  final HttpRequestFn _request;
  final Future<String?> Function()? _accessToken;

  Uri uri(String path) => Uri.parse('$_baseUrl$path');

  /// Envía la petición; [json] se codifica como cuerpo JSON. Lanza las
  /// excepciones de red tal cual (p. ej., sin conexión o [TimeoutException]).
  Future<HttpTextResponse> send(
    String method,
    String path, {
    Object? json,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final token = await _accessToken?.call();
    return _request(
      method,
      uri(path),
      headers: {
        'Accept': 'application/json',
        'Authorization': ?(token == null ? null : 'Bearer $token'),
      },
      jsonBody: json == null ? null : jsonEncode(json),
    ).timeout(timeout);
  }
}

final annieApiProvider = Provider<AnnieApi>((ref) {
  final auth = ref.watch(authServiceProvider);
  return AnnieApi(accessToken: auth?.accessToken);
});
