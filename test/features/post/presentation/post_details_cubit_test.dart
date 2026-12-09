import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/domain/use_cases/get_post_details_use_case.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_cubit.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_state.dart';

class _MockGetPostDetails extends Mock implements GetPostDetailsUseCase {}

void main() {
  const post = PostEntity(id: 1, userId: 1, title: 't', body: 'b');
  late _MockGetPostDetails useCase;

  setUp(() => useCase = _MockGetPostDetails());

  test('emits loading then success with the post', () async {
    when(() => useCase.execute(1)).thenAnswer((_) async => post);
    final cubit = PostDetailsCubit(useCase);

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(const [
        PostDetailsState(status: BaseStatus.loading()),
        PostDetailsState(status: BaseStatus.success(), post: post),
      ]),
    );
    await cubit.load(1);
    await expectation;
  });

  test('emits failure with a normalised ResponseError', () async {
    when(() => useCase.execute(1)).thenThrow(const ResponseError.notFound());
    final cubit = PostDetailsCubit(useCase);

    await cubit.load(1);

    expect(cubit.state.status.failureOrNull, const ResponseError.notFound());
  });
}
