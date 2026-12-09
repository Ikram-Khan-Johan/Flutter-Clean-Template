import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Injectable wrapper around [FlutterSecureStorage] for access-token storage.
///
/// Registered via DI so it can be mocked in tests instead of relying on a
/// global static.
@lazySingleton
class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _accessTokenExpiryKey = 'access_token_expires_at';

  Future<void> setAccessToken(String token) {
    return _storage.write(key: _accessTokenKey, value: token);
  }

  Future<String?> getAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  Future<bool> hasAccessToken() async {
    final token = await _storage.read(key: _accessTokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAccessToken() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _accessTokenExpiryKey),
    ]);
  }

  /// When the stored access token stops being accepted, worked out on this
  /// device from the `expires_in` the backend sent with it — so a device
  /// clock that is off does not matter. Null clears it: a token stored
  /// without one has no known expiry.
  ///
  /// Written beside every [setAccessToken], so it always describes the token
  /// stored now and never the one before it.
  Future<void> setAccessTokenExpiry(DateTime? expiresAt) {
    if (expiresAt == null) return _storage.delete(key: _accessTokenExpiryKey);
    return _storage.write(
      key: _accessTokenExpiryKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  /// Null when unknown, or when what is stored cannot be read as a time.
  Future<DateTime?> getAccessTokenExpiry() async {
    final value = await _storage.read(key: _accessTokenExpiryKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<void> setRefreshToken(String token) {
    return _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<bool> hasRefreshToken() async {
    final token = await _storage.read(key: _refreshTokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<void> clearRefreshToken() {
    return _storage.delete(key: _refreshTokenKey);
  }

  Future<void> clearAllTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _accessTokenExpiryKey),
    ]);
  }
}
