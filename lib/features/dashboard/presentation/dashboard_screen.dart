import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clean_template/app/route/app_router.dart';
import 'package:flutter_clean_template/app/route/app_router.gr.dart';
import 'package:flutter_clean_template/features/dashboard/presentation/components/dashboard_layout.dart';

/// The tab shell. Each tab keeps its own stack: the posts tab enters through
/// [postsTabRoute], so a pushed post opens inside the tab and the bar stays.
@RoutePage()
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: [postsTabRoute(), const SettingsRoute()],
      builder: (context, child) => DashboardLayout(child: child),
    );
  }
}
