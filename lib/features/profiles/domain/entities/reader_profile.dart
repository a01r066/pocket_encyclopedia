import 'package:flutter/foundation.dart';

import '../../../encyclopedia/domain/entities/reading_level.dart';

/// One reader on this device: a child (or grown-up) with their own name,
/// picture and reading level.
@immutable
class ReaderProfile {
  const ReaderProfile({
    required this.id,
    this.name = '',
    this.avatar = 0,
    this.level = ReadingLevel.standard,
  });

  final String id;

  /// Empty for the first profile until someone names it; shown as "Reader".
  final String name;

  /// Index into the avatar set (see ProfileAvatar); out-of-range wraps.
  final int avatar;

  final ReadingLevel level;

  ReaderProfile copyWith({String? name, int? avatar, ReadingLevel? level}) =>
      ReaderProfile(
        id: id,
        name: name ?? this.name,
        avatar: avatar ?? this.avatar,
        level: level ?? this.level,
      );

  Map<String, Object> toJson() =>
      {'id': id, 'name': name, 'avatar': avatar, 'level': level.wire};

  /// Null when [json] isn't a usable profile.
  static ReaderProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final name = json['name'];
    final avatar = json['avatar'];
    return ReaderProfile(
      id: id,
      name: name is String ? name : '',
      avatar: avatar is int ? avatar : 0,
      level: ReadingLevel.fromWire(json['level'] as String?),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReaderProfile &&
      other.id == id &&
      other.name == name &&
      other.avatar == avatar &&
      other.level == level;

  @override
  int get hashCode => Object.hash(id, name, avatar, level);
}
