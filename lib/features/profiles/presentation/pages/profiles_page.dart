import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/reading_level.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../../domain/entities/reader_profile.dart';
import '../providers/profiles_providers.dart';
import '../widgets/profile_avatar.dart';

/// Add, rename and remove readers. Reached through the parental gate.
class ProfilesPage extends ConsumerWidget {
  const ProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(profilesProvider);
    final premium = ref.watch(isPremiumProvider);
    final locked = !premium && state.profiles.length >= ProfilesNotifier.freeProfiles;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profilesTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              l10n.profilesIntro(ProfilesNotifier.maxProfiles),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          for (final p in state.profiles)
            ListTile(
              leading: ProfileAvatar(avatar: p.avatar),
              title: Text(profileName(context, p)),
              subtitle: Text(p.level == ReadingLevel.junior
                  ? l10n.readingLevelJunior
                  : l10n.readingLevelStandard),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.profileEdit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _edit(context, ref, p),
                  ),
                  if (state.profiles.length > 1)
                    IconButton(
                      tooltip: l10n.profileRemove,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _remove(context, ref, p),
                    ),
                ],
              ),
              onTap: () => _edit(context, ref, p),
            ),
          if (!state.isFull)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: OutlinedButton.icon(
                onPressed: () => locked
                    ? openPremium(context, reason: PremiumReason.profiles, gated: true)
                    : _add(context, ref),
                icon: const Icon(Icons.person_add_alt_1),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.profileAdd),
                    if (locked) ...[const SizedBox(width: 8), const PremiumBadge()],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final used = {for (final p in ref.read(profilesProvider).profiles) p.avatar};
    final firstFree = List.generate(profileAvatars.length, (i) => i)
        .firstWhere((i) => !used.contains(i), orElse: () => 0);
    final draft = await showProfileEditor(
      context,
      ReaderProfile(id: '', avatar: firstFree, level: ReadingLevel.junior),
      isNew: true,
    );
    if (draft == null) return;
    await ref
        .read(profilesProvider.notifier)
        .add(name: draft.name, avatar: draft.avatar, level: draft.level);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, ReaderProfile p) async {
    final draft = await showProfileEditor(context, p, isNew: false);
    if (draft != null) await ref.read(profilesProvider.notifier).update(draft);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ReaderProfile p) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileRemoveTitle(profileName(context, p))),
        content: Text(l10n.profileRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.profileRemove),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(profilesProvider.notifier).remove(p.id);
      await ref.read(activityProvider.notifier).forget(p.id);
    }
  }
}

/// Name, picture and reading level. Returns the edited copy, or null.
Future<ReaderProfile?> showProfileEditor(
  BuildContext context,
  ReaderProfile profile, {
  required bool isNew,
}) =>
    showModalBottomSheet<ReaderProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ProfileEditorSheet(profile: profile, isNew: isNew),
    );

class ProfileEditorSheet extends StatefulWidget {
  const ProfileEditorSheet({super.key, required this.profile, required this.isNew});

  final ReaderProfile profile;
  final bool isNew;

  @override
  State<ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<ProfileEditorSheet> {
  late final _name = TextEditingController(text: widget.profile.name);
  late int _avatar = widget.profile.avatar;
  late ReadingLevel _level = widget.profile.level;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isNew ? l10n.profileAdd : l10n.profileEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: widget.isNew,
              maxLength: ProfilesNotifier.maxNameLength,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.profileNameLabel,
                hintText: l10n.profileNameHint,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.profilePicture, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < profileAvatars.length; i++)
                  Semantics(
                    button: true,
                    selected: i == _avatar,
                    label: l10n.profilePictureOption(i + 1),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _avatar = i),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == _avatar ? scheme.primary : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: ProfileAvatar(avatar: i, radius: 22),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.readingLevelLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<ReadingLevel>(
              segments: [
                ButtonSegment(value: ReadingLevel.junior, label: Text(l10n.readingLevelJunior)),
                ButtonSegment(
                    value: ReadingLevel.standard, label: Text(l10n.readingLevelStandard)),
              ],
              selected: {_level},
              onSelectionChanged: (s) => setState(() => _level = s.first),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(
                widget.profile.copyWith(name: _name.text, avatar: _avatar, level: _level),
              ),
              child: Text(l10n.profileSave),
            ),
          ],
        ),
      ),
    );
  }
}
