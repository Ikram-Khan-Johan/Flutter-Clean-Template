import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';

/// The feature's contract with its data layer. Implemented in
/// `data/repository_impl/`; nothing outside `data/` names the impl.
abstract class PostRepository {
  Future<List<PostEntity>> getPosts(PostsInputEntity input);

  Future<PostEntity> getPostDetails({required int id});
}
