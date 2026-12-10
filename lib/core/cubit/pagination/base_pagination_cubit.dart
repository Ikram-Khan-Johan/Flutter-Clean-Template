import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/core/state_status/base_status.dart';

/// Page/per-page pagination shared by every paginated list in the app.
///
/// A feature subclasses it, fixes [T] to its entity and [P] to its request
/// entity, and implements [fetchPage] with the one use case call it needs —
/// the accumulate/append/stop/refresh bookkeeping lives here.
///
/// The backend paginates by `page`/`per_page`, so this cubit does too; there
/// is no offset arithmetic to get wrong. Pagination stops as soon as a page
/// comes back shorter than [BasePaginationState.perPage], which is the last
/// page by definition.
abstract class BasePaginationCubit<T, P>
    extends Cubit<BasePaginationState<T, P>> {
  BasePaginationCubit(this.initialParams, {int perPage = 10})
    : super(BasePaginationState<T, P>(params: initialParams, perPage: perPage));

  /// The params a [reset] returns to.
  final P initialParams;

  /// The params the next [fetchPage] should honour.
  P get params => state.params;

  /// Guards against overlapping requests — a scroll listener and a
  /// pull-to-refresh can both fire within the same frame.
  bool _isRequestActive = false;

  /// Generation counter that lets it discard responses for outdated params.
  int _generation = 0;

  /// Loads one page. Implementations must respect [page] and [perPage] and
  /// may read [params] for the current filters.
  Future<List<T>> fetchPage({required int page, required int perPage});

  /// Loads the next page and appends it. No-op once the last page has been
  /// reached or while another request is in flight.
  Future<void> fetch() => _load(isRefresh: false);

  /// Reloads from page 1, replacing the list with the result.
  Future<void> refresh() => _load(isRefresh: true);

  /// Swaps the request params (a new search term, sort or filter) and, unless
  /// [refresh] is false, reloads from page 1 with them.
  void setParams(P params, {bool refresh = true}) {
    emit(state.copyWith(params: params));
    if (refresh) this.refresh();
  }

  /// [setParams] for the common case of changing one field of the current
  /// params: `patchParams((p) => p.copyWith(query: 'rice'))`.
  void patchParams(P Function(P current) updater, {bool refresh = true}) {
    setParams(updater(state.params), refresh: refresh);
  }

  /// Drops every loaded page and returns to [initialParams].
  void reset() {
    emit(
      BasePaginationState<T, P>(params: initialParams, perPage: state.perPage),
    );
  }

  Future<void> _load({required bool isRefresh}) async {
    if (!isRefresh && _isRequestActive) return;
    if (!isRefresh && (state.isLoadingMore || !state.hasMore)) return;

    _isRequestActive = true;
    final generation = ++_generation;

    final page = isRefresh ? 1 : state.page;
    final perPage = state.perPage;

    // A refresh keeps the current items on screen and moves the list status;
    // appending leaves the status alone and spins the footer instead.
    emit(
      state.copyWith(
        status: isRefresh ? const BaseStatus.loading() : state.status,
        isLoadingMore: !isRefresh,
      ),
    );

    try {
      final result = await fetchPage(page: page, perPage: perPage);
      if (generation != _generation) return;

      emit(
        state.copyWith(
          items: isRefresh ? result : [...state.items, ...result],
          page: page + 1,
          hasMore: result.length >= perPage,
          isLoadingMore: false,
          status: const BaseStatus.success(),
        ),
      );
    } catch (e, s) {
      if (generation != _generation) return;
      // The already-loaded pages stay put: a failed page 3 must not blank the
      // two pages the user is looking at.
      emit(
        state.copyWith(
          status: BaseStatus.failure(ResponseError.from(e, s)),
          isLoadingMore: false,
        ),
      );
    } finally {
      if (generation == _generation) {
        _isRequestActive = false;
      }
    }
  }

  @override
  void emit(BasePaginationState<T, P> state) {
    if (isClosed) return;
    super.emit(state);
  }
}
