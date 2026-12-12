import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/helper/app_logger.dart';
import 'package:flutter_clean_template/core/helper/secure_storage_service.dart';
import 'package:flutter_clean_template/core/network/interceptor/auth_token_interceptor.dart';
import 'package:flutter_clean_template/core/network/interceptor/network_log_interceptor.dart';
import 'package:flutter_clean_template/core/network/session/session_expiry_notifier.dart';

/// In-memory tokens. Every read and write yields first, like the platform
/// channel behind the real secure storage, so races show up here too.
class _FakeStorage extends Fake implements SecureStorageService {
  final values = <String, String>{};

  Future<String?> _read(String key) async {
    await Future<void>.delayed(Duration.zero);
    return values[key];
  }

  Future<void> _write(String key, String value) async {
    await Future<void>.delayed(Duration.zero);
    values[key] = value;
  }

  @override
  Future<String?> getAccessToken() => _read('access');

  @override
  Future<String?> getRefreshToken() => _read('refresh');

  @override
  Future<bool> hasAccessToken() async => (await _read('access')) != null;

  @override
  Future<void> setAccessToken(String token) => _write('access', token);

  @override
  Future<void> setRefreshToken(String token) => _write('refresh', token);

  @override
  Future<void> setAccessTokenExpiry(DateTime? expiresAt) async {}

  @override
  Future<void> clearAllTokens() async {
    await Future<void>.delayed(Duration.zero);
    values.clear();
  }
}

class _Lines extends LogOutput {
  final lines = <String>[];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

/// Answers with [handler]'s status and JSON body, after a short delay so
/// concurrent requests overlap.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final (int, Map<String, dynamic>) Function(RequestOptions options) handler;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeStorage storage;
  late SessionExpiryNotifier sessionExpiry;
  late Dio api;

  /// The API accepts only `Bearer fresh`; anything else is a 401.
  final apiAdapter = _Adapter(
    (options) => options.headers['Authorization'] == 'Bearer fresh'
        ? (200, {'ok': true})
        : (401, {'message': 'Unauthenticated.'}),
  );

  void useRefreshEndpoint(_Adapter refreshAdapter, {Logger? logger}) {
    api = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = apiAdapter;
    api.interceptors.addAll([
      AuthTokenInterceptor(
        storage,
        sessionExpiry: sessionExpiry,
        dio: api,
        refreshDio: Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = refreshAdapter,
        logger: logger,
      ),
      // In the same order as NetworkModule, so the log names requests.
      if (logger != null) NetworkLogInterceptor(logger),
    ]);
  }

  setUp(() {
    storage = _FakeStorage()
      ..values['access'] = 'stale'
      ..values['refresh'] = 'r1';
    sessionExpiry = SessionExpiryNotifier();
    apiAdapter.calls = 0;
  });

  test('concurrent 401s share a single refresh and all succeed', () async {
    final refresh = _Adapter(
      (_) => (200, {'access_token': 'fresh', 'refresh_token': 'r2'}),
    );
    useRefreshEndpoint(refresh);

    final responses = await Future.wait([
      for (var i = 0; i < 5; i++) api.get<dynamic>('/orders/$i'),
    ]);

    expect(refresh.calls, 1);
    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(storage.values['access'], 'fresh');
    expect(storage.values['refresh'], 'r2');
  });

  test('a refused refresh token ends the session once', () async {
    final refresh = _Adapter(
      (_) => (401, {'message': 'Refresh token expired'}),
    );
    useRefreshEndpoint(refresh);
    var expiries = 0;
    sessionExpiry.onExpired.listen((_) => expiries++);

    final results = await Future.wait([
      for (var i = 0; i < 3; i++)
        api
            .get<dynamic>('/orders/$i')
            .then<Object?>((r) => r, onError: (Object e) => e),
    ]);
    await Future<void>.delayed(Duration.zero);

    expect(refresh.calls, 1);
    expect(results, everyElement(isA<DioException>()));
    expect(storage.values, isEmpty);
    expect(expiries, 1);
  });

  test('a refresh that fails to reach the server keeps the session', () async {
    final refresh = _Adapter((_) => (503, {'message': 'Maintenance'}));
    useRefreshEndpoint(refresh);
    var expiries = 0;
    sessionExpiry.onExpired.listen((_) => expiries++);

    await expectLater(
      api.get<dynamic>('/orders/1'),
      throwsA(isA<DioException>()),
    );

    expect(storage.values['refresh'], 'r1');
    expect(expiries, 0);
  });

  test('logs the 401, the shared refresh and the retry', () async {
    final output = _Lines();
    final logger = Logger(
      printer: appLogPrinter(colors: false),
      output: output,
    );
    useRefreshEndpoint(
      _Adapter((_) => (200, {'access_token': 'fresh', 'refresh_token': 'r2'})),
      logger: logger,
    );

    await Future.wait([
      for (var i = 0; i < 3; i++) api.get<dynamic>('/orders/$i'),
    ]);
    final log = output.lines.join('\n');

    expect(
      log,
      contains(RegExp(r'401 #\d+ GET /orders/\d → refreshing token')),
    );
    expect(
      RegExp('waiting for the token refresh in progress').allMatches(log),
      hasLength(2),
    );
    expect(log, contains(RegExp(r'token refresh OK · \d+ ms')));
    expect(
      RegExp(r'→ #\d+ GET /orders/\d \(auth, retry\)').allMatches(log),
      hasLength(3),
    );
  });

  test('logs a rejected refresh as the end of the session', () async {
    final output = _Lines();
    useRefreshEndpoint(
      _Adapter((_) => (401, {'message': 'Refresh token expired'})),
      logger: Logger(printer: appLogPrinter(colors: false), output: output),
    );

    await expectLater(
      api.get<dynamic>('/orders/1'),
      throwsA(isA<DioException>()),
    );

    expect(
      output.lines,
      contains(
        matches(RegExp(r'^token refresh rejected \(401\) → session ended')),
      ),
    );
    // The original 401 still reaches the network log as the final outcome.
    expect(
      output.lines,
      contains(matches(RegExp(r'^✖ #\d+ 401 GET /orders/1'))),
    );
  });
}
