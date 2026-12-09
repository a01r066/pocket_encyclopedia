import 'dart:convert';

import '../../../core/storage/prefs_service.dart';
import '../../encyclopedia/domain/entities/reading_level.dart';
import '../domain/entities/reader_profile.dart';

/// Reader profiles live on the device (like the reading level they replace),
/// so they work for guests and need no account.
class ProfilesStore {
  ProfilesStore(this._prefs);

  final PrefsService _prefs;

  /// The id given to the profile created on first launch.
  static const firstProfileId = 'reader-1';

  /// Saved profiles, or one default profile carrying over the reading level
  /// chosen before profiles existed.
  List<ReaderProfile> load() {
    final saved = _decode(_prefs.profilesJson);
    if (saved.isNotEmpty) return saved;
    return [
      ReaderProfile(
        id: firstProfileId,
        level: ReadingLevel.fromWire(_prefs.readingLevel),
      ),
    ];
  }

  String? get activeId => _prefs.activeProfileId;

  Future<void> save(List<ReaderProfile> profiles, String activeId) async {
    await _prefs.setProfilesJson(
      jsonEncode([for (final p in profiles) p.toJson()]),
    );
    await _prefs.setActiveProfileId(activeId);
    // Keep the old key in step, so a downgrade to v1.2 keeps the level.
    final active = profiles.firstWhere(
      (p) => p.id == activeId,
      orElse: () => profiles.first,
    );
    await _prefs.setReadingLevel(active.level.wire);
  }

  static List<ReaderProfile> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final seen = <String>{};
      return [
        for (final item in decoded)
          if (ReaderProfile.fromJson(item) case final p? when seen.add(p.id)) p,
      ];
    } on FormatException {
      return const [];
    }
  }
}
