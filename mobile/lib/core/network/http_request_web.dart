import 'dart:js_interop';

import 'http_response.dart';

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url, JSAny options);

extension type _Response._(JSObject _) implements JSObject {
  external int get status;
  external JSPromise<JSString> text();
}

/// Petición HTTP con `fetch` del navegador (web; `dart:io` no existe allí).
Future<HttpTextResponse> httpRequest(
  String method,
  Uri uri, {
  Map<String, String> headers = const {},
  String? jsonBody,
}) async {
  final options = {
    'method': method,
    'headers': {
      ...headers,
      if (jsonBody != null) 'Content-Type': 'application/json',
    },
    'body': ?jsonBody,
  }.jsify()!;
  final response = await _fetch(uri.toString().toJS, options).toDart;
  final body = (await response.text().toDart).toDart;
  return HttpTextResponse(response.status, body);
}
