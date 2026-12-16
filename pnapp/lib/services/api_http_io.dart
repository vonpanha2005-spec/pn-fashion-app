import 'dart:async';
import 'dart:convert';
import 'dart:io';

String get defaultBackendBaseUrl =>
    Platform.isAndroid ? 'http://10.0.2.2:8080/api' : 'http://localhost:8080/api';

Future<dynamic> sendBackendJson(
  String method,
  String path, {
  Map<String, dynamic>? body,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 1400);
  try {
    final uri = Uri.parse('$defaultBackendBaseUrl$path');
    final req = await client.openUrl(method, uri).timeout(const Duration(milliseconds: 1400));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (body != null) {
      final bytes = utf8.encode(jsonEncode(body));
      req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      req.contentLength = bytes.length;
      req.add(bytes);
    }
    final resp = await req.close().timeout(const Duration(milliseconds: 1800));
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final text = await resp.transform(utf8.decoder).join();
      if (text.isEmpty) return null;
      return jsonDecode(text);
    }
  } catch (_) {
    // Gracefully fall back to local state when Spring Boot server isn't running
  } finally {
    client.close();
  }
  return null;
}
