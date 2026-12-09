import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/use_case/base_use_case.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/domain/repository/post_repository.dart';

@singleton
class GetPostsUseCase
    with BaseUseCaseWithParams<Future<List<PostEntity>>, PostsInputEntity> {
  GetPostsUseCase(this._repository);

  final PostRepository _repository;

  @override
  Future<List<PostEntity>> execute(PostsInputEntity params) =>
      _repository.getPosts(params);
}
