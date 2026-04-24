import "dart:convert";

import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "package:http/http.dart" as http;

import "api_config.dart";

const _tokenKey = "mobembo_jwt";

class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.code});

  final int statusCode;
  final String message;
  final String? code;
}

class ApiClient {
  ApiClient({http.Client? httpClient, FlutterSecureStorage? storage})
    : _http = httpClient ?? http.Client(),
      _storage = storage ?? const FlutterSecureStorage();

  final http.Client _http;
  final FlutterSecureStorage _storage;

  Future<void> setToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _storage.delete(key: _tokenKey);
      return;
    }
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);
  Future<void> clearToken() => _storage.delete(key: _tokenKey);
  Future<void> setStorageValue(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<String?> getStorageValue(String key) => _storage.read(key: key);
  Future<void> clearStorageValue(String key) => _storage.delete(key: key);

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = kApiBaseUrl.endsWith("/")
        ? kApiBaseUrl.substring(0, kApiBaseUrl.length - 1)
        : kApiBaseUrl;
    final normalized = path.startsWith("/") ? path : "/$path";
    return Uri.parse("$base$normalized").replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool auth = false,
  }) => _request("GET", path, query: query, auth: auth);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) => _request("POST", path, body: body, auth: auth);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) => _request("PATCH", path, body: body, auth: auth);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final headers = <String, String>{
      "Accept": "application/json",
      "Content-Type": "application/json",
    };
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }
    }

    final uri = _uri(path, query);
    late final http.Response response;
    if (method == "GET") {
      response = await _http.get(uri, headers: headers);
    } else if (method == "POST") {
      response = await _http.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
    } else if (method == "PATCH") {
      response = await _http.patch(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
    } else {
      throw ApiException(500, "Méthode HTTP non supportée: $method");
    }

    Map<String, dynamic> payload;
    try {
      payload = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(response.statusCode, "Réponse API invalide");
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    final error = payload["error"];
    if (error is Map<String, dynamic>) {
      throw ApiException(
        response.statusCode,
        error["message"]?.toString() ?? "Erreur API",
        code: error["code"]?.toString(),
      );
    }
    throw ApiException(response.statusCode, "Erreur API");
  }
}
