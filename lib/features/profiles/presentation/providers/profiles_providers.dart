import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock/clock.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/domain/entities/reading_level.dart';
import '../../data/profiles_store.dart';
import '../../domain/entities/reader_profile.dart';

@immutable
class ProfilesState {
  const ProfilesState({required this.profiles, required this.activeId});

  /// Never empty.
  final List<ReaderProfile> profiles;
  final String activeId;

  ReaderProfile get active =>
      profiles.firstWhere((p) => p.id == activeId, orElse: () => profiles.first);

  bool get isFull => profiles.length >= ProfilesNotifier.maxProfiles;

  @override
  bool operator ==(Object other) =>
      other is ProfilesState &&
      other.activeId == activeId &&
      listEquals(other.profiles, profiles);

  @override
  int get hashCode => Object.hash(activeId, Object.hashAll(profiles));
}

final profilesStoreProvider =
    Provider<ProfilesStore>((ref) => ProfilesStore(ref.watch(prefsProvider)));

class ProfilesNotifier extends Notifier<ProfilesState> {
  /// A family plan covers this many readers on one device.
  static const maxProfiles = 5;

  /// Readers allowed without Premium.
  static const freeProfiles = 1;

  static const maxNameLength = 20;

  ProfilesStore get _store => ref.read(profilesStoreProvider);

  @override
  ProfilesState build() {
    final profiles = _store.load();
    final saved = _store.activeId;
    final activeId = profiles.any((p) => p.id == saved) ? saved! : profiles.first.id;
    return ProfilesState(profiles: profiles, activeId: activeId);
  }

  /// Adds a reader and makes them active. Returns null when full.
  Future<ReaderProfile?> add({
    required String name,
    required int avatar,
    required ReadingLevel level,
  }) async {
    if (state.isFull) return null;
    final now = ref.read(clockProvider)();
    var id = 'reader-${now.microsecondsSinceEpoch}';
    while (state.profiles.any((p) => p.id == id)) {
      id = '$id-1';
    }
    final profile = ReaderProfile(
      id: id,
      name: _clean(name),
      avatar: avatar,
      level: level,
    );
    await _set(ProfilesState(profiles: [...state.profiles, profile], activeId: id));
    return profile;
  }

  Future<void> update(ReaderProfile profile) async {
    if (!state.profiles.any((p) => p.id == profile.id)) return;
    final cleaned = profile.copyWith(name: _clean(profile.name));
    await _set(ProfilesState(
      profiles: [for (final p in state.profiles) p.id == profile.id ? cleaned : p],
      activeId: state.activeId,
    ));
  }

  /// Removes a reader; the last one can't be removed.
  Future<void> remove(String id) async {
    if (state.profiles.length <= 1) return;
    final rest = [for (final p in state.profiles) if (p.id != id) p];
    if (rest.length == state.profiles.length) return;
    await _set(ProfilesState(
      profiles: rest,
      activeId: state.activeId == id ? rest.first.id : state.activeId,
    ));
  }

  Future<void> switchTo(String id) async {
    if (id == state.activeId || !state.profiles.any((p) => p.id == id)) return;
    await _set(ProfilesState(profiles: state.profiles, activeId: id));
  }

  /// Changes the active reader's level (the switch at the top of articles).
  Future<void> setLevel(ReadingLevel level) async {
    final active = state.active;
    if (active.level == level) return;
    await update(active.copyWith(level: level));
  }

  Future<void> _set(ProfilesState next) async {
    state = next;
    await _store.save(next.profiles, next.activeId);
  }

  static String _clean(String name) {
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return trimmed.length <= maxNameLength
        ? trimmed
        : trimmed.substring(0, maxNameLength).trimRight();
  }
}

final profilesProvider =
    NotifierProvider<ProfilesNotifier, ProfilesState>(ProfilesNotifier.new);

final activeProfileProvider =
    Provider<ReaderProfile>((ref) => ref.watch(profilesProvider).active);
