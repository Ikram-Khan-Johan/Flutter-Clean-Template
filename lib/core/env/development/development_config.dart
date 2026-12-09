import 'package:flutter_clean_template/core/env/app_environment.dart';
import 'package:flutter_clean_template/core/env/env.dart';

class DevelopmentConfig extends Env {
  DevelopmentConfig({super.autoBootstrap});

  @override
  String get name => AppEnvironment.development;

  // TODO: point at your development backend.
  @override
  String get baseUrl => 'https://jsonplaceholder.typicode.com';
}
