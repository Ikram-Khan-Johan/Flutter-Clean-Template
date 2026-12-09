import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/helper/mock_data_helper.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';
import 'package:flutter_clean_template/features/post/data/models/models.dart';

/// Serves `assets/mock/post/` fixtures, decoded with the same DTOs as the
/// remote source, so the development flavor runs fully offline.
@LazySingleton()
class PostMockDataSource implements PostDataSource {
  static const _postsFixture = 'assets/mock/post/posts.json';

  Future<List<PostResponseModel>> _all() async {
    final json = await MockDataHelper.loadJsonList(_postsFixture);
    return json.map(PostResponseModel.fromJson).toList();
  }

  @override
  Future<List<PostResponseModel>> getPosts({
    required int page,
    required int perPage,
  }) async {
    await MockDataHelper.simulateLatency();
    return MockDataHelper.paginate(await _all(), page: page, perPage: perPage);
  }

  @override
  Future<PostResponseModel> getPostDetails({required int id}) async {
    await MockDataHelper.simulateLatency();
    final match = (await _all()).where((post) => post.id == id);
    if (match.isEmpty) throw const ResponseError.notFound();
    return match.first;
  }
}
