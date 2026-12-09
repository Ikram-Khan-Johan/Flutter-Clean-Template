import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_template/app/route/app_router.gr.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/features/post/presentation/components/post_tile.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_list_cubit.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/base_widgets/pagination/pagination_view.dart';

/// The list for every layout; the screen picks [columns] per form factor.
class PostListView extends StatelessWidget {
  const PostListView({required this.columns, super.key});

  final int columns;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PostListCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.postsTitle)),
      body:
          BlocBuilder<
            PostListCubit,
            BasePaginationState<PostEntity, PostsInputEntity>
          >(
            builder: (context, state) => PaginationView(
              state: state,
              columns: columns,
              onLoadMore: cubit.fetch,
              onRefresh: cubit.refresh,
              emptyTitle: context.l10n.postsEmptyTitle,
              emptyDescription: context.l10n.postsEmptyDescription,
              itemBuilder: (context, post) => PostTile(
                post: post,
                // Typed route args; the path param also makes it deep-linkable.
                onTap: () =>
                    context.router.push(PostDetailsRoute(postId: post.id)),
              ),
            ),
          ),
    );
  }
}
