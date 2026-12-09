import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/constants/constants.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_cubit.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/domain/use_cases/get_posts_use_case.dart';

/// Paginated list: the base cubit owns paging, appending, refresh and the
/// failure handling; this only says how to fetch one page.
@injectable
class PostListCubit extends BasePaginationCubit<PostEntity, PostsInputEntity> {
  PostListCubit(this._getPosts)
    : super(
        const PostsInputEntity(page: 1, perPage: AppPagination.perPage),
        perPage: AppPagination.perPage,
      );

  final GetPostsUseCase _getPosts;

  @override
  Future<List<PostEntity>> fetchPage({
    required int page,
    required int perPage,
  }) => _getPosts.execute(params.copyWith(page: page, perPage: perPage));
}
