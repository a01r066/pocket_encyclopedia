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
  static const _themeKey = 'appearance_theme';
  static const _textSizeKey = 'appearance_text_size';
  static const _dimImagesKey = 'appearance_dim_images';
  static const _profilesKey = 'profiles';
  static const _activeProfileKey = 'active_profile';
  static const _entitlementKey = 'premium_entitlement';
  static const _receiptKey = 'premium_receipt';
  static const _activityKey = 'reader_activity';
  static const _reminderKey = 'reminder_minutes';
  static const _bilingualKey = 'bilingual_reading';
  static const _uiLanguageKey = 'ui_language';
  static const _historyKey = 'reading_history';
  static const _maxRecentSearches = 8;

  static const allKeys = {
    _recentSearchesKey,
    _readingLevelKey,
    _todayHiddenKey,
    _todayDisabledKey,
    _lastReadKey,
    _themeKey,
    _textSizeKey,
    _dimImagesKey,
    _profilesKey,
    _activeProfileKey,
    _entitlementKey,
    _receiptKey,
    _activityKey,
    _reminderKey,
    _bilingualKey,
    _uiLanguageKey,
    _historyKey,
  };

  /// Keys tied to the signed-in user, wiped by session cleanup on sign-out.
  /// Reading level, Today layout, last-read, appearance, reader profiles,
  /// reading activity and the reminder are device settings and stay. So does a store purchase: it belongs to the
  /// device's App Store / Google Play account, not to the signed-in user.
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

  // Appearance ---------------------------------------------------------------

  /// `system` | `light` | `sepia` | `dark`.
  String? get theme => _prefs.getString(_themeKey);

  Future<void> setTheme(String wire) => _prefs.setString(_themeKey, wire);

  /// Article text size step, 0 (smallest) … 4 (largest).
  int? get textSize => _prefs.getInt(_textSizeKey);

  Future<void> setTextSize(int step) => _prefs.setInt(_textSizeKey, step);

  bool? get dimImages => _prefs.getBool(_dimImagesKey);

  Future<void> setDimImages(bool value) => _prefs.setBool(_dimImagesKey, value);

  // Reader profiles ----------------------------------------------------------

  /// JSON list of reader profiles on this device (see ProfilesStore).
  String? get profilesJson => _prefs.getString(_profilesKey);

  Future<void> setProfilesJson(String value) =>
      _prefs.setString(_profilesKey, value);

  String? get activeProfileId => _prefs.getString(_activeProfileKey);

  Future<void> setActiveProfileId(String id) =>
      _prefs.setString(_activeProfileKey, id);

  // Premium ------------------------------------------------------------------

  /// Last verified store entitlement on this device, as JSON.
  String? get entitlementJson => _prefs.getString(_entitlementKey);

  Future<void> setEntitlementJson(String? value) => value == null
      ? _prefs.remove(_entitlementKey)
      : _prefs.setString(_entitlementKey, value);

  /// The store receipt it was verified from, as JSON, so it can be
  /// re-checked when the period ends.
  String? get receiptJson => _prefs.getString(_receiptKey);

  Future<void> setReceiptJson(String? value) => value == null
      ? _prefs.remove(_receiptKey)
      : _prefs.setString(_receiptKey, value);

  // Reading activity ---------------------------------------------------------

  /// JSON: reader id → `{finished: [articleId], days: [yyyy-MM-dd]}`.
  String? get activityJson => _prefs.getString(_activityKey);

  Future<void> setActivityJson(String value) => _prefs.setString(_activityKey, value);

  /// Daily reminder time as minutes after midnight; null when off.
  int? get reminderMinutes => _prefs.getInt(_reminderKey);

  Future<void> setReminderMinutes(int? value) =>
      value == null ? _prefs.remove(_reminderKey) : _prefs.setInt(_reminderKey, value);

  // Bilingual reading --------------------------------------------------------

  /// Show the other content language under each paragraph.
  bool get bilingual => _prefs.getBool(_bilingualKey) ?? false;

  Future<void> setBilingual(bool value) => _prefs.setBool(_bilingualKey, value);

  // App language -------------------------------------------------------------

  /// 'en' or 'vi' chosen in Settings; null follows the device.
  String? get uiLanguage => _prefs.getString(_uiLanguageKey);

  Future<void> setUiLanguage(String? code) => code == null
      ? _prefs.remove(_uiLanguageKey)
      : _prefs.setString(_uiLanguageKey, code);

  // Reading history ----------------------------------------------------------

  /// This device's reading history as JSON (see HistoryEntry), newest first.
  String? get historyJson => _prefs.getString(_historyKey);

  Future<void> setHistoryJson(String? value) =>
      value == null ? _prefs.remove(_historyKey) : _prefs.setString(_historyKey, value);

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
