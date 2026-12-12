import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/constants/constants.dart';
import 'package:flutter_clean_template/core/enum/dio_client_type.dart';
import 'package:flutter_clean_template/core/env/env.dart';
import 'package:flutter_clean_template/core/helper/app_logger.dart';
import 'package:flutter_clean_template/core/helper/secure_storage_service.dart';
import 'package:flutter_clean_template/core/network/interceptor/auth_token_interceptor.dart';
import 'package:flutter_clean_template/core/network/interceptor/backend_error_interceptor.dart';
import 'package:flutter_clean_template/core/network/interceptor/network_log_interceptor.dart';
import 'package:flutter_clean_template/core/network/session/session_expiry_notifier.dart';

@module
abstract class NetworkModule {
  /// Options every API client starts from: base URL, JSON, and the
  /// [AppNetwork] timeouts.
  static BaseOptions _baseOptions(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: AppNetwork.connectTimeout,
    sendTimeout: AppNetwork.sendTimeout,
    receiveTimeout: AppNetwork.receiveTimeout,
    contentType: 'application/json',
  );

  /// Adds the interceptors every client shares, in order.
  ///
  /// The log interceptor comes before [BackendErrorInterceptor]: that one
  /// rejects on failure, which ends the chain, so anything after it would
  /// miss error responses.
  static void _addCommonInterceptors(Dio dio, Logger logger) {
    if (NetworkLogInterceptor.isEnabledFor(Env.shared.name)) {
      dio.interceptors.add(NetworkLogInterceptor(logger));
    }
    dio.interceptors.add(BackendErrorInterceptor());
  }

  /// For endpoints that need no login.
  @Named(DioClientType.unauthenticated)
  @singleton
  Dio unauthenticatedDio(Logger logger) {
    final dio = Dio(_baseOptions(Env.shared.baseUrl));
    _addCommonInterceptors(dio, logger);
    return dio;
  }

  /// The same client plus the bearer token on every request and a token
  /// refresh on 401. Inject it wherever the endpoint requires a login.
  @Named(DioClientType.authenticated)
  @singleton
  Dio authenticatedDio(
    SecureStorageService secureStorage,
    SessionExpiryNotifier sessionExpiry,
    Logger logger,
  ) {
    final dio = Dio(_baseOptions(Env.shared.baseUrl));
    final logsNetwork = NetworkLogInterceptor.isEnabledFor(Env.shared.name);
    dio.interceptors.add(
      AuthTokenInterceptor(
        secureStorage,
        sessionExpiry: sessionExpiry,
        dio: dio,
        logger: logsNetwork ? logger : null,
      ),
    );
    _addCommonInterceptors(dio, logger);
    return dio;
  }
}

@module
abstract class StorageModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();
}

@module
abstract class LoggerModule {
  @lazySingleton
  Logger get logger => appLogger;
}
