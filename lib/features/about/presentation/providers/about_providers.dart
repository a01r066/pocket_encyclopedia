import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../data/datasources/content_sources_remote_datasource.dart';
import '../../data/repositories/content_sources_repository_impl.dart';
import '../../domain/entities/content_source.dart';
import '../../domain/repositories/content_sources_repository.dart';

final contentSourcesDataSourceProvider = Provider(
  (ref) => ContentSourcesRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

final contentSourcesRepositoryProvider = Provider<ContentSourcesRepository>(
  (ref) =>
      ContentSourcesRepositoryImpl(ref.watch(contentSourcesDataSourceProvider)),
);

final contentSourcesProvider = FutureProvider.autoDispose<List<ContentSource>>(
  (ref) async =>
      (await ref.watch(contentSourcesRepositoryProvider).getContentSources())
          .getOrThrow(),
);
