/// Network settings shared by every Dio client — the authenticated and
/// unauthenticated API clients and the token-refresh client alike.
abstract final class AppNetwork {
  /// Time to open the connection.
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Time to upload the request body.
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Time to wait for the response once the request is sent.
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Endpoint that trades a refresh token for a new access token.
  /// TODO: match your backend.
  static const String refreshTokenPath = '/auth/refresh';
}
