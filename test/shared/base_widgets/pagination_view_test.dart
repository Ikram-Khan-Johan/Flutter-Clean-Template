import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/base_widgets/pagination/pagination_view.dart';

void main() {
  late int loadMoreCalls;
  late int refreshCalls;

  setUp(() {
    loadMoreCalls = 0;
    refreshCalls = 0;
  });

  BasePaginationState<int, int> failedState({required bool hasMore}) =>
      BasePaginationState<int, int>(
        params: 0,
        items: List.generate(30, (i) => i),
        page: 4,
        hasMore: hasMore,
        status: const BaseStatus.failure(ResponseError.noInternetConnection()),
      );

  Future<void> pump(WidgetTester tester, BasePaginationState<int, int> state) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PaginationView<int, int>(
              state: state,
              onLoadMore: () => loadMoreCalls++,
              onRefresh: () async => refreshCalls++,
              emptyTitle: 'empty',
              emptyDescription: 'empty',
              itemBuilder: (_, i) =>
                  SizedBox(height: 80, child: Text('item $i')),
            ),
          ),
        ),
      );

  Future<void> scrollToEnd(WidgetTester tester) async {
    await tester.dragUntilVisible(
      find.text('Retry'),
      find.byType(CustomScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a failed next page keeps the items and shows why, with retry', (
    tester,
  ) async {
    await pump(tester, failedState(hasMore: true));
    await scrollToEnd(tester);

    expect(find.text('item 29'), findsOneWidget); // loaded pages kept
    expect(find.text('No internet connection.'), findsOneWidget);
    // Scrolling to the failed footer must not re-fire the failing request.
    expect(loadMoreCalls, 0);

    await tester.tap(find.text('Retry'));
    expect(loadMoreCalls, 1);
    expect(refreshCalls, 0);
  });

  testWidgets('past the last page, retry refreshes', (tester) async {
    await pump(tester, failedState(hasMore: false));
    await scrollToEnd(tester);

    await tester.tap(find.text('Retry'));
    expect(refreshCalls, 1);
    expect(loadMoreCalls, 0);
  });
}
