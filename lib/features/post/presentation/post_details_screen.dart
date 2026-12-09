import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_template/core/injector/injector.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_details_cubit.dart';
import 'package:flutter_clean_template/features/post/presentation/post_details_view.dart';
import 'package:flutter_clean_template/shared/base_widgets/widgets.dart';

/// Routed as `posts/:id`, so `@PathParam` fills [postId] from a deep link
/// and `PostDetailsRoute(postId: …)` fills it from code.
@RoutePage()
class PostDetailsScreen extends Screen {
  const PostDetailsScreen({@PathParam('id') required this.postId, super.key});

  final int postId;

  @override
  Widget buildViewWrapper({required Widget child}) {
    return BlocProvider(
      create: (_) => injector<PostDetailsCubit>()..load(postId),
      child: child,
    );
  }

  @override
  Widget buildMobilePortraitView(BuildContext context) =>
      PostDetailsView(postId: postId);

  @override
  Widget buildMobileLandscapeView(BuildContext context) =>
      PostDetailsView(postId: postId, maxContentWidth: 720);

  @override
  Widget buildTabletView(BuildContext context) =>
      PostDetailsView(postId: postId, maxContentWidth: 840);
}
