import 'package:flutter_clean_template/core/env/app_environment.dart';
import 'package:flutter_clean_template/core/env/env.dart';

class StagingConfig extends Env {
  StagingConfig({super.autoBootstrap});

  @override
  String get name => AppEnvironment.staging;

  // TODO: point at your staging backend.
  @override
  String get baseUrl => 'https://jsonplaceholder.typicode.com';
}
