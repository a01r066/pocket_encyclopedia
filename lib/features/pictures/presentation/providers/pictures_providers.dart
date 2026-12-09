import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';

/// Labels needed for a picture to be worth exploring.
const minPictureLabels = 2;

/// Whether [article]'s picture can be explored (and played when it has an
/// image; labels on a placeholder have nothing to find).
bool hasExplorablePicture(Article article) =>
    (article.hero?.labels.length ?? 0) >= minPictureLabels;

bool canPlayFindIt(Article article) =>
    hasExplorablePicture(article) && (article.hero?.imageUrl?.isNotEmpty ?? false);

/// Published articles with a labelled picture, pictures with images first.
final pictureArticlesProvider = FutureProvider.autoDispose<List<Article>>((ref) async {
  final all = (await ref.watch(encyclopediaRepositoryProvider).getPublishedArticles()).getOrThrow();
  ref.cacheFor(const Duration(minutes: 10));
  final explorable = all.where(hasExplorablePicture).toList();
  explorable.sort((a, b) {
    final byImage = (canPlayFindIt(b) ? 1 : 0) - (canPlayFindIt(a) ? 1 : 0);
    return byImage != 0 ? byImage : a.title.compareTo(b.title);
  });
  return explorable;
});
