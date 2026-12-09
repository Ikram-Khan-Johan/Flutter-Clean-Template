// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i5;
import 'package:flutter/material.dart' as _i6;
import 'package:flutter_clean_template/features/dashboard/presentation/dashboard_screen.dart'
    as _i1;
import 'package:flutter_clean_template/features/post/presentation/post_details_screen.dart'
    as _i2;
import 'package:flutter_clean_template/features/post/presentation/post_list_screen.dart'
    as _i3;
import 'package:flutter_clean_template/features/settings/presentation/settings_screen.dart'
    as _i4;

/// generated route for
/// [_i1.DashboardScreen]
class DashboardRoute extends _i5.PageRouteInfo<void> {
  const DashboardRoute({List<_i5.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i5.PageInfo page = _i5.PageInfo(
    name,
    builder: (data) {
      return const _i1.DashboardScreen();
    },
  );
}

/// generated route for
/// [_i2.PostDetailsScreen]
class PostDetailsRoute extends _i5.PageRouteInfo<PostDetailsRouteArgs> {
  PostDetailsRoute({
    required int postId,
    _i6.Key? key,
    List<_i5.PageRouteInfo>? children,
  }) : super(
         PostDetailsRoute.name,
         args: PostDetailsRouteArgs(postId: postId, key: key),
         rawPathParams: {'id': postId},
         initialChildren: children,
       );

  static const String name = 'PostDetailsRoute';

  static _i5.PageInfo page = _i5.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PostDetailsRouteArgs>(
        orElse: () => PostDetailsRouteArgs(postId: pathParams.getInt('id')),
      );
      return _i2.PostDetailsScreen(postId: args.postId, key: args.key);
    },
  );
}

class PostDetailsRouteArgs {
  const PostDetailsRouteArgs({required this.postId, this.key});

  final int postId;

  final _i6.Key? key;

  @override
  String toString() {
    return 'PostDetailsRouteArgs{postId: $postId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PostDetailsRouteArgs) return false;
    return postId == other.postId && key == other.key;
  }

  @override
  int get hashCode => postId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i3.PostListScreen]
class PostListRoute extends _i5.PageRouteInfo<void> {
  const PostListRoute({List<_i5.PageRouteInfo>? children})
    : super(PostListRoute.name, initialChildren: children);

  static const String name = 'PostListRoute';

  static _i5.PageInfo page = _i5.PageInfo(
    name,
    builder: (data) {
      return const _i3.PostListScreen();
    },
  );
}

/// generated route for
/// [_i4.SettingsScreen]
class SettingsRoute extends _i5.PageRouteInfo<void> {
  const SettingsRoute({List<_i5.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i5.PageInfo page = _i5.PageInfo(
    name,
    builder: (data) {
      return const _i4.SettingsScreen();
    },
  );
}
