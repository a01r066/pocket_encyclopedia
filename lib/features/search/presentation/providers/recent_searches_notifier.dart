import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/storage/prefs_service.dart';

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier(this._prefs) : super(_prefs.recentSearches);

  final PrefsService _prefs;

  Future<void> add(String query) async {
    await _prefs.addRecentSearch(query);
    if (mounted) state = _prefs.recentSearches;
  }

  Future<void> clear() async {
    await _prefs.clearRecentSearches();
    if (mounted) state = const [];
  }

  /// Called by session cleanup after prefs were wiped.
  void reload() => state = _prefs.recentSearches;
}
