import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

String get defaultBackendBaseUrl => 'http://localhost:8080/api';

@JS('fetch')
external JSPromise<_JSResponse> _jsFetch(JSString url, [_JSRequestInit? init]);

extension type _JSRequestInit._(JSObject _) implements JSObject {
  external factory _JSRequestInit({
    JSString method,
    JSObject headers,
    JSString? body,
  });
}

extension type _JSResponse._(JSObject _) implements JSObject {
  external bool get ok;
  external int get status;
  external JSPromise<JSString> text();
}

@JS('JSON.parse')
external JSObject _jsonParse(JSString json);

Future<dynamic> sendBackendJson(
  String method,
  String path, {
  Map<String, dynamic>? body,
}) async {
  try {
    final headersJson = jsonEncode({
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    });
    final init = _JSRequestInit(
      method: method.toJS,
      headers: _jsonParse(headersJson.toJS),
      body: body != null ? jsonEncode(body).toJS : null,
    );
    final resp = await _jsFetch(
      '$defaultBackendBaseUrl$path'.toJS,
      init,
    ).toDart.timeout(const Duration(milliseconds: 1800));

    if (resp.ok || (resp.status >= 200 && resp.status < 300)) {
      final raw = (await resp.text().toDart).toDart;
      if (raw.isEmpty) return null;
      return jsonDecode(raw);
    }
  } catch (_) {
    // Gracefully fall back to local state when Spring Boot server isn't running
  }
  return null;
}
