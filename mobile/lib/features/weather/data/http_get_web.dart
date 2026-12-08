import 'dart:js_interop';

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url);

extension type _Response._(JSObject _) implements JSObject {
  external bool get ok;
  external int get status;
  external JSPromise<JSString> text();
}

/// GET de texto con `fetch` del navegador (web; `dart:io` no existe allí).
Future<String> httpGetString(Uri uri) async {
  final response = await _fetch(uri.toString().toJS).toDart;
  if (!response.ok) {
    throw StateError('HTTP ${response.status} al consultar $uri');
  }
  return (await response.text().toDart).toDart;
}
