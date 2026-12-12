import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/env/app_environment.dart';

/// Logs each request and its outcome as a numbered pair, so overlapping
/// requests can be told apart and slow ones stand out:
///
/// ```text
/// → #12 POST /orders/7/pickup (auth)
///   {"status":"picked"}
/// ✖ #12 422 POST /orders/7/pickup · 148 ms · 37 B
///   {"message":"Order already picked up"}
/// ```
///
/// A request the auth interceptor re-sends after a token refresh keeps its
/// number and is tagged `retry`; [describe] lets other interceptors name a
/// request the same way.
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

  /// `#12 GET /orders?page=1`: the request as this log names it.
  static String describe(RequestOptions options) {
    final id = options.extra[_idKey];
    return '${id == null ? '' : '#$id '}${options.method} ${_target(options)}';
  }

  static const _idKey = 'networkLog.id';
  static const _startKey = 'networkLog.startedAt';

  /// Shared by every client, so numbers never repeat across them.
  static int _nextId = 0;

  final Logger _logger;

  /// Headers whose value is a credential and must never be printed.
  static const _sensitiveHeaders = {'authorization', 'cookie', 'set-cookie'};

  /// Headers every request carries: printing them is noise. Authorization
  /// shows as the `auth` tag instead.
  static const _routineHeaders = {
    'authorization',
    'content-type',
    'accept',
    'content-length',
  };

  /// A body this short prints on one line; a longer one is indented JSON.
  static const _inlineMaxChars = 100;

  /// Bodies longer than this are cut off — a large product list would
  /// otherwise bury everything else in the console.
  static const _maxBodyChars = 4000;

  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isRetry = options.extra.containsKey(_idKey);
    if (!isRetry) options.extra[_idKey] = ++_nextId;
    options.extra[_startKey] = DateTime.now().microsecondsSinceEpoch;

    final hasAuth = options.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    final tags = [if (hasAuth) 'auth', if (isRetry) 'retry'];
    final headers = _redact(options.headers)
      ..removeWhere((key, _) => _routineHeaders.contains(key.toLowerCase()));

    _logger.t(
      [
        '→ ${describe(options)}${tags.isEmpty ? '' : ' (${tags.join(', ')})'}',
        if (headers.isNotEmpty) '  headers: $headers',
        if (options.data != null) _indent(_render(options.data)),
      ].join('\n'),
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.d(
      [
        _summary('←', response.requestOptions, '${response.statusCode}', [
          _size(response),
        ]),
        _indent(_render(response.data)),
      ].join('\n'),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    _logger.e(
      [
        _summary(
          '✖',
          err.requestOptions,
          response?.statusCode?.toString() ?? _failureName(err.type),
          [if (response != null) _size(response)],
        ),
        _indent(
          response == null
              ? '${err.error ?? err.message ?? err.type.name}'
              : _render(response.data),
        ),
      ].join('\n'),
    );
    handler.next(err);
  }

  /// `← #12 200 GET /orders · 182 ms · 3.4 KB`
  static String _summary(
    String arrow,
    RequestOptions options,
    String outcome,
    List<String> details,
  ) {
    final id = options.extra[_idKey];
    return [
      '$arrow ${id == null ? '' : '#$id '}$outcome ${options.method} '
          '${_target(options)}',
      _elapsed(options),
      ...details,
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  /// The path and query. The host is left out when it is the base URL's,
  /// since every request shares it.
  static String _target(RequestOptions options) {
    final uri = options.uri;
    if (Uri.tryParse(options.baseUrl)?.host != uri.host) return '$uri';
    return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  }

  static String _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! int) return '';
    final micros = DateTime.now().microsecondsSinceEpoch - start;
    return '${(micros / 1000).round()} ms';
  }

  static String _size(Response<dynamic> response) {
    final declared = int.tryParse(
      response.headers.value(Headers.contentLengthHeader) ?? '',
    );
    final bytes = declared ?? _encodedLength(response.data);
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  static int? _encodedLength(Object? data) {
    if (data == null) return 0;
    if (data is String) return utf8.encode(data).length;
    if (data is List<int>) return data.length;
    try {
      return utf8.encode(jsonEncode(data)).length;
    } on Object {
      return null;
    }
  }

  static String _failureName(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout => 'connect timeout',
    DioExceptionType.sendTimeout => 'send timeout',
    DioExceptionType.receiveTimeout => 'receive timeout',
    DioExceptionType.transformTimeout => 'transform timeout',
    DioExceptionType.connectionError => 'connection error',
    DioExceptionType.cancel => 'cancelled',
    DioExceptionType.badCertificate => 'bad certificate',
    DioExceptionType.badResponse => 'bad response',
    DioExceptionType.unknown => 'failed',
  };

  /// Replaces credential header values, keeping the key visible so it is
  /// still obvious whether the header was sent at all.
  static Map<String, dynamic> _redact(Map<String, dynamic> headers) {
    return headers.map(
      (key, value) => MapEntry(
        key,
        _sensitiveHeaders.contains(key.toLowerCase())
            ? '***redacted***'
            : value,
      ),
    );
  }

  /// JSON on one line when it is short, indented when it is not. Dio hands
  /// back a Map/List when the response parsed, and a String when it did
  /// not — both are printed rather than thrown away, since an unparsed body
  /// is usually the thing worth reading.
  static String _render(Object? data) {
    if (data == null || (data is String && data.isEmpty)) {
      return '(empty body)';
    }
    if (data is FormData) {
      // Keys only: values can be personal data or binary.
      final files = data.files.map((f) => '${f.key}=${f.value.filename}');
      return 'form-data fields: ${data.fields.map((f) => f.key).toList()}, '
          'files: ${files.toList()}';
    }

    String rendered;
    try {
      final compact = jsonEncode(data);
      rendered = compact.length <= _inlineMaxChars
          ? compact
          : _encoder.convert(data);
    } on Object {
      // Not JSON-encodable (a raw String, bytes) — print it plainly.
      rendered = data.toString();
    }

    if (rendered.length <= _maxBodyChars) return rendered;
    return '${rendered.substring(0, _maxBodyChars)}\n'
        '… truncated, ${rendered.length - _maxBodyChars} more characters';
  }

  static String _indent(String text) =>
      text.split('\n').map((line) => '  $line').join('\n');
}
