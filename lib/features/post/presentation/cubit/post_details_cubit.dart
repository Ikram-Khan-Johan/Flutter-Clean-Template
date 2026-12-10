import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';
import 'package:flutter_clean_template/features/post/domain/use_cases/get_post_details_use_case.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_state.dart';

@injectable
class PostDetailsCubit extends Cubit<PostDetailsState> {
  PostDetailsCubit(this._getPostDetails) : super(const PostDetailsState());

  final GetPostDetailsUseCase _getPostDetails;

  Future<void> load(int id) async {
    emit(state.copyWith(status: const BaseStatus.loading()));
    try {
      final post = await _getPostDetails.execute(id);
      emit(state.copyWith(status: const BaseStatus.success(), post: post));
    } catch (e, s) {
      emit(
        state.copyWith(status: BaseStatus.failure(ResponseError.from(e, s))),
      );
    }
  }
}
