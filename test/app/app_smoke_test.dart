import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_clean_template/app/app.dart';
import 'package:flutter_clean_template/core/env/development/development_config.dart';
import 'package:flutter_clean_template/core/env/env.dart';
import 'package:flutter_clean_template/core/injector/injector.dart';

/// Boots the real DI graph for the development flavor (mock data sources)
/// and walks list → details, so wiring and routing are covered.
///
/// Needs the fixtures, which are flavor-only assets:
/// `flutter test --flavor development`.
void main() {
  var fixturesBundled = false;

  setUpAll(() async {
    try {
      await rootBundle.load('assets/mock/post/posts.json');
      fixturesBundled = true;
    } on Object {
      fixturesBundled = false;
    }
  });

  /// Skips [body] when the run has no development fixtures.
  Future<void> Function(WidgetTester) withFixtures(
    Future<void> Function(WidgetTester) body,
  ) => (tester) async {
    if (!fixturesBundled) {
      markTestSkipped(
        'Mock fixtures missing: run flutter test --flavor development',
      );
      return;
    }
    await body(tester);
  };

  setUp(() async {
    // rootBundle caches each asset's Future; one cached in an earlier test's
    // fake-async zone never completes in the next.
    rootBundle.clear();
    DevelopmentConfig(autoBootstrap: false);
    await configureDependencies(Env.shared.name);
  });

  tearDown(() async {
    await injector.reset();
    Env.reset();
  });

  void useWindow(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'phone: lists mock posts and opens one inside the tab',
    withFixtures((tester) async {
      useWindow(tester, const Size(402, 874));
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      final firstTitle = find.textContaining('[mock]').first;
      expect(firstTitle, findsOneWidget);
      final title = (tester.widget<Text>(firstTitle)).data!;

      await tester.tap(firstTitle);
      await tester.pumpAndSettle();

      expect(find.text('Post'), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      // Pushed inside the posts tab, so the tab bar stays.
      expect(find.byType(NavigationBar), findsOneWidget);
    }),
  );

  testWidgets(
    'tablet: the shell uses a navigation rail',
    withFixtures((tester) async {
      useWindow(tester, const Size(1180, 820));
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.textContaining('[mock]'), findsWidgets);
    }),
  );
}
