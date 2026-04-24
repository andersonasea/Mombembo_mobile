import "dart:convert";

import "../../core/api_client.dart";

class AuthApi {
  AuthApi(this._client);
  final ApiClient _client;
  static const _userKey = "mobembo_user";

  Future<bool> hasSession() async {
    final token = await _client.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      "/auth/login",
      body: {"email": email, "password": password},
    );

    final data = response["data"];
    if (data is! Map<String, dynamic>) {
      throw ApiException(500, "Réponse login invalide");
    }
    final token = data["token"]?.toString();
    if (token == null || token.isEmpty) {
      throw ApiException(500, "Token manquant");
    }
    await _client.setToken(token);
    final user = data["user"];
    if (user is Map<String, dynamic>) {
      await _client.setStorageValue(_userKey, jsonEncode(user));
    }
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _client.post(
      "/auth/register",
      body: {
        "name": name,
        "email": email,
        "phone": phone,
        "password": password,
        "confirmPassword": confirmPassword,
      },
    );

    final data = response["data"];
    if (data is! Map<String, dynamic>) {
      throw ApiException(500, "Réponse register invalide");
    }

    final token = data["token"]?.toString();
    if (token != null && token.isNotEmpty) {
      await _client.setToken(token);
    }
    final user = data["user"];
    if (user is Map<String, dynamic>) {
      await _client.setStorageValue(_userKey, jsonEncode(user));
    }
    return data;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final raw = await _client.getStorageValue(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _client.clearToken();
    await _client.clearStorageValue(_userKey);
  }
}
