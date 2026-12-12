import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:flutter_clean_template/core/cubit/pagination/base_pagination_state.dart';
import 'package:flutter_clean_template/core/error/error_reporter.dart';

/// Logs one short line per state change and reports bloc errors.
///
/// ```text
/// PostListCubit → success, 25 items, page 3
/// PostDetailsCubit → PostDetailsState(status: loading(), post: null)
/// ```
///
/// Only the new state is printed (the old one is the line before it), and
/// it is summarised: a list state's full `toString` runs to thousands of
/// characters and buries everything else in the console.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger);

  final Logger _logger;

  /// Longest state description printed.
  static const maxStateChars = 160;

  static final _statusPrefix = RegExp(r'BaseStatus<[^>]*>\.');

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _logger.t('${bloc.runtimeType} → ${describeState(change.nextState)}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    ErrorReporter.report(error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }

  /// A one-line summary of [state]: counts instead of the items of a
  /// paginated list, and any other state's `toString` cut to
  /// [maxStateChars].
  @visibleForTesting
  static String describeState(Object? state) {
    if (state is BasePaginationState) {
      return [
        _status(state.status),
        '${state.items.length} items',
        'page ${state.page}',
        if (state.isLoadingMore) 'loading more',
        if (!state.hasMore) 'end',
      ].join(', ');
    }
    final text = _status(state);
    return text.length <= maxStateChars
        ? text
        : '${text.substring(0, maxStateChars)}…';
  }

  /// `BaseStatus<dynamic>.success()` → `success()`.
  static String _status(Object? value) =>
      value.toString().replaceAll(_statusPrefix, '');
}
