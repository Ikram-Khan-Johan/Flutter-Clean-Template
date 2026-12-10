import 'dart:io';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_clean_template/core/error/error_reporter.dart';
import 'package:flutter_clean_template/core/network/backend_error.dart';

part 'response_error.freezed.dart';

/// Every failure the app can show, normalised from whatever was thrown.
///
/// Cubits catch anything and call [ResponseError.from]; the UI turns it into
/// text with `context.errorLocalization.responseError(error)`. A new case
/// needs a matching l10n key and an arm in `ErrorLocalization`.
@freezed
sealed class ResponseError with _$ResponseError implements Exception {
  const ResponseError._();

  const factory ResponseError.badResponse() = BadResponse;

  const factory ResponseError.notFound() = NotFound;

  const factory ResponseError.unAuthorized() = UnAuthorized;

  const factory ResponseError.noInternetConnection() = NoInternetConnection;

  const factory ResponseError.unExpected() = UnExpected;

  const factory ResponseError.sendTimeOut() = SendTimeOut;

  const factory ResponseError.connectionTimeOut() = ConnectionTimeOut;

  const factory ResponseError.receiveTimeOut() = ReceiveTimeOut;

  const factory ResponseError.cancel() = Cancel;

  const factory ResponseError.unknown() = Unknown;

  const factory ResponseError.conflict() = Conflict;

  const factory ResponseError.unProcessable() = UnProcessable;

  const factory ResponseError.tooManyRequest() = TooManyRequest;

  const factory ResponseError.internalServerError() = InternalServerError;

  const factory ResponseError.badGateway() = BadGateway;

  /// A message the backend sent, plus any per-field validation messages.
  const factory ResponseError.errorWithMessage(
    String errorMessage, [
    @Default(<String, List<String>>{}) Map<String, List<String>> fieldErrors,
  ]) = ErrorWithMessage;

  /// Normalises anything a cubit can catch. Pass the catch's [stackTrace]:
  /// failures that aren't ordinary network or backend errors (a payload that
  /// doesn't match its DTO, a null-check bug) are reported to [ErrorReporter]
  /// with it, so they are never silently shown as "unexpected".
  // ignore: prefer_constructors_over_static_methods
  static ResponseError from(Object object, [StackTrace? stackTrace]) {
    try {
      if (object is ResponseError) return object;

      if (object is BackendError) {
        return ResponseError.errorWithMessage(
          object.message,
          object.fieldErrors,
        );
      }

      if (object is DioException) {
        // BackendErrorInterceptor may have already mapped the failure and
        // attached it to `error`; prefer that.
        if (object.error is ResponseError) {
          return object.error! as ResponseError;
        }
        if (object.error is SocketException) {
          return const ResponseError.noInternetConnection();
        }
        switch (object.type) {
          case DioExceptionType.sendTimeout:
            return const ResponseError.sendTimeOut();
          case DioExceptionType.connectionTimeout:
            return const ResponseError.connectionTimeOut();
          case DioExceptionType.receiveTimeout:
            return const ResponseError.receiveTimeOut();
          case DioExceptionType.cancel:
            return const ResponseError.cancel();
          case DioExceptionType.connectionError:
            return const ResponseError.noInternetConnection();
          case DioExceptionType.unknown:
            // Not a timeout, refusal or HTTP status: a TLS failure, a body
            // that isn't valid JSON, or a bug in an interceptor.
            ErrorReporter.report(object.error ?? object, object.stackTrace);
            return const ResponseError.unknown();
          default:
            return _fromStatusCode(object.response?.statusCode);
        }
      }

      if (object is String) return ResponseError.errorWithMessage(object);

      ErrorReporter.report(object, stackTrace);
      return const ResponseError.unExpected();
    } on Object catch (error, trace) {
      ErrorReporter.report(error, trace);
      return const ResponseError.unExpected();
    }
  }

  static ResponseError _fromStatusCode(int? statusCode) {
    return switch (statusCode) {
      400 => const ResponseError.badResponse(),
      401 => const ResponseError.unAuthorized(),
      404 => const ResponseError.notFound(),
      409 => const ResponseError.conflict(),
      422 => const ResponseError.unProcessable(),
      429 => const ResponseError.tooManyRequest(),
      500 => const ResponseError.internalServerError(),
      502 => const ResponseError.badGateway(),
      _ => const ResponseError.unExpected(),
    };
  }

  bool get isNoInternet => this is NoInternetConnection;

  bool get isValidation =>
      this is ErrorWithMessage &&
      (this as ErrorWithMessage).fieldErrors.isNotEmpty;

  /// The backend's first message for [field], e.g. `error.fieldError('email')`.
  /// Null when this failure carries no message for that field.
  String? fieldError(String field) {
    final self = this;
    if (self is! ErrorWithMessage) return null;
    final messages = self.fieldErrors[field];
    return (messages == null || messages.isEmpty) ? null : messages.first;
  }
}
