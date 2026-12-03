import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/datasources/quiz_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/today/data/datasources/today_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/today/data/repositories/today_repository_impl.dart';
import 'package:pocket_encyclopedia/features/today/domain/entities/daily_pick.dart';

import '../../helpers/fixtures.dart';

void main() {
  late FakeFirebaseFirestore db;
  late TodayRepositoryImpl repo;

  setUp(() async {
    db = await seededFirestore();
    await db.collection('quizzes').doc('q1').set({
      'title': 'Quiz one',
      'status': 'published',
      'order': 1,
      'questions': [
        {'prompt': 'P1', 'options': ['a', 'b'], 'correctIndex': 0},
        {'prompt': 'P2', 'options': ['a', 'b'], 'correctIndex': 1},
      ],
    });
    repo = TodayRepositoryImpl(
      TodayRemoteDataSource(db),
      EncyclopediaRemoteDataSource(db),
      QuizRemoteDataSource(db),
    );
  });

  Future<DailyPick> pick(DateTime day) async =>
      (await repo.getDailyPick(day)).getOrElse(() => throw 'left');

  test('date helpers use the local calendar date', () {
    expect(dateKey(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
    expect(dayNumber(DateTime(2026, 3, 8, 0, 1)) - dayNumber(DateTime(2026, 3, 7, 23, 59)), 1);
  });

  test('rotation is stable within a day and changes the next day', () async {
    final morning = await pick(DateTime(2026, 12, 3, 7));
    final evening = await pick(DateTime(2026, 12, 3, 22));
    final tomorrow = await pick(DateTime(2026, 12, 4, 7));
    expect(morning.article.id, evening.article.id);
    expect(morning.question?.question.prompt, evening.question?.question.prompt);
    expect(tomorrow.article.id, isNot(morning.article.id));
    expect(morning.dateKey, '2026-12-03');
  });

  test('rotation never picks a draft', () async {
    for (var d = 1; d <= 10; d++) {
      expect((await pick(DateTime(2026, 1, d))).article.id, isNot('draft-one'));
    }
  });

  test("an editor's schedule wins, with its hook and question", () async {
    await db.collection('daily').doc('2026-12-03').set({
      'articleId': 'lava-lamp',
      'hook': 'Custom hook',
      'quizId': 'q1',
      'questionIndex': 1,
    });
    final p = await pick(DateTime(2026, 12, 3, 9));
    expect(p.article.id, 'lava-lamp');
    expect(p.hook, 'Custom hook');
    expect(p.question?.question.prompt, 'P2');
    expect(p.question?.quizTitle, 'Quiz one');
  });

  test('a scheduled draft falls back to rotation and to an automatic hook', () async {
    await db.collection('daily').doc('2026-12-03').set({
      'articleId': 'draft-one',
      'hook': 'Should not be used',
    });
    final p = await pick(DateTime(2026, 12, 3));
    expect(p.article.id, isNot('draft-one'));
    expect(p.hook, 'Fact: 42'); // first key fact
  });

  test('no quizzes → no question, but the pick still works', () async {
    await db.collection('quizzes').doc('q1').delete();
    final p = await pick(DateTime(2026, 12, 3));
    expect(p.question, isNull);
  });
}
