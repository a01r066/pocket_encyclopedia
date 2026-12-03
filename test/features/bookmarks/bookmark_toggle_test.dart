import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/bookmarks/domain/entities/bookmark.dart';
import 'package:pocket_encyclopedia/features/bookmarks/domain/repositories/bookmarks_repository.dart';
import 'package:pocket_encyclopedia/features/bookmarks/presentation/providers/bookmarks_providers.dart';

class _MockRepo extends Mock implements BookmarksRepository {}

const _bm = Bookmark(articleId: 'volcano', title: 'Volcanoes', categoryId: 'earth');

void main() {
  setUpAll(() => registerFallbackValue(_bm));

  late _MockRepo repo;
  late StreamController<List<Bookmark>> saved;

  ProviderContainer makeContainer({AppUser? user = const AppUser(uid: 'u1')}) {
    final c = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        bookmarksRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(user),
      ],
    );
    c.listen(bookmarksProvider, (_, _) {}); // keep the stream alive
    return c;
  }

  setUp(() {
    repo = _MockRepo();
    saved = StreamController<List<Bookmark>>.broadcast();
    when(() => repo.watchBookmarks(any())).thenAnswer((_) => saved.stream);
  });

  tearDown(() => saved.close());

  test('optimistic add shows saved before the write completes', () async {
    final write = Completer<Either<Failure, Unit>>();
    when(() => repo.add(any(), any())).thenAnswer((_) => write.future);
    final c = makeContainer();

    final pending =
        c.read(bookmarkToggleProvider.notifier).toggle(_bm, currentlySaved: false);
    expect(c.read(isBookmarkedProvider('volcano')), isTrue);

    saved.add([_bm]); // Firestore's local snapshot
    write.complete(const Right(unit));
    await pending;
    await Future<void>.delayed(Duration.zero);

    expect(c.read(isBookmarkedProvider('volcano')), isTrue);
    expect(c.read(bookmarkToggleProvider).pending, isEmpty);
    verify(() => repo.add('u1', _bm)).called(1);
  });

  test('failed add rolls back and exposes the failure once', () async {
    when(() => repo.add(any(), any()))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    final c = makeContainer();

    await c.read(bookmarkToggleProvider.notifier).toggle(_bm, currentlySaved: false);

    expect(c.read(isBookmarkedProvider('volcano')), isFalse);
    final notifier = c.read(bookmarkToggleProvider.notifier);
    expect(notifier.consumeFailure(), isA<NetworkFailure>());
    expect(notifier.consumeFailure(), isNull);
  });

  test('guests cannot toggle and never hit the repository', () async {
    final c = makeContainer(user: null);
    final ok = await c
        .read(bookmarkToggleProvider.notifier)
        .toggle(_bm, currentlySaved: false);
    expect(ok, isFalse);
    expect(c.read(bookmarksProvider).value, isEmpty);
    verifyNever(() => repo.watchBookmarks(any()));
    verifyNever(() => repo.add(any(), any()));
  });
}
