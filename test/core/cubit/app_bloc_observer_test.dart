import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_clean_template/core/cubit/app_bloc_observer.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_state.dart';

void main() {
  final posts = [
    for (var i = 0; i < 25; i++)
      PostEntity(id: i, userId: 1, title: 'title $i', body: 'body ' * 40),
  ];

  test('a paginated list is summarised as counts, not items', () {
    final state = BasePaginationState<PostEntity, int>(
      params: 0,
      items: posts,
      page: 3,
      hasMore: false,
      status: const BaseStatus.success(),
    );

    expect(
      AppBlocObserver.describeState(state),
      'success(), 25 items, page 3, end',
    );
  });

  test('any other state is cut short, with readable statuses', () {
    final description = AppBlocObserver.describeState(
      PostDetailsState(status: const BaseStatus.success(), post: posts.first),
    );

    expect(
      description,
      startsWith('PostDetailsState(status: success(), post:'),
    );
    expect(description.length, AppBlocObserver.maxStateChars + 1); // + '…'
    expect(description, endsWith('…'));
  });

  test('a short state is printed whole', () {
    expect(
      AppBlocObserver.describeState(const PostDetailsState()),
      'PostDetailsState(status: initial(), post: null)',
    );
  });
}
