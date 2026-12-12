import 'package:flutter/material.dart';
import 'package:flutter_clean_template/core/constants/constants.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/core/error/error_localization.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';
import 'package:flutter_clean_template/shared/widgets/empty_state_widget.dart';

/// Renders a [BasePaginationState]: first-load spinner, empty and error
/// states, pull-to-refresh, and the next page loading near the bottom.
///
/// [columns] > 1 lays the items out in rows of that many (landscape /
/// tablet). Each row is as tall as its tallest item, so tiles never overflow
/// whatever the text scale.
class PaginationView<T, P> extends StatelessWidget {
  const PaginationView({
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
    required this.emptyTitle,
    required this.emptyDescription,
    this.columns = 1,
    super.key,
  });

  final BasePaginationState<T, P> state;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final String emptyTitle;
  final String emptyDescription;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (state.isInitialLoading || state.status.initial) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    final failure = state.status.failureOrNull;
    if (failure != null && state.items.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.error_outline,
        title: context.l10n.somethingWentWrong,
        description: context.errorLocalization.responseError(failure),
        onRetry: onRefresh,
      );
    }

    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      child: state.isEmpty
          ? EmptyStateWidget(title: emptyTitle, description: emptyDescription)
          : NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(12),
                    sliver: columns == 1 ? _list() : _rows(),
                  ),
                  SliverToBoxAdapter(child: _footer(context)),
                ],
              ),
            ),
    );
  }

  Widget _list() => SliverList.builder(
    itemCount: state.items.length,
    itemBuilder: (context, index) => itemBuilder(context, state.items[index]),
  );

  Widget _rows() => SliverList.builder(
    itemCount: (state.items.length / columns).ceil(),
    itemBuilder: (context, row) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = row * columns; i < (row + 1) * columns; i++)
            Expanded(
              child: i < state.items.length
                  ? itemBuilder(context, state.items[i])
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    ),
  );

  Widget _footer(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    // A later page failed: the loaded pages stay, and the footer says why the
    // list stopped and offers the retry the scroll trigger no longer makes.
    final failure = state.status.failureOrNull;
    if (failure != null) {
      return EmptyStateWidget(
        icon: Icons.error_outline,
        title: context.l10n.somethingWentWrong,
        description: context.errorLocalization.responseError(failure),
        // Past the last page only a refresh can have failed, and loading
        // more would be a no-op.
        onRetry: state.hasMore ? onLoadMore : onRefresh,
        fillViewport: false,
      );
    }

    return const SizedBox(height: 24);
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    // Not after a failure: every scroll event would fire the failing request
    // again. The footer's retry button resumes paging instead.
    if (metrics.axis == Axis.vertical &&
        metrics.extentAfter < AppPagination.loadMoreThreshold &&
        state.hasMore &&
        !state.isLoadingMore &&
        !state.status.isFailure) {
      onLoadMore();
    }
    return false;
  }
}
