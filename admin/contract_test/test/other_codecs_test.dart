import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/features/answers/data/answer_codec.dart';
import 'package:pocket_admin/features/answers/domain/answer_draft.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/categories/data/category_codec.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/category.dart';
import 'package:pocket_admin/features/categories/domain/category_draft.dart';
import 'package:pocket_admin/features/field_guides/data/guide_codec.dart';
import 'package:pocket_admin/features/field_guides/domain/guide_draft.dart';
import 'package:pocket_admin/features/paths/data/path_codec.dart';
import 'package:pocket_admin/features/paths/domain/path_draft.dart';
import 'package:pocket_admin/features/quizzes/data/quiz_codec.dart';
import 'package:pocket_admin/features/quizzes/domain/quiz_draft.dart';
import 'package:pocket_admin/features/sources/data/source_codec.dart';
import 'package:pocket_admin/features/sources/domain/content_source_draft.dart';
import 'package:pocket_admin/features/today/data/daily_codec.dart';
import 'package:pocket_admin/features/today/domain/daily_entry.dart';
// The app's readers.
import 'package:pocket_encyclopedia/features/about/data/datasources/content_sources_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/answers/data/answers_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/answers/domain/answer.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/field_guides/data/field_guides_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/paths/data/paths_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/datasources/quiz_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';
import 'package:pocket_encyclopedia/features/today/data/datasources/today_remote_datasource.dart';

typedef T = LocalizedText;

void main() {
  late FakeFirebaseFirestore db;
  setUp(() => db = FakeFirebaseFirestore());

  test('categories', () async {
    const c = CategoryDraft(
      id: 'weather',
      title: T(en: 'Weather', vi: 'Thời tiết'),
      description: T(en: 'Sky and seasons'),
      icon: 'earth',
      accent: '#2f7fc1',
      order: 20,
    );
    expect(CategoryCodec.fromDoc('weather', CategoryCodec.toDoc(c)), c.copyWith(accent: '#2F7FC1'));
    await db.doc('categories/weather').set(CategoryCodec.toDoc(c));
    final vi = (await EncyclopediaRemoteDataSource(db, language: 'vi').getCategories()).single.toEntity();
    expect(vi.title, 'Thời tiết');
    expect(vi.description, 'Sky and seasons');
    expect(vi.parentId, isNull);
  });

  test('sub-subjects: the app reads the parent and lists the family', () async {
    const earth = CategoryDraft(id: 'earth', title: T(en: 'Planet Earth'), icon: 'earth', order: 2);
    const forces = CategoryDraft(id: 'earth-forces', title: T(en: 'Volcanoes'), icon: 'earth', order: 21, parentId: 'earth');
    expect(CategoryCodec.fromDoc('earth-forces', CategoryCodec.toDoc(forces)).parentId, 'earth');
    await db.doc('categories/earth').set(CategoryCodec.toDoc(earth));
    await db.doc('categories/earth-forces').set(CategoryCodec.toDoc(forces));
    final list = [
      for (final m in await EncyclopediaRemoteDataSource(db).getCategories()) m.toEntity(),
    ];
    expect(list.topLevel.map((c) => c.id), ['earth']);
    expect(list.familyOf('earth'), ['earth', 'earth-forces']);
    expect(list.rootOf('earth-forces'), 'earth');
  });

  test('quizzes: Vietnamese options only when all are translated', () async {
    const q = QuizDraft(
      id: 'weather-basics',
      title: T(en: 'Weather basics', vi: 'Thời tiết cơ bản'),
      status: ContentStatus.published,
      questions: [
        QuestionDraft(
          prompt: T(en: 'What makes a rainbow?', vi: 'Điều gì tạo ra cầu vồng?'),
          options: [T(en: 'Sunlight and rain', vi: 'Nắng và mưa'), T(en: 'Wind', vi: 'Gió')],
          explanation: T(en: 'Raindrops split light.'),
          articleId: 'rainbows',
        ),
        QuestionDraft(
          prompt: T(en: 'Clouds are made of?'),
          options: [T(en: 'Water', vi: 'Nước'), T(en: 'Smoke')],
          correctIndex: 0,
        ),
      ],
    );
    // A half-translated set of options is not stored (the editor warns).
    final saved = q.copyWith(questions: [
      q.questions[0],
      q.questions[1].copyWith(options: const [T(en: 'Water'), T(en: 'Smoke')]),
    ]);
    expect(QuizCodec.fromDoc(q.id, QuizCodec.toDoc(q)), saved);
    await db.doc('quizzes/weather-basics').set(QuizCodec.toDoc(q));
    final vi = (await QuizRemoteDataSource(db, language: 'vi').getQuiz('weather-basics')).toEntity();
    expect(vi.title, 'Thời tiết cơ bản');
    expect(vi.questions[0].options, ['Nắng và mưa', 'Gió']);
    expect(vi.questions[0].explanation, 'Raindrops split light.');
    expect(vi.questions[0].articleId, 'rainbows');
    expect(vi.questions[1].options, ['Water', 'Smoke']);
  });

  test('daily picks', () async {
    const e = DailyEntry(
      dateKey: '2026-12-24',
      articleId: 'rainbows',
      hook: T(en: 'Why is the sky blue?', vi: 'Vì sao bầu trời màu xanh?'),
      quizId: 'weather-basics',
      questionIndex: 1,
    );
    expect(DailyCodec.fromDoc(e.dateKey, DailyCodec.toDoc(e)), e);
    await db.doc('daily/2026-12-24').set(DailyCodec.toDoc(e));
    final vi = await TodayRemoteDataSource(db, language: 'vi').getSchedule('2026-12-24');
    expect(vi!.hook, 'Vì sao bầu trời màu xanh?');
    expect(vi.questionIndex, 1);
    expect(dateKeyOf(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('content sources', () async {
    const s = ContentSourceDraft(
      id: 'pocket-original',
      name: T(en: 'Pocket team'),
      creditLine: T(en: 'Text © 2026 Pocket', vi: 'Nội dung © 2026 Pocket'),
      url: 'https://example.org',
    );
    expect(SourceCodec.fromDoc(s.id, SourceCodec.toDoc(s)), s);
    await db.doc('contentSources/pocket-original').set(SourceCodec.toDoc(s));
    final vi = (await ContentSourcesRemoteDataSource(db, language: 'vi').getContentSources()).single.toEntity();
    expect(vi.creditLine, 'Nội dung © 2026 Pocket');
    expect(vi.name, 'Pocket team');
  });

  test('field guides', () async {
    const g = GuideDraft(
      id: 'planet-earth',
      title: T(en: 'Planet Earth', vi: 'Trái Đất'),
      description: T(en: 'Rocks and fire'),
      coverUrl: 'https://example.org/cover.png',
      articleIds: ['volcanoes', 'rivers'],
      free: true,
      status: ContentStatus.published,
      order: 5,
      version: 2,
    );
    expect(GuideCodec.fromDoc(g.id, GuideCodec.toDoc(g)), g);
    await db.doc('fieldGuides/planet-earth').set(GuideCodec.toDoc(g));
    await db.doc('fieldGuides/draft').set(GuideCodec.toDoc(
          const GuideDraft(id: 'draft', title: T(en: 'Draft'), articleIds: ['x'], order: 1),
        ));
    final vi = (await FieldGuidesRemoteDataSource(db, language: 'vi').getGuides()).single;
    expect(vi.id, 'planet-earth');
    expect(vi.title, 'Trái Đất');
    expect(vi.description, 'Rocks and fire');
    expect(vi.articleIds, ['volcanoes', 'rivers']);
    expect(vi.coverUrl, 'https://example.org/cover.png');
    expect(vi.free, isTrue);
    expect(vi.version, 2);
  });

  test("answers: the portal's search terms find the answer from a reader's question", () async {
    const a = AnswerDraft(
      id: 'why-do-volcanoes-erupt',
      question: T(en: 'Why do volcanoes erupt?', vi: 'Vì sao núi lửa phun trào?'),
      answer: T(en: 'Magma rises.', vi: 'Mắc-ma dâng lên.'),
      juniorAnswer: T(en: 'Hot rock pushes up!'),
      articleId: 'volcanoes',
      keywords: ['lava'],
      status: ContentStatus.published,
    );
    await db.doc('answers/${a.id}').set(AnswerCodec.toDoc(a));
    final query = SearchQuery.parse('why does a volcano erupt?');
    final en = await AnswersRemoteDataSource(db).candidates(query.terms);
    expect(Answer.bestFor(query, en)!.juniorAnswer, 'Hot rock pushes up!');
    final viQuery = SearchQuery.parse('núi lửa phun trào');
    final vi = await AnswersRemoteDataSource(db, language: 'vi').candidates(viQuery.terms);
    final hit = Answer.bestFor(viQuery, vi)!;
    expect(hit.question, 'Vì sao núi lửa phun trào?');
    expect(hit.answer, 'Mắc-ma dâng lên.');
    expect(hit.articleId, 'volcanoes');
  });

  test('paths', () async {
    const p = PathDraft(
      id: 'planet',
      title: T(en: 'Restless planet', vi: 'Hành tinh'),
      categoryId: 'earth',
      steps: [
        PathStepDraft(articleId: 'layers', note: T(en: 'Start here', vi: 'Bắt đầu')),
        PathStepDraft(articleId: 'volcanoes'),
      ],
      quizId: 'earth-quiz',
      free: true,
      status: ContentStatus.published,
      order: 1,
    );
    await db.doc('paths/planet').set(PathCodec.toDoc(p));
    final vi = (await PathsRemoteDataSource(db, language: 'vi').getPaths()).single;
    expect(vi.title, 'Hành tinh');
    expect([for (final s in vi.steps) s.articleId], ['layers', 'volcanoes']);
    expect(vi.steps.first.note, 'Bắt đầu');
    expect(vi.quizId, 'earth-quiz');
    expect(vi.free, isTrue);
    expect(vi.categoryId, 'earth');
  });
}
