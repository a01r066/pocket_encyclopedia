import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../data/paths_remote_datasource.dart';
import '../../domain/learning_path.dart';

final pathsDataSourceProvider = Provider(
  (ref) => PathsRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

/// Published learning paths, in editor order.
final pathsProvider = FutureProvider.autoDispose<List<LearningPath>>((ref) async {
  try {
    final paths = await ref.watch(pathsDataSourceProvider).getPaths();
    ref.cacheFor(const Duration(minutes: 10));
    return paths;
  } catch (e, st) {
    throw mapToFailure(e, st);
  }
});

final pathProvider = FutureProvider.autoDispose.family<LearningPath, String>((ref, id) async {
  final paths = await ref.watch(pathsProvider.future);
  return paths.firstWhere((p) => p.id == id, orElse: () => throw const NotFoundFailure('path'));
});

/// The path's articles (titles and summaries), in step order.
final pathArticlesProvider =
    FutureProvider.autoDispose.family<List<Article>, String>((ref, id) async {
  final path = await ref.watch(pathProvider(id).future);
  final ids = [for (final s in path.steps) s.articleId];
  return (await ref.watch(encyclopediaRepositoryProvider).getArticlesByIds(ids)).getOrThrow();
});

/// The active reader's progress along [path].
PathProgress watchPathProgress(WidgetRef ref, LearningPath path) =>
    path.progressFor(ref.watch(readerActivityProvider.select((a) => a.finished)));

/// Whether the reader may follow [path] now.
bool canFollowPath(WidgetRef ref, LearningPath path) =>
    path.free || ref.watch(isPremiumProvider);
