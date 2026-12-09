import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/auth/staff.dart';
import '../../../core/widgets/common.dart';
import '../data/users_repository.dart';
import '../domain/staff_user.dart';

/// Accounts and staff roles (admins only). Readers' accounts are listed so
/// an admin can find a colleague who signed up; their data isn't shown.
class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final _users = <StaffUser>[];
  String? _next;
  bool _loading = false;
  bool _done = false;
  Object? _error;
  String _filter = '';
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _users.clear();
      _next = null;
      _done = false;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (users, next) = await ref.read(usersRepositoryProvider).list(pageToken: _next);
      setState(() {
        _users.addAll(users);
        _next = next;
        _done = next == null;
      });
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setRole(StaffUser u, StaffRole? role) async {
    if (role == StaffRole.admin &&
        !await confirm(
          context,
          title: 'Make ${u.email ?? u.uid} an admin?',
          message: 'Admins can publish, delete content, remove packages and change everyone\'s roles.',
          action: 'Make admin',
          destructive: false,
        )) {
      return;
    }
    setState(() => _busy.add(u.uid));
    try {
      await ref.read(usersRepositoryProvider).setRole(u.uid, role);
      setState(() {
        final i = _users.indexWhere((x) => x.uid == u.uid);
        if (i >= 0) _users[i] = u.withRole(role);
      });
      if (mounted) {
        showDone(
          context,
          '${u.email ?? u.uid}: ${role?.label ?? 'no staff role'}. '
          'It applies after they press "Check again" or sign in again.',
        );
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(u.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentStaffProvider);
    final shown = [
      for (final u in _users)
        if (_filter.isEmpty || '${u.email} ${u.displayName}'.toLowerCase().contains(_filter.toLowerCase())) u,
    ];
    return PageFrame(
      title: 'Users',
      subtitle: 'Give colleagues a role after they create an account (in the app or with Google sign-in here).',
      actions: [
        SizedBox(
          width: 260,
          child: TextField(
            onChanged: (v) => setState(() => _filter = v.trim()),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Filter by email or name'),
          ),
        ),
        IconButton(tooltip: 'Refresh', onPressed: () => _load(reset: true), icon: const Icon(Icons.refresh)),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                errorMessage(_error!),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (shown.isNotEmpty)
            ListCard(
              children: [
                for (final u in shown)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AdminColors.primarySoft,
                      foregroundColor: AdminColors.primary,
                      child: Text((u.email ?? u.uid).substring(0, 1).toUpperCase()),
                    ),
                    title: Text(u.email ?? u.uid),
                    subtitle: Text(
                      [
                        if ((u.displayName ?? '').isNotEmpty) u.displayName!,
                        'joined ${formatDate(u.createdAt)}',
                        'last sign-in ${formatDate(u.lastSignInAt)}',
                        if (u.bookmarks != null) '${u.bookmarks} bookmark${u.bookmarks == 1 ? '' : 's'}',
                        if (u.disabled) 'disabled',
                      ].join(' · '),
                    ),
                    trailing: SizedBox(
                      width: 170,
                      child: u.uid == me.uid
                          ? Text('${u.role?.label ?? ''} (you)', textAlign: TextAlign.end)
                          : DropdownButtonFormField<StaffRole?>(
                              isExpanded: true,
                              initialValue: u.role,
                              decoration: const InputDecoration(labelText: 'Role'),
                              items: [
                                const DropdownMenuItem(value: null, child: Text('Reader')),
                                for (final r in StaffRole.values) DropdownMenuItem(value: r, child: Text(r.label)),
                              ],
                              onChanged: _busy.contains(u.uid) ? null : (r) => _setRole(u, r),
                            ),
                    ),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: _loading
                  ? const CircularProgressIndicator()
                  : _done
                  ? Text('${_users.length} account${_users.length == 1 ? '' : 's'}')
                  : OutlinedButton(onPressed: _load, child: const Text('Load more')),
            ),
          ),
        ],
      ),
    );
  }
}
