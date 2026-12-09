import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';

/// Abstract Factory for the `post` feature: one `create…` per data source
/// the feature owns, so the repository never learns whether data is mocked.
abstract class PostDataSourceFactory {
  PostDataSource createPostDataSource();
}
