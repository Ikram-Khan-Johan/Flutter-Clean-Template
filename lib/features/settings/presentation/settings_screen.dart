import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clean_template/core/env/env.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/base_widgets/widgets.dart';

/// A presentation-only feature: no data layer, no cubit.
@RoutePage()
class SettingsScreen extends Screen {
  const SettingsScreen({super.key});

  @override
  Widget buildMobilePortraitView(BuildContext context) => _view(context);

  @override
  Widget buildMobileLandscapeView(BuildContext context) => _view(context);

  @override
  Widget buildTabletView(BuildContext context) => _view(context);

  Widget _view(BuildContext context) {
    final l10n = context.l10n;
    final configured = Env.isConfigured;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.settingsEnvironment),
            subtitle: Text(configured ? Env.shared.name : '-'),
          ),
          ListTile(
            title: Text(l10n.settingsBaseUrl),
            subtitle: Text(configured ? Env.shared.baseUrl : '-'),
          ),
        ],
      ),
    );
  }
}
