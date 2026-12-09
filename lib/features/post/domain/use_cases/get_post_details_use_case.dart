import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/use_case/base_use_case.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/domain/repository/post_repository.dart';

@singleton
class GetPostDetailsUseCase
    with BaseUseCaseWithParams<Future<PostEntity>, int> {
  GetPostDetailsUseCase(this._repository);

  final PostRepository _repository;

  @override
  Future<PostEntity> execute(int params) =>
      _repository.getPostDetails(id: params);
}
