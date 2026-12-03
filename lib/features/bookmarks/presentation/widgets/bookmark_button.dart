import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../domain/entities/bookmark.dart';
import '../providers/bookmarks_providers.dart';

class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isSaved = ref.watch(isBookmarkedProvider(article.id));

    ref.listen<Failure?>(
      bookmarkToggleProvider.select((s) => s.lastFailure),
      (_, failure) {
        if (failure == null) return;
        ref.read(bookmarkToggleProvider.notifier).consumeFailure();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.displayMessage(l10n))));
      },
    );

    return IconButton(
      tooltip: isSaved ? l10n.bookmarkRemove : l10n.bookmarkSave,
      isSelected: isSaved,
      icon: const Icon(Icons.bookmark_border),
      selectedIcon: const Icon(Icons.bookmark),
      onPressed: () async {
        if (ref.read(currentUserProvider) == null) {
          _promptSignIn(context);
          return;
        }
        await ref.read(bookmarkToggleProvider.notifier).toggle(
              Bookmark(
                articleId: article.id,
                title: article.title,
                categoryId: article.categoryId,
              ),
              currentlySaved: isSaved,
            );
      },
    );
  }

  void _promptSignIn(BuildContext context) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.bookmarkSignInPrompt),
          action: SnackBarAction(
            label: l10n.signIn,
            onPressed: () => context.push(Routes.login),
          ),
        ),
      );
  }
}
