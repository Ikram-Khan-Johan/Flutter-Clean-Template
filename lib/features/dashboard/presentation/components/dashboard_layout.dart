import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/base_widgets/widgets.dart';

/// Bottom bar on a phone in portrait, a side rail everywhere else.
class DashboardLayout extends Screen {
  const DashboardLayout({required this.child, super.key});

  /// The active tab, built by `AutoTabsRouter`.
  final Widget child;

  @override
  Widget buildMobilePortraitView(BuildContext context) {
    final tabs = AutoTabsRouter.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.activeIndex,
        onDestinationSelected: tabs.setActiveIndex,
        destinations: [
          for (final item in _items(context))
            NavigationDestination(icon: Icon(item.$1), label: item.$2),
        ],
      ),
    );
  }

  @override
  Widget buildMobileLandscapeView(BuildContext context) => _withRail(context);

  @override
  Widget buildTabletView(BuildContext context) =>
      _withRail(context, extended: true);

  Widget _withRail(BuildContext context, {bool extended = false}) {
    final tabs = AutoTabsRouter.of(context);
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            child: NavigationRail(
              extended: extended,
              labelType: extended ? null : NavigationRailLabelType.all,
              selectedIndex: tabs.activeIndex,
              onDestinationSelected: tabs.setActiveIndex,
              destinations: [
                for (final item in _items(context))
                  NavigationRailDestination(
                    icon: Icon(item.$1),
                    label: Text(item.$2),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }

  List<(IconData, String)> _items(BuildContext context) => [
    (Icons.article_outlined, context.l10n.tabPosts),
    (Icons.settings_outlined, context.l10n.tabSettings),
  ];
}
