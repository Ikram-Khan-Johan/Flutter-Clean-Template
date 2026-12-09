import 'package:flutter_clean_template/features/post/data/models/models.dart';

/// Implemented twice: `remote/` (Retrofit, real API) and `mock/` (JSON
/// fixtures). The flavor picks one via the feature's factory.
abstract class PostDataSource {
  Future<List<PostResponseModel>> getPosts({
    required int page,
    required int perPage,
  });

  Future<PostResponseModel> getPostDetails({required int id});
}
