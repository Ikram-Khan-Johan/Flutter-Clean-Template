import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
