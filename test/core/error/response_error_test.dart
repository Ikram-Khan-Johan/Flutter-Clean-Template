import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/error/error_reporter.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/network/backend_error.dart';

void main() {
  DioException withStatus(int code) {
    final options = RequestOptions(path: '/x');
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(requestOptions: options, statusCode: code),
    );
  }

  test('maps status codes', () {
    expect(
      ResponseError.from(withStatus(401)),
      const ResponseError.unAuthorized(),
    );
    expect(ResponseError.from(withStatus(404)), const ResponseError.notFound());
    expect(
      ResponseError.from(withStatus(500)),
      const ResponseError.internalServerError(),
    );
  });

  test('keeps field errors from a validation body', () {
    final error = ResponseError.from(
      BackendError.fromJson({
        'errors': {
          'email': ['The email is taken.'],
        },
      }),
    );

    expect(error.isValidation, isTrue);
    expect(error.fieldError('email'), 'The email is taken.');
  });

  group('reporting', () {
    final reported = <(Object, StackTrace)>[];

    setUp(() {
      reported.clear();
      ErrorReporter.sink = (error, stackTrace, {required fatal}) =>
          reported.add((error, stackTrace));
      // Console output is covered in error_reporter_test.dart.
      ErrorReporter.logger = Logger(output: _Silent());
    });
    tearDown(ErrorReporter.reset);

    test('reports a payload that does not match its DTO, with its trace', () {
      late Object thrown;
      late StackTrace trace;
      try {
        // What json_serializable throws when the backend sends "id": "12".
        ('12' as dynamic) as int?;
      } catch (e, s) {
        thrown = e;
        trace = s;
      }

      expect(
        ResponseError.from(thrown, trace),
        const ResponseError.unExpected(),
      );
      expect(reported, hasLength(1));
      expect(reported.single.$1, isA<TypeError>());
      expect(reported.single.$2, same(trace));
    });

    test('reports a Dio failure of unknown cause', () {
      final cause = const FormatException('Unexpected character');
      final error = ResponseError.from(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          error: cause,
        ),
      );

      expect(error, const ResponseError.unknown());
      expect(reported.single.$1, same(cause));
    });

    test('does not report ordinary network and backend failures', () {
      ResponseError.from(withStatus(500));
      ResponseError.from(
        DioException.connectionTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: RequestOptions(path: '/x'),
        ),
      );
      ResponseError.from(BackendError(message: 'Order already picked up'));
      ResponseError.from(const ResponseError.notFound());

      expect(reported, isEmpty);
    });
  });
}

class _Silent extends LogOutput {
  @override
  void output(OutputEvent event) {}
}
