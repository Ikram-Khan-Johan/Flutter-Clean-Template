import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/env/app_environment.dart';
import 'package:flutter_clean_template/features/post/data/data_source/factory/post_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/factory/post_mock_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/factory/post_remote_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/mock/post_mock_data_source.dart';
import 'package:flutter_clean_template/features/post/data/data_source/remote/post_remote_data_source.dart';

/// Binds the `post` factory per flavor: mock fixtures in development, the
/// real API in staging and production.
@module
abstract class PostDataSourceProvider {
  @Environment(AppEnvironment.development)
  @Singleton(as: PostDataSourceFactory)
  PostMockDataSourceFactory mockFactory(PostMockDataSource post) =>
      PostMockDataSourceFactory(post);

  @Environment(AppEnvironment.staging)
  @Environment(AppEnvironment.production)
  @Singleton(as: PostDataSourceFactory)
  PostRemoteDataSourceFactory remoteFactory(PostRemoteDataSource post) =>
      PostRemoteDataSourceFactory(post);
}
