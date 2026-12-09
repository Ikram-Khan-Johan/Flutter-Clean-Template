import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_clean_template/core/network/models/pagination.dart';

/// Shared plumbing for the mock data sources that back the `development`
/// flavor.
///
/// Fixtures live under `assets/mock/<feature>/` and mirror the real backend
/// payload, so a mock data source can decode them with the same `fromJson`
/// factories the remote data source uses.
class MockDataHelper {
  const MockDataHelper._();

  /// Decode the JSON object stored at [assetPath].
  static Future<Map<String, dynamic>> loadJsonObject(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return json.decode(raw) as Map<String, dynamic>;
  }

  /// Decode the JSON array stored at [assetPath] — for endpoints whose
  /// payload is a bare list.
  static Future<List<Map<String, dynamic>>> loadJsonList(
    String assetPath,
  ) async {
    final raw = await rootBundle.loadString(assetPath);
    return (json.decode(raw) as List).cast<Map<String, dynamic>>();
  }

  /// A short pause so loading states are visible against mock data.
  static Future<void> simulateLatency([
    Duration duration = const Duration(milliseconds: 400),
  ]) => Future<void>.delayed(duration);

  /// The [page]th slice of [items], or an empty list once [items] runs out.
  static List<T> paginate<T>(
    List<T> items, {
    required int page,
    required int perPage,
  }) {
    final start = (page - 1) * perPage;
    if (start >= items.length) return [];
    final end = start + perPage;
    return items.sublist(start, end > items.length ? items.length : end);
  }

  /// The `meta` envelope the paginated list endpoints return.
  static Meta meta({
    required int total,
    required int page,
    required int perPage,
  }) => Meta(
    currentPage: page,
    perPage: perPage,
    total: total,
    lastPage: (total / perPage).ceil(),
    from: total == 0 ? null : (page - 1) * perPage + 1,
    to: total == 0 ? null : ((page - 1) * perPage + perPage).clamp(0, total),
  );
}
