import 'package:auto_route/auto_route.dart';
import 'package:flutter_clean_template/app/route/app_router.gr.dart';

/// Shell for the posts tab: [AutoTabsRouter] hands each tab one page, so a
/// page pushed from the tab needs a router of its own to land in. This shell
/// renders only an [AutoRouter], keeping the posts stack inside the tab.
final postsTabRoute = EmptyShellRoute('PostsTabRoute');

/// Every screen is registered here. After adding a `@RoutePage()`, run
/// `dart run build_runner build` to regenerate `app_router.gr.dart`.
@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: DashboardRoute.page,
      path: '/',
      initial: true,
      children: [
        AutoRoute(
          page: postsTabRoute,
          path: 'posts',
          initial: true,
          children: [
            AutoRoute(page: PostListRoute.page, path: '', initial: true),
            AutoRoute(page: PostDetailsRoute.page, path: ':id'),
          ],
        ),
        AutoRoute(page: SettingsRoute.page, path: 'settings'),
      ],
    ),
    // Full-screen routes (above the tab bar) go here, e.g.
    // AutoRoute(page: LoginRoute.page, path: '/login'),
  ];
}
