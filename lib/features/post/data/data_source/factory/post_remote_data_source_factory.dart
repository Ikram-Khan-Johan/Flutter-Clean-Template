import 'package:flutter_clean_template/features/post/data/data_source/factory/post_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';
import 'package:flutter_clean_template/features/post/data/data_source/remote/post_remote_data_source.dart';

class PostRemoteDataSourceFactory implements PostDataSourceFactory {
  PostRemoteDataSourceFactory(this._post);

  final PostRemoteDataSource _post;

  @override
  PostDataSource createPostDataSource() => _post;
}
