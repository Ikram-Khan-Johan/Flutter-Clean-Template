import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/injector/injector.config.dart';

final GetIt injector = GetIt.instance;

/// Registers everything annotated for [environment] (an `AppEnvironment`
/// value). Re-run `dart run build_runner build` after changing any
/// DI annotation.
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies(String environment) async {
  // `init` turns async once a module uses `@preResolve` (e.g.
  // SharedPreferences); awaiting covers both shapes.
  // ignore: await_only_futures
  await injector.init(environment: environment);
}
