import 'package:flutter_clean_template/core/env/app_environment.dart';
import 'package:flutter_clean_template/core/env/env.dart';

class ProductionConfig extends Env {
  ProductionConfig({super.autoBootstrap});

  @override
  String get name => AppEnvironment.production;

  // TODO: point at your production backend.
  @override
  String get baseUrl => 'https://jsonplaceholder.typicode.com';
}
