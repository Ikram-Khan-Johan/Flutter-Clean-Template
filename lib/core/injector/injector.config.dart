// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:logger/logger.dart' as _i974;

import '../../features/post/data/data_source/factory/post_data_source_factory.dart'
    as _i735;
import '../../features/post/data/data_source/factory/post_data_source_provider.dart'
    as _i205;
import '../../features/post/data/data_source/mock/post_mock_data_source.dart'
    as _i298;
import '../../features/post/data/data_source/remote/post_remote_data_source.dart'
    as _i708;
import '../../features/post/data/repository_impl/post_repository_impl.dart'
    as _i41;
import '../../features/post/domain/repository/post_repository.dart' as _i736;
import '../../features/post/domain/use_cases/get_post_details_use_case.dart'
    as _i719;
import '../../features/post/domain/use_cases/get_posts_use_case.dart' as _i794;
import '../../features/post/presentation/cubit/post_details_cubit.dart'
    as _i469;
import '../../features/post/presentation/cubit/post_list_cubit.dart' as _i404;
import '../helper/secure_storage_service.dart' as _i693;
import '../network/session/session_expiry_notifier.dart' as _i258;
import 'module.dart' as _i946;

const String _development = 'development';
const String _staging = 'staging';
const String _production = 'production';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final storageModule = _$StorageModule();
    final loggerModule = _$LoggerModule();
    final postDataSourceProvider = _$PostDataSourceProvider();
    final networkModule = _$NetworkModule();
    gh.singleton<_i258.SessionExpiryNotifier>(
      () => _i258.SessionExpiryNotifier(),
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => storageModule.secureStorage,
    );
    gh.lazySingleton<_i974.Logger>(() => loggerModule.logger);
    gh.lazySingleton<_i298.PostMockDataSource>(
      () => _i298.PostMockDataSource(),
    );
    gh.singleton<_i735.PostDataSourceFactory>(
      () => postDataSourceProvider.mockFactory(gh<_i298.PostMockDataSource>()),
      registerFor: {_development},
    );
    gh.lazySingleton<_i693.SecureStorageService>(
      () => _i693.SecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.singleton<_i361.Dio>(
      () => networkModule.unauthenticatedDio(gh<_i974.Logger>()),
      instanceName: 'unauthenticated',
    );
    gh.lazySingleton<_i708.PostRemoteDataSource>(
      () => _i708.PostRemoteDataSource(
        gh<_i361.Dio>(instanceName: 'unauthenticated'),
      ),
    );
    gh.singleton<_i735.PostDataSourceFactory>(
      () => postDataSourceProvider.remoteFactory(
        gh<_i708.PostRemoteDataSource>(),
      ),
      registerFor: {_staging, _production},
    );
    gh.singleton<_i361.Dio>(
      () => networkModule.authenticatedDio(
        gh<_i693.SecureStorageService>(),
        gh<_i258.SessionExpiryNotifier>(),
        gh<_i974.Logger>(),
      ),
      instanceName: 'authenticated',
    );
    gh.singleton<_i736.PostRepository>(
      () => _i41.PostRepositoryImpl(gh<_i735.PostDataSourceFactory>()),
    );
    gh.singleton<_i719.GetPostDetailsUseCase>(
      () => _i719.GetPostDetailsUseCase(gh<_i736.PostRepository>()),
    );
    gh.singleton<_i794.GetPostsUseCase>(
      () => _i794.GetPostsUseCase(gh<_i736.PostRepository>()),
    );
    gh.factory<_i404.PostListCubit>(
      () => _i404.PostListCubit(gh<_i794.GetPostsUseCase>()),
    );
    gh.factory<_i469.PostDetailsCubit>(
      () => _i469.PostDetailsCubit(gh<_i719.GetPostDetailsUseCase>()),
    );
    return this;
  }
}

class _$StorageModule extends _i946.StorageModule {}

class _$LoggerModule extends _i946.LoggerModule {}

class _$PostDataSourceProvider extends _i205.PostDataSourceProvider {}

class _$NetworkModule extends _i946.NetworkModule {}
