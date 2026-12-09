import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clean_template/app/app.dart';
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

    FlutterError.onError = (details) {
      log(details.exceptionAsString(), stackTrace: details.stack);
    };

    // Add crash reporting, remote config, etc. here — before DI, so modules
    // can depend on them.

    await configureDependencies(name);

    Bloc.observer = const AppBlocObserver();

    runApp(await builder());
  }
}

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    log('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType}, $error, $stackTrace)');
    super.onError(bloc, error, stackTrace);
  }
}
