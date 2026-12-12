import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/app/app.dart';
import 'package:flutter_clean_template/core/cubit/app_bloc_observer.dart';
import 'package:flutter_clean_template/core/error/error_reporter.dart';
import 'package:flutter_clean_template/core/injector/injector.dart';

/// The running flavor's configuration and the app's single bootstrap path.
///
/// Each `main_<flavor>.dart` instantiates one subclass, which sets
/// [Env.shared], configures DI for its environment and runs the app.
abstract class Env {
  Env({bool autoBootstrap = true}) {
    WidgetsFlutterBinding.ensureInitialized();
    shared = this;
    if (autoBootstrap) {
      bootstrap(() => const App());
    }
  }

  static Env? _shared;

  /// The running flavor's config. Always present in the app.
  ///
  /// Widget tests pump widgets without bootstrapping a flavor, so anything
  /// read during `build` must check [isConfigured] first.
  static Env get shared => _shared!;

  static set shared(Env? value) => _shared = value;

  /// Whether a flavor has been bootstrapped. False in widget tests.
  static bool get isConfigured => _shared != null;

  /// Resets the current environment. Helpful for isolating tests.
  @visibleForTesting
  static void reset() => _shared = null;

  /// One of the [AppEnvironment] values; selects the DI registrations.
  String get name;

  /// Base URL every API client starts from.
  String get baseUrl;

  Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
    WidgetsFlutterBinding.ensureInitialized();

    // Add crash reporting here, before anything can fail: set
    // `ErrorReporter.sink` (see ErrorReporter), then remote config etc.
    // Console logging of errors needs no setup.

    // Errors in build, layout and paint. presentError prints Flutter's own
    // detailed report (with the widget that failed), so the reporter only
    // forwards it to crash reporting instead of printing it again.
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      ErrorReporter.report(
        details.exception,
        details.stack,
        fatal: true,
        printed: true,
      );
    };

    // Uncaught async errors: a future nobody awaited, a callback that threw.
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      ErrorReporter.report(error, stackTrace, fatal: true);
      return true;
    };

    await configureDependencies(name);

    Bloc.observer = AppBlocObserver(injector<Logger>());

    runApp(await builder());
  }
}
