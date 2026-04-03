import "package:flutter_secure_storage/flutter_secure_storage.dart";

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccessTokenKey = "access_token";
  static const _kRefreshTokenKey = "refresh_token";

  static const _kUserIdKey = "auth_user_id";
  static const _kNameKey = "auth_name";
  static const _kExpiresAtKey = "auth_expires_at";

  static const _kUsernameKey = "auth_username";
  static const _kPasswordKey = "auth_password";

  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _kAccessTokenKey, value: token);
  }

  Future<String?> readAccessToken() async {
    return _storage.read(key: _kAccessTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _kRefreshTokenKey, value: token);
  }

  Future<String?> readRefreshToken() async {
    return _storage.read(key: _kRefreshTokenKey);
  }

  Future<void> saveSession({
    required String token,
    required int userId,
    required String name,
    required String expiresAt,
  }) async {
    await _storage.write(key: _kAccessTokenKey, value: token);
    await _storage.write(key: _kUserIdKey, value: userId.toString());
    await _storage.write(key: _kNameKey, value: name);
    await _storage.write(key: _kExpiresAtKey, value: expiresAt);
  }

  Future<({String token, int userId, String name, String expiresAt})?> readSession() async {
    final token = await _storage.read(key: _kAccessTokenKey);
    if (token == null || token.isEmpty) return null;

    final userIdRaw = await _storage.read(key: _kUserIdKey);
    final name = await _storage.read(key: _kNameKey);
    final expiresAt = await _storage.read(key: _kExpiresAtKey);

    final userId = int.tryParse(userIdRaw ?? "");
    if (userId == null || name == null || expiresAt == null) {
      return null;
    }

    return (token: token, userId: userId, name: name, expiresAt: expiresAt);
  }

  Future<void> saveCredentials({
    required String username,
    required String password,
  }) async {
    await _storage.write(key: _kUsernameKey, value: username);
    await _storage.write(key: _kPasswordKey, value: password);
  }

  Future<({String username, String password})?> readCredentials() async {
    final username = await _storage.read(key: _kUsernameKey);
    final password = await _storage.read(key: _kPasswordKey);

    if (username == null || username.isEmpty) return null;
    if (password == null || password.isEmpty) return null;

    return (username: username, password: password);
  }

  Future<void> clear() async {
    await _storage.delete(key: _kAccessTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
    await _storage.delete(key: _kUserIdKey);
    await _storage.delete(key: _kNameKey);
    await _storage.delete(key: _kExpiresAtKey);
    await _storage.delete(key: _kUsernameKey);
    await _storage.delete(key: _kPasswordKey);
  }

  Future<bool> hasAccessToken() async {
    final token = await readAccessToken();
    return token != null && token.isNotEmpty;
  }
}
