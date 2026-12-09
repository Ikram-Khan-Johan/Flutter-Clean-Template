import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/env/app_environment.dart';

/// Logs each request and the raw JSON that comes back.
///
/// Registered **before** [BackendErrorInterceptor], because that one calls
/// `handler.reject(...)` on failure, which ends the interceptor chain — an
/// interceptor added after it would never see an error response.
///
/// Only wired up for the development and staging flavors (see NetworkModule),
/// so production never prints response bodies.
class NetworkLogInterceptor extends Interceptor {
  NetworkLogInterceptor(this._logger);

  /// Whether network bodies may be logged under [environmentName].
  ///
  /// Keyed on the flavor rather than the build type: `kDebugMode` would let a
  /// `flutter run --flavor production` print live response bodies, which is
  /// exactly what this must not do. Pass [AppEnvironment] values.
  static bool isEnabledFor(String environmentName) =>
      environmentName == AppEnvironment.development ||
      environmentName == AppEnvironment.staging;

  final Logger _logger;

  /// Headers whose value is a credential and must never be printed.
  static const _sensitiveHeaders = {'authorization', 'cookie', 'set-cookie'};

  /// Bodies longer than this are cut off — a large product list would
  /// otherwise bury everything else in the console.
  static const _maxBodyChars = 4000;

  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d(
      '→ ${options.method} ${options.uri}\n'
      'headers: ${_redact(options.headers)}'
      '${options.data == null ? '' : '\nbody: ${_pretty(options.data)}'}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final request = response.requestOptions;
    _logger.d(
      '← ${response.statusCode} ${request.method} ${request.uri}\n'
      '${_pretty(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final request = err.requestOptions;
    final status = err.response?.statusCode?.toString() ?? 'no response';
    _logger.e(
      '✖ $status ${request.method} ${request.uri}\n'
      '${err.response?.data == null ? err.message ?? err.type.name : _pretty(err.response?.data)}',
    );
    handler.next(err);
  }

  /// Replaces credential header values, keeping the key visible so it is
  /// still obvious whether the token was attached at all.
  Map<String, dynamic> _redact(Map<String, dynamic> headers) {
    return headers.map(
      (key, value) => MapEntry(
        key,
        _sensitiveHeaders.contains(key.toLowerCase())
            ? '***redacted***'
            : value,
      ),
    );
  }

  /// Indents decoded JSON. Dio hands back a Map/List when the response parsed,
  /// and a String when it did not — both are printed as-is rather than thrown
  /// away, since an unparsed body is usually the thing worth reading.
  String _pretty(Object? data) {
    if (data == null) return '(empty body)';

    String rendered;
    try {
      rendered = _encoder.convert(data);
    } catch (_) {
      // Not JSON-encodable (FormData, a raw String, bytes) — print it plainly.
      rendered = data.toString();
    }

    if (rendered.length <= _maxBodyChars) return rendered;
    return '${rendered.substring(0, _maxBodyChars)}\n'
        '… truncated, ${rendered.length - _maxBodyChars} more characters';
  }
}
