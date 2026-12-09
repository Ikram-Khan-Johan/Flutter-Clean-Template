import 'package:flutter_clean_template/features/post/data/data_source/factory/post_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/mock/post_mock_data_source.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';

class PostMockDataSourceFactory implements PostDataSourceFactory {
  PostMockDataSourceFactory(this._post);

  final PostMockDataSource _post;

  @override
  PostDataSource createPostDataSource() => _post;
}
