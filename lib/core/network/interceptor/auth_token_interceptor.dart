import 'dart:async';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/constants/constants.dart';
import 'package:flutter_clean_template/core/helper/secure_storage_service.dart';
import 'package:flutter_clean_template/core/network/interceptor/network_log_interceptor.dart';
import 'package:flutter_clean_template/core/network/session/session_expiry_notifier.dart';

/// Attaches the stored access token to every request on the authenticated
/// Dio client, and renews it on a 401.
///
/// - The token is read per request, so a login or logout takes effect
///   immediately without rebuilding the client.
/// - Concurrent 401s share one refresh ([_refreshCompleter]), so a rotating
///   refresh token is never spent twice.
/// - A refused request is retried at most [maxRetries] times.
/// - When the refresh token is missing or rejected (401/403), the tokens are
///   cleared and [SessionExpiryNotifier] fires so the app can route to login.
///   A refresh that could not be *made* (offline, timeout, 5xx) keeps the
///   tokens, so a weak connection never signs anyone out.
/// - With a [logger], every step is logged (the 401, the refresh and its
///   outcome), named the way [NetworkLogInterceptor] names the request:
///
///   ```text
///   401 #12 GET /orders → refreshing token
///   token refresh OK · 230 ms
///   → #12 GET /orders (auth, retry)
///   ```
///
/// Adjust [_readTokens] to the shape your refresh endpoint returns.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(
    this._secureStorage, {
    this.sessionExpiry,
    this.dio,
    this.refreshDio,
    this.maxRetries = 1,
    this.logger,
  });

  static const _retryCountKey = 'retryCount';
  static const _rejectedStatusCodes = {401, 403};

  final SecureStorageService _secureStorage;
  final SessionExpiryNotifier? sessionExpiry;

  /// The client a refused request is retried on (the authenticated one).
  final Dio? dio;

  /// A bare client for the refresh call — injectable for tests.
  final Dio? refreshDio;
  final int maxRetries;

  /// Logs the refresh flow; null keeps it silent (production).
  final Logger? logger;

  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // A retry already carries the renewed token.
    if ((options.extra[_retryCountKey] as int? ?? 0) == 0) {
      final token = await _secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final retryCount = options.extra[_retryCountKey] as int? ?? 0;

    if (err.response?.statusCode != 401 ||
        options.path.contains(AppNetwork.refreshTokenPath) ||
        retryCount >= maxRetries) {
      handler.next(err);
      return;
    }

    final token = await _tokenForRetry(options);
    if (token == null) {
      handler.next(err);
      return;
    }

    try {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_retryCountKey] = retryCount + 1;
      handler.resolve(await (dio ?? Dio()).fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// The token to retry [options] with; null when the refusal stands.
  Future<String?> _tokenForRetry(RequestOptions options) async {
    // Sent before a refresh that has landed since: retry with the new token
    // instead of refreshing again.
    final current = await _secureStorage.getAccessToken();
    if (current != null &&
        current.isNotEmpty &&
        options.headers['Authorization'] != 'Bearer $current') {
      logger?.i(
        '401 ${NetworkLogInterceptor.describe(options)} → retrying with the '
        'token refreshed meanwhile',
      );
      return current;
    }
    return _renew(options);
  }

  /// One refresh at a time, shared by every request that asks while it runs.
  ///
  /// The completer is claimed before the first `await`: any gap between the
  /// check and the claim lets concurrent 401s each start their own refresh,
  /// and with a rotating refresh token every one after the first is refused,
  /// which ends the session.
  Future<String?> _renew(RequestOptions options) async {
    final request = NetworkLogInterceptor.describe(options);
    final pending = _refreshCompleter;
    if (pending != null) {
      logger?.i('401 $request → waiting for the token refresh in progress');
      return pending.future;
    }
    final completer = _refreshCompleter = Completer<String?>();
    logger?.i('401 $request → refreshing token');

    String? newToken;
    try {
      newToken = await _refreshOnce(options.baseUrl);
    } on Object catch (e) {
      logger?.w('token refresh failed ($e) → keeping session');
    } finally {
      _refreshCompleter = null;
      completer.complete(newToken);
    }
    return newToken;
  }

  /// The new access token, or null when there is none to retry with. Ends
  /// the session only when the backend refuses the refresh token.
  Future<String?> _refreshOnce(String baseUrl) async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      logger?.w('token refresh skipped: no refresh token → session ended');
      await _endSession();
      return null;
    }

    final stopwatch = Stopwatch()..start();
    String took() => '${stopwatch.elapsedMilliseconds} ms';
    try {
      final newToken = await _refresh(refreshToken, baseUrl);
      if (newToken == null) {
        logger?.w(
          'token refresh sent no access token → session ended · ${took()}',
        );
        await _endSession();
      } else {
        logger?.i('token refresh OK · ${took()}');
      }
      return newToken;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (_rejectedStatusCodes.contains(status)) {
        logger?.w(
          'token refresh rejected ($status) → session ended · ${took()}',
        );
        await _endSession();
      } else {
        logger?.w(
          'token refresh failed (${status ?? e.type.name}) → keeping session '
          '· ${took()}',
        );
      }
      return null;
    } on Object catch (e) {
      // Not the backend's refusal (a bad body, a bug): keep the session for
      // the next attempt.
      logger?.w('token refresh failed ($e) → keeping session · ${took()}');
      return null;
    }
  }

  Future<String?> _refresh(String refreshToken, String baseUrl) async {
    final client =
        refreshDio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: AppNetwork.connectTimeout,
            sendTimeout: AppNetwork.sendTimeout,
            receiveTimeout: AppNetwork.receiveTimeout,
            contentType: 'application/json',
          ),
        );

    final response = await client.post<dynamic>(
      AppNetwork.refreshTokenPath,
      data: {'refresh_token': refreshToken},
    );
    return _readTokens(response.data);
  }

  /// Stores the tokens in a refresh reply and returns the access token.
  /// Accepts `{"data": {...}}` or a flat body.
  Future<String?> _readTokens(Object? body) async {
    if (body is! Map) return null;
    final data = body['data'] is Map ? body['data'] as Map : body;

    final access = (data['access_token'] ?? data['token']) as String?;
    if (access == null || access.isEmpty) return null;
    await _secureStorage.setAccessToken(access);

    final expiresIn = data['expires_in'];
    await _secureStorage.setAccessTokenExpiry(
      expiresIn is num && expiresIn > 0
          ? DateTime.now().add(Duration(seconds: expiresIn.toInt()))
          : null,
    );

    final refresh = data['refresh_token'] as String?;
    if (refresh != null && refresh.isNotEmpty) {
      await _secureStorage.setRefreshToken(refresh);
    }
    return access;
  }

  Future<void> _endSession() async {
    final hadSession = await _secureStorage.hasAccessToken();
    await _secureStorage.clearAllTokens();
    if (hadSession) sessionExpiry?.notifyExpired();
  }
}
