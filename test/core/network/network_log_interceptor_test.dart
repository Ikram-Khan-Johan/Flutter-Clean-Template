import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/helper/app_logger.dart';
import 'package:flutter_clean_template/core/network/interceptor/network_log_interceptor.dart';

class _Lines extends LogOutput {
  final lines = <String>[];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

/// 200 with a list, or 422 with a backend message for paths containing
/// `fail`.
class _Adapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final fail = options.path.contains('fail');
    return ResponseBody.fromString(
      jsonEncode(
        fail
            ? {'message': 'Order already picked up'}
            : [
                {'id': 1, 'title': 'Rice 5kg'},
              ],
      ),
      fail ? 422 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Lines output;
  late Dio dio;

  setUp(() {
    output = _Lines();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = _Adapter()
      ..interceptors.add(
        NetworkLogInterceptor(
          Logger(printer: appLogPrinter(colors: false), output: output),
        ),
      );
  });

  String? idOf(String line) => RegExp('#(\\d+)').firstMatch(line)?.group(1);

  test(
    'a request and its response share a number, with time and size',
    () async {
      await dio.get<dynamic>('/orders', queryParameters: {'page': 1});

      final request = output.lines.firstWhere((l) => l.startsWith('→'));
      final response = output.lines.firstWhere((l) => l.startsWith('←'));
      expect(request, matches(RegExp(r'^→ #\d+ GET /orders\?page=1$')));
      expect(
        response,
        matches(RegExp(r'^← #\d+ 200 GET /orders\?page=1 · \d+ ms · \d+ B$')),
      );
      expect(idOf(response), idOf(request));
      expect(output.lines, contains('  [{"id":1,"title":"Rice 5kg"}]'));
    },
  );

  test('prints no stack frames, boxes or emojis', () async {
    await dio.get<dynamic>('/orders');
    await expectLater(
      dio.post<dynamic>('/orders/7/fail', data: {'status': 'picked'}),
      throwsA(isA<DioException>()),
    );

    final all = output.lines.join('\n');
    expect(all, isNot(contains('#0 ')));
    expect(all, isNot(contains('│')));
    expect(all, isNot(contains('🐛')));
    expect(all, isNot(contains('⛔')));
  });

  test(
    'a failure shows the status, the backend message and the body sent',
    () async {
      await expectLater(
        dio.post<dynamic>('/orders/7/fail', data: {'status': 'picked'}),
        throwsA(isA<DioException>()),
      );

      expect(output.lines, contains('  {"status":"picked"}'));
      expect(
        output.lines,
        contains(matches(RegExp(r'^✖ #\d+ 422 POST /orders/7/fail · \d+ ms'))),
      );
      expect(output.lines, contains('  {"message":"Order already picked up"}'));
    },
  );

  test('tags authenticated requests without printing the token', () async {
    await dio.get<dynamic>(
      '/me',
      options: Options(
        headers: {'Authorization': 'Bearer secret', 'X-Device': 'rider-7'},
      ),
    );

    final all = output.lines.join('\n');
    expect(all, contains(RegExp(r'→ #\d+ GET /me \(auth\)')));
    expect(all, contains('X-Device: rider-7'));
    expect(all, isNot(contains('secret')));
  });

  test('keeps the full URL for a host other than the base URL', () async {
    await dio.get<dynamic>('https://cdn.test/proof.jpg');

    expect(
      output.lines,
      contains(matches(RegExp(r'^→ #\d+ GET https://cdn.test/proof.jpg$'))),
    );
  });
}
