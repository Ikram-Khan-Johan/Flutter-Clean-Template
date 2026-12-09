import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';

part 'post_details_state.freezed.dart';

@freezed
abstract class PostDetailsState with _$PostDetailsState {
  const factory PostDetailsState({
    @Default(BaseStatus.initial()) BaseStatus status,
    PostEntity? post,
  }) = _PostDetailsState;
}
