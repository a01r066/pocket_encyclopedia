import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/domain/entities/app_user.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/bookmarks/presentation/providers/bookmarks_providers.dart';
import '../features/search/presentation/providers/search_providers.dart';
import '../shared/providers/firebase_providers.dart';

/// Wipes per-user local state when a signed-in user signs out. Only the
/// authenticated → unauthenticated transition triggers it, so a guest's own
/// data is never touched. Read eagerly in bootstrap.dart.
///
/// When offline packs ship, delete downloaded per-user files here too.
final sessionCleanupProvider = Provider<void>((ref) {
  ref.listen<AppUser?>(currentUserProvider, (previous, next) {
    if (previous != null && next == null) {
      clearSessionData(ref);
    }
  });
});

Future<void> clearSessionData(Ref ref) async {
  ref.read(searchTextProvider.notifier).state = '';
  ref.invalidate(bookmarkToggleProvider);
  await ref.read(prefsProvider).clearPerUserData();
  ref.read(recentSearchesProvider.notifier).reload();
}
