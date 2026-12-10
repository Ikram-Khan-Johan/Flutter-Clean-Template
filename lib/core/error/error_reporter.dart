import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Receives one unexpected error. [fatal] is true for errors nothing caught.
typedef ErrorSink =
    void Function(Object error, StackTrace stackTrace, {required bool fatal});

/// Where unexpected errors go: programming bugs, payloads that don't match a
/// DTO, and anything else that isn't an ordinary network or backend failure.
///
/// Expected failures (timeouts, offline, 4xx/5xx with a body) are *not*
/// reported; they are normal operation and the UI already explains them.
///
/// Logs by default. To add crash reporting, swap [sink] in `Env.bootstrap`
/// before `runApp`, e.g.
/// `ErrorReporter.sink = (e, s, {required fatal}) => FirebaseCrashlytics.instance.recordError(e, s, fatal: fatal);`
abstract final class ErrorReporter {
  static ErrorSink sink = _log;

  static void report(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  }) {
    try {
      sink(error, stackTrace ?? StackTrace.current, fatal: fatal);
    } on Object {
      // Reporting must never become a second failure.
    }
  }

  @visibleForTesting
  static void reset() => sink = _log;

  static void _log(Object error, StackTrace stackTrace, {required bool fatal}) {
    developer.log(
      fatal ? 'Uncaught error' : 'Unexpected error',
      name: 'ErrorReporter',
      error: error,
      stackTrace: stackTrace,
      level: 1000, // SEVERE
    );
  }
}
