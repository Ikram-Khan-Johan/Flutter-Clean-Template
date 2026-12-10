import 'package:logger/logger.dart';

/// The app's one logger. A top-level instance rather than only a DI
/// registration, because the bootstrap error handlers and [ErrorReporter]
/// run before DI is configured; DI hands out this same instance.
///
/// Prints in debug builds only (the logger's default filter).
final Logger appLogger = Logger(printer: appLogPrinter());

/// How the app's [Logger] prints: one compact entry per event, coloured by
/// level (trace grey, info blue, warning orange, error red).
///
/// - `methodCount: 0`: a plain message prints no stack frames. They would
///   always point at the logging call itself (an interceptor, the bloc
///   observer), which says nothing.
/// - A log that passes `error:` still prints up to `errorMethodCount` frames
///   of the stack trace given with it, because that one does matter.
/// - No boxes and no emojis: they doubled every entry's height and wrapped
///   in a narrow debug console.
PrettyPrinter appLogPrinter({bool colors = true}) => PrettyPrinter(
  methodCount: 0,
  errorMethodCount: 8,
  printEmojis: false,
  noBoxingByDefault: true,
  colors: colors,
);
