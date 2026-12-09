import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';

part 'base_pagination_state.freezed.dart';

/// State every paginated list shares: the accumulated [items], where the
/// cursor currently sits, and the request [params] those items were fetched
/// with.
///
/// [T] is the item type, [P] the feature's request/filter object (the thing a
/// screen changes when the user searches, sorts or filters).
///
/// [status] describes the *list as a whole* — the first load and any refresh.
/// Appending the next page is tracked separately by [isLoadingMore] so the
/// UI can keep the current items on screen while the footer spins.
@freezed
sealed class BasePaginationState<T, P> with _$BasePaginationState<T, P> {
  const BasePaginationState._();

  const factory BasePaginationState({
    required P params,
    @Default([]) List<T> items,
    @Default(1) int page,
    @Default(10) int perPage,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
    @Default(BaseStatus.initial()) BaseStatus status,
  }) = _BasePaginationState;

  /// True while the *first* page is loading, i.e. there is nothing to show
  /// yet — the case where a screen paints a full-page spinner rather than a
  /// footer one.
  bool get isInitialLoading => status.isLoading && items.isEmpty;

  /// True when a completed load produced nothing at all.
  bool get isEmpty => status.isSuccess && items.isEmpty;
}
