import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/error/error_reporter.dart';
import 'package:flutter_clean_template/core/helper/app_logger.dart';

class _Lines extends LogOutput {
  final lines = <String>[];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

void main() {
  late _Lines console;
  late List<bool> sunk;

  setUp(() {
    console = _Lines();
    sunk = [];
    ErrorReporter.logger = Logger(
      printer: appLogPrinter(colors: false),
      output: console,
    );
    ErrorReporter.sink = (error, stackTrace, {required fatal}) =>
        sunk.add(fatal);
  });
  tearDown(ErrorReporter.reset);

  (Object, StackTrace) throwInOrderParsing() {
    try {
      ('12' as dynamic) as int?; // a DTO field the backend sent as a string
    } catch (e, s) {
      return (e, s);
    }
    throw StateError('unreachable');
  }

  test('prints the error and where it was thrown, then forwards it', () {
    final (error, trace) = throwInOrderParsing();

    ErrorReporter.report(error, trace);

    final printed = console.lines.join('\n');
    expect(printed, contains('Unexpected error'));
    expect(printed, contains("type 'String' is not a subtype of type 'int?'"));
    // The frame of the throw, not of the logging call.
    expect(printed, contains('throwInOrderParsing'));
    expect(printed, contains('error_reporter_test.dart'));
    expect(sunk, [false]);
  });

  test('an uncaught error is labelled as such and forwarded as fatal', () {
    ErrorReporter.report(StateError('boom'), StackTrace.current, fatal: true);

    expect(console.lines.join('\n'), contains('Uncaught error'));
    expect(sunk, [true]);
  });

  test(
    'an error Flutter already printed is forwarded but not printed again',
    () {
      ErrorReporter.report(
        StateError('layout'),
        null,
        fatal: true,
        printed: true,
      );

      expect(console.lines, isEmpty);
      expect(sunk, [true]);
    },
  );

  test('a failing crash reporter never throws out of report', () {
    ErrorReporter.sink = (error, stackTrace, {required fatal}) =>
        throw Exception('crash reporter offline');

    expect(() => ErrorReporter.report(StateError('x'), null), returnsNormally);
    expect(console.lines.join('\n'), contains('Unexpected error'));
  });

  test('with no crash reporter plugged in, it still logs', () {
    ErrorReporter.reset();
    ErrorReporter.logger = Logger(
      printer: appLogPrinter(colors: false),
      output: console,
    );

    ErrorReporter.report(StateError('x'), null);

    expect(console.lines, isNotEmpty);
  });
}
