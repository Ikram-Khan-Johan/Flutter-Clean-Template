import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_template/core/injector/injector.dart';
import 'package:flutter_clean_template/features/post/presentation/cubit/post_list_cubit.dart';
import 'package:flutter_clean_template/features/post/presentation/post_list_view.dart';
import 'package:flutter_clean_template/shared/base_widgets/widgets.dart';

@RoutePage()
class PostListScreen extends Screen {
  const PostListScreen({super.key});

  @override
  Widget buildViewWrapper({required Widget child}) {
    return BlocProvider(
      create: (_) => injector<PostListCubit>()..refresh(),
      child: child,
    );
  }

  @override
  Widget buildMobilePortraitView(BuildContext context) =>
      const PostListView(columns: 1);

  @override
  Widget buildMobileLandscapeView(BuildContext context) =>
      const PostListView(columns: 2);

  @override
  Widget buildTabletView(BuildContext context) =>
      const PostListView(columns: 3);
}
