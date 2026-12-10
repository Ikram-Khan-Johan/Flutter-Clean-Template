import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/helper/app_logger.dart';

/// Receives one unexpected error. [fatal] is true for errors nothing caught.
typedef ErrorSink =
    void Function(Object error, StackTrace stackTrace, {required bool fatal});

/// Where unexpected errors go: programming bugs, payloads that don't match a
/// DTO, and anything else that isn't an ordinary network or backend failure.
///
/// Expected failures (timeouts, offline, 4xx/5xx with a body) are *not*
/// reported; they are normal operation and the UI already explains them.
///
/// Each report does two things:
/// 1. prints to the debug console through [appLogger], with its stack trace;
/// 2. passes the error to [sink], for crash reporting.
///
/// [sink] does nothing until crash reporting is added. Plug it in at the top
/// of `Env.bootstrap`, e.g.
/// `ErrorReporter.sink = (e, s, {required fatal}) => FirebaseCrashlytics.instance.recordError(e, s, fatal: fatal);`
/// Console logging carries on either way.
abstract final class ErrorReporter {
  /// Crash reporting. A no-op until one is plugged in.
  static ErrorSink sink = _noSink;

  /// The console the reports print to.
  @visibleForTesting
  static Logger logger = appLogger;

  /// Reports [error]. Pass [printed] when it is already on the console
  /// (Flutter prints framework errors itself), so it is not printed twice.
  static void report(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
    bool printed = false,
  }) {
    final trace = stackTrace ?? StackTrace.current;
    try {
      if (!printed) {
        logger.e(
          // The printer puts this after the error and its stack trace.
          fatal ? '↑ Uncaught error' : '↑ Unexpected error',
          error: error,
          stackTrace: trace,
        );
      }
      sink(error, trace, fatal: fatal);
    } on Object {
      // Reporting must never become a second failure.
    }
  }

  @visibleForTesting
  static void reset() {
    sink = _noSink;
    logger = appLogger;
  }

  static void _noSink(
    Object error,
    StackTrace stackTrace, {
    required bool fatal,
  }) {}
}
