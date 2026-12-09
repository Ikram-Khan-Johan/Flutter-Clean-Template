import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/features/post/data/data_source/factory/post_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';
import 'package:flutter_clean_template/features/post/data/remapper/post_model_to_entity_remapper.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/domain/repository/post_repository.dart';

@Singleton(as: PostRepository)
class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl(PostDataSourceFactory factory)
    : _dataSource = factory.createPostDataSource();

  final PostDataSource _dataSource;

  @override
  Future<List<PostEntity>> getPosts(PostsInputEntity input) async {
    final response = await _dataSource.getPosts(
      page: input.page,
      perPage: input.perPage,
    );
    return response.toEntities();
  }

  @override
  Future<PostEntity> getPostDetails({required int id}) async {
    final response = await _dataSource.getPostDetails(id: id);
    return response.toEntity();
  }
}
