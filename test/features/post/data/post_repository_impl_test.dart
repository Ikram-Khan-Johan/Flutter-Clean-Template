import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_clean_template/features/post/data/data_source/factory/post_data_source_factory.dart';
import 'package:flutter_clean_template/features/post/data/data_source/post_data_source.dart';
import 'package:flutter_clean_template/features/post/data/models/models.dart';
import 'package:flutter_clean_template/features/post/data/repository_impl/post_repository_impl.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';

class _MockFactory extends Mock implements PostDataSourceFactory {}

class _MockDataSource extends Mock implements PostDataSource {}

void main() {
  late _MockDataSource dataSource;
  late PostRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    final factory = _MockFactory();
    when(factory.createPostDataSource).thenReturn(dataSource);
    repository = PostRepositoryImpl(factory);
  });

  test('maps response models to entities, filling nulls', () async {
    when(() => dataSource.getPosts(page: 1, perPage: 10)).thenAnswer(
      (_) async => const [
        PostResponseModel(id: 1, userId: 2, title: 'Hello', body: 'World'),
        PostResponseModel(id: 2),
      ],
    );

    final result = await repository.getPosts(
      const PostsInputEntity(page: 1, perPage: 10),
    );

    expect(result, const [
      PostEntity(id: 1, userId: 2, title: 'Hello', body: 'World'),
      PostEntity(id: 2, userId: 0, title: '', body: ''),
    ]);
  });

  test('propagates data source errors', () {
    when(() => dataSource.getPostDetails(id: 9)).thenThrow(Exception('boom'));

    expect(() => repository.getPostDetails(id: 9), throwsException);
  });
}
