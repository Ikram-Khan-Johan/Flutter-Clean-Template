part of 'entities.dart';

/// Parameters of `GetPostsUseCase`. Add filters (search, sort, …) here.
@freezed
abstract class PostsInputEntity with _$PostsInputEntity {
  const factory PostsInputEntity({required int page, required int perPage}) =
      _PostsInputEntity;
}
