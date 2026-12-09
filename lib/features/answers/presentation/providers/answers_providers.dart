import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../search/presentation/providers/search_providers.dart';
import '../../data/answers_remote_datasource.dart';
import '../../domain/answer.dart';

final answersDataSourceProvider = Provider(
  (ref) => AnswersRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

/// The answer card for what's typed in Search, or null. Never fails: if
/// answers can't load, Search simply shows articles.
final searchAnswerProvider = FutureProvider.autoDispose<Answer?>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.terms.length < 2 && !query.looksLikeQuestion) return null;
  await Future<void>.delayed(searchDebounce);
  if (!ref.mounted) return null;
  try {
    final candidates = await ref.watch(answersDataSourceProvider).candidates(query.terms);
    return Answer.bestFor(query, candidates);
  } catch (_) {
    return null;
  }
});
