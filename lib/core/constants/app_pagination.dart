/// Paging defaults shared by every paginated list
/// (`BasePaginationCubit` + `PaginationView`).
abstract final class AppPagination {
  /// Items requested per page.
  static const int perPage = 10;

  /// Distance from the bottom, in logical pixels, at which the next page
  /// starts loading. Never scaled: it is compared with the raw scroll extent.
  static const double loadMoreThreshold = 200;
}
