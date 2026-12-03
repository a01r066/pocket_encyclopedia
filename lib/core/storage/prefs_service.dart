import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin typed wrapper over [SharedPreferencesWithCache]. Every key is listed
/// here so nothing is written without being cleaned up deliberately.
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const _recentSearchesKey = 'recent_searches';
  static const _readingLevelKey = 'reading_level';
  static const _todayHiddenKey = 'today_hidden';
  static const _todayDisabledKey = 'today_disabled';
  static const _lastReadKey = 'last_read';
  static const _maxRecentSearches = 8;

  static const allKeys = {
    _recentSearchesKey,
    _readingLevelKey,
    _todayHiddenKey,
    _todayDisabledKey,
    _lastReadKey,
  };

  /// Keys tied to the signed-in user, wiped by session cleanup on sign-out.
  /// Reading level, Today layout and last-read are device settings and stay.
  static const perUserKeys = {_recentSearchesKey};

  static Future<PrefsService> create() async => PrefsService(
        await SharedPreferencesWithCache.create(
          cacheOptions:
              const SharedPreferencesWithCacheOptions(allowList: allKeys),
        ),
      );

  // Recent searches ----------------------------------------------------------

  List<String> get recentSearches =>
      _prefs.getStringList(_recentSearchesKey) ?? const [];

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      ...recentSearches.where((q) => q.toLowerCase() != trimmed.toLowerCase()),
    ].take(_maxRecentSearches).toList();
    await _prefs.setStringList(_recentSearchesKey, next);
  }

  Future<void> clearRecentSearches() => _prefs.remove(_recentSearchesKey);

  // Reading level ------------------------------------------------------------

  String? get readingLevel => _prefs.getString(_readingLevelKey);

  Future<void> setReadingLevel(String wire) =>
      _prefs.setString(_readingLevelKey, wire);

  // Today layout -------------------------------------------------------------

  /// Card wire value → local date key ("yyyy-MM-dd") it was hidden for.
  Map<String, String> get todayHidden =>
      _decodeMap(_prefs.getString(_todayHiddenKey));

  Future<void> setTodayHidden(Map<String, String> value) =>
      _prefs.setString(_todayHiddenKey, jsonEncode(value));

  Set<String> get todayDisabled =>
      (_prefs.getStringList(_todayDisabledKey) ?? const []).toSet();

  Future<void> setTodayDisabled(Set<String> value) =>
      _prefs.setStringList(_todayDisabledKey, value.toList()..sort());

  // Last read ----------------------------------------------------------------

  /// `{id, title, categoryId}` of the last article opened on this device.
  Map<String, String> get lastRead => _decodeMap(_prefs.getString(_lastReadKey));

  Future<void> setLastRead(Map<String, String> value) =>
      _prefs.setString(_lastReadKey, jsonEncode(value));

  // Session ------------------------------------------------------------------

  Future<void> clearPerUserData() async {
    for (final key in perUserKeys) {
      await _prefs.remove(key);
    }
  }

  static Map<String, String> _decodeMap(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final e in decoded.entries)
          if (e.value is String) e.key.toString(): e.value as String,
      };
    } on FormatException {
      return const {};
    }
  }
}
