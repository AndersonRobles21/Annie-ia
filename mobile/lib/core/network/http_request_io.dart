import 'dart:convert';
import 'dart:io';

import 'http_response.dart';

/// Petición HTTP con `dart:io` (Android y pruebas). Si hay [jsonBody] se
/// envía como JSON. No lanza por códigos de error HTTP: el llamador decide
/// según [HttpTextResponse.statusCode].
Future<HttpTextResponse> httpRequest(
  String method,
  Uri uri, {
  Map<String, String> headers = const {},
  String? jsonBody,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.openUrl(method, uri);
    headers.forEach(request.headers.set);
    if (jsonBody != null) {
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonBody));
    }
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return HttpTextResponse(response.statusCode, body);
  } finally {
    client.close();
  }
}
