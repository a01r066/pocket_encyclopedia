import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../data/datasources/encyclopedia_remote_datasource.dart';
import '../../data/repositories/encyclopedia_repository_impl.dart';
import '../../domain/entities/article.dart';

/// Side-by-side reading: the other language under each paragraph. A device
/// setting (Aa sheet), for families learning English or Vietnamese.
class BilingualNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(prefsProvider).bilingual;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(prefsProvider).setBilingual(value);
  }
}

final bilingualProvider = NotifierProvider<BilingualNotifier, bool>(BilingualNotifier.new);

/// The language shown second: English under Vietnamese, Vietnamese under
/// English.
final secondLanguageProvider = Provider<String>(
  (ref) => ref.watch(contentLanguageProvider) == 'vi' ? 'en' : 'vi',
);

/// The article in the second language, or null when side-by-side reading is
/// off or it can't load (the article then reads as usual).
final secondLanguageArticleProvider =
    FutureProvider.autoDispose.family<Article?, String>((ref, id) async {
  if (!ref.watch(bilingualProvider)) return null;
  final repo = EncyclopediaRepositoryImpl(
    EncyclopediaRemoteDataSource(
      ref.watch(firestoreProvider),
      language: ref.watch(secondLanguageProvider),
    ),
    offline: ref.watch(offlineArticleSourceProvider),
  );
  return (await repo.getArticle(id)).fold((_) => null, (a) => a);
});

/// [second] when it is a real translation of [first] (not the same text).
String? translationOf(String first, String? second) {
  final s = second?.trim() ?? '';
  return s.isEmpty || s == first.trim() ? null : s;
}
