import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:flutter_clean_template/core/enum/dio_client_type.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';
import 'package:flutter_clean_template/features/post/data/models/models.dart';

part 'post_remote_data_source.g.dart';

/// Switch to `DioClientType.authenticated` for endpoints that need a login.
@RestApi()
@LazySingleton()
abstract class PostRemoteDataSource implements PostDataSource {
  @factoryMethod
  factory PostRemoteDataSource(@Named(DioClientType.unauthenticated) Dio dio) =
      _PostRemoteDataSource;

  @override
  @GET('/posts')
  Future<List<PostResponseModel>> getPosts({
    @Query('_page') required int page,
    @Query('_limit') required int perPage,
  });

  @override
  @GET('/posts/{id}')
  Future<PostResponseModel> getPostDetails({@Path('id') required int id});
}
