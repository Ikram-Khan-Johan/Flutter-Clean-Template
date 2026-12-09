import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_template/core/error/error_localization.dart';
import 'package:flutter_clean_template/features/post/presentation/components/post_details_content.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_cubit.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_state.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/widgets/empty_state_widget.dart';

/// [maxContentWidth] keeps lines readable on wide windows.
class PostDetailsView extends StatelessWidget {
  const PostDetailsView({
    required this.postId,
    this.maxContentWidth = double.infinity,
    super.key,
  });

  final int postId;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.postDetailsTitle)),
      body: BlocBuilder<PostDetailsCubit, PostDetailsState>(
        builder: (context, state) {
          final failure = state.status.failureOrNull;
          final post = state.post;
          if (failure != null) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              title: context.l10n.somethingWentWrong,
              description: context.errorLocalization.responseError(failure),
              onRetry: () => context.read<PostDetailsCubit>().load(postId),
            );
          }
          if (post == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: PostDetailsContent(post: post),
            ),
          );
        },
      ),
    );
  }
}
