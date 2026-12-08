/// Respuesta HTTP mínima: código y cuerpo como texto.
class HttpTextResponse {
  const HttpTextResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

/// Firma de [httpRequest]; las pruebas la reemplazan por una falsa.
typedef HttpRequestFn = Future<HttpTextResponse> Function(
  String method,
  Uri uri, {
  Map<String, String> headers,
  String? jsonBody,
});
