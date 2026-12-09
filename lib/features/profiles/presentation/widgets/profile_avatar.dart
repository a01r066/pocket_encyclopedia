import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/reader_profile.dart';

/// Pictures readers choose from: original icon + colour pairs, no photos.
const profileAvatars = <(IconData, Color)>[
  (Icons.rocket_launch, Color(0xFF3F51B5)),
  (Icons.pets, Color(0xFFB5532E)),
  (Icons.eco, Color(0xFF2E7D32)),
  (Icons.auto_awesome, Color(0xFF8E24AA)),
  (Icons.sailing, Color(0xFF00838F)),
  (Icons.emoji_nature, Color(0xFFC77C02)),
  (Icons.science, Color(0xFF5B4FA8)),
  (Icons.landscape, Color(0xFF6D4C41)),
];

(IconData, Color) avatarFor(int index) =>
    profileAvatars[index % profileAvatars.length];

/// The name to show; the unnamed first profile is "Reader".
String profileName(BuildContext context, ReaderProfile p) =>
    p.name.isEmpty ? context.l10n.profileDefaultName : p.name;

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.avatar, this.radius = 20});

  final int avatar;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = avatarFor(avatar);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Icon(icon, color: Colors.white, size: radius * 1.1),
    );
  }
}
