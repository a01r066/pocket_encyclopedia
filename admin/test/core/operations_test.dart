import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/auth/staff.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/core/model/workflow.dart';
import 'package:pocket_admin/features/articles/data/articles_repository.dart';
import 'package:pocket_admin/features/articles/domain/article_draft.dart';
import 'package:pocket_admin/features/media/media_repository.dart';
import 'package:pocket_admin/features/operations/operations_repository.dart';

const editor = Staff(uid: 'ed', role: StaffRole.editor);
const admin = Staff(uid: 'ada', role: StaffRole.admin);

ContentStatus status(Staff s, WorkflowAction a, ContentStatus? current, {bool schedulable = true}) => planSave(
  staff: s,
  action: a,
  current: current,
  publishedAt: null,
  reviewed: true,
  contentChanged: true,
  schedulable: schedulable,
).status;

void main() {
  group('review workflow', () {
    test('admins request changes, reject or schedule items in review', () {
      final actions = allowedActions(admin, ContentStatus.review, schedulable: true);
      expect(actions, containsAll([WorkflowAction.requestChanges, WorkflowAction.reject, WorkflowAction.schedule]));
      expect(status(admin, WorkflowAction.requestChanges, ContentStatus.review), ContentStatus.draft);
      expect(status(admin, WorkflowAction.reject, ContentStatus.review), ContentStatus.archived);
      expect(status(admin, WorkflowAction.schedule, ContentStatus.review), ContentStatus.scheduled);
      expect(WorkflowAction.requestChanges.needsNote, isTrue);
      expect(WorkflowAction.reject.needsNote, isTrue);
    });

    test('scheduling is only offered where the content supports it', () {
      expect(allowedActions(admin, ContentStatus.review), isNot(contains(WorkflowAction.schedule)));
      expect(() => status(admin, WorkflowAction.schedule, ContentStatus.review, schedulable: false),
          throwsA(isA<WorkflowException>()));
    });

    test('a scheduled item can be unpublished back to a draft', () {
      expect(allowedActions(admin, ContentStatus.scheduled, schedulable: true), contains(WorkflowAction.unpublish));
      expect(status(admin, WorkflowAction.unpublish, ContentStatus.scheduled), ContentStatus.draft);
    });

    test('editors cannot request changes, reject or schedule', () {
      final actions = allowedActions(editor, ContentStatus.review, schedulable: true);
      expect(actions, isNot(contains(WorkflowAction.requestChanges)));
      expect(actions, isNot(contains(WorkflowAction.reject)));
      expect(actions, isNot(contains(WorkflowAction.schedule)));
    });
  });

  group('translation status', () {
    const en = ArticleDraft(id: 'a', title: LocalizedText(en: 'Rivers'), summary: LocalizedText(en: 'Water.'));

    test('missing, partial and complete', () {
      expect(translationStatus(en, null)['vi'], 'missing');
      final partial = en.copyWith(title: const LocalizedText(en: 'Rivers', vi: 'Sông'));
      expect(translationStatus(partial, null)['vi'], 'partial');
      final full = partial.copyWith(summary: const LocalizedText(en: 'Water.', vi: 'Nước.'));
      expect(translationStatus(full, null)['vi'], 'complete');
    });

    test('changing only the English marks the Vietnamese out of date', () {
      final full = en.copyWith(
        title: const LocalizedText(en: 'Rivers', vi: 'Sông'),
        summary: const LocalizedText(en: 'Water.', vi: 'Nước.'),
      );
      final changed = full.copyWith(summary: const LocalizedText(en: 'Flowing water.', vi: 'Nước.'));
      expect(translationStatus(changed, full)['viOutdated'], isTrue);
      final fixed = changed.copyWith(summary: const LocalizedText(en: 'Flowing water.', vi: 'Nước chảy.'));
      expect(translationStatus(fixed, changed.copyWith(passthrough: {'translation': {'viOutdated': true}}))['viOutdated'],
          isFalse);
    });

    test('rows read the stored status; older articles show as not checked', () {
      final row = translationRow('a', {'title': {'en': 'Rivers'}, 'translation': {'vi': 'complete', 'viOutdated': true}});
      expect(row.title, 'Rivers');
      expect(row.needsWork, isTrue);
      expect(translationRow('b', {'title': 'Lakes'}).vi, 'unknown');
      expect(translationRow('c', {'translation': {'vi': 'complete'}}).needsWork, isFalse);
    });
  });

  test('usage summary adds up the last seven days and ranks articles and terms', () {
    final now = DateTime.utc(2026, 12, 10, 12);
    final docs = [
      {'day': '2026-12-10', 'totalViews': 5, 'searches': 4, 'zeroResults': 1, 'views': {'volcanoes': 3, 'rivers': 2},
        'zeroTerms': {'dragons': 1}},
      {'day': '2026-12-08', 'totalViews': 2, 'searches': 2, 'zeroResults': 1, 'views': {'rivers': 2},
        'zeroTerms': {'dragons': 2, 'unicorn': 1}},
      {'day': '2026-11-01', 'totalViews': 99, 'views': {'old': 99}},
    ];
    final u = summarizeUsage(docs, now);
    expect(u.days.length, 7);
    expect(u.days.last, ('2026-12-10', 5));
    expect(u.views, 7);
    expect(u.searches, 6);
    expect(u.zeroRate, closeTo(2 / 6, 1e-9));
    expect(u.topArticles.first, ('rivers', 4));
    expect(u.zeroTerms.first, ('dragons', 3));
    expect(u.topArticles.any((a) => a.$1 == 'old'), isFalse);
  });

  test('media needs a title, a description and a licence; some licences need a credit', () {
    List<String> p({String licence = 'original', String credit = '', String source = ''}) =>
        mediaProblems(title: 'Columns', alt: 'Rock columns', credit: credit, licence: licence, sourceUrl: source);
    expect(p(), isEmpty);
    expect(p(licence: 'cc-by'), contains('This licence needs a credit line.'));
    expect(p(licence: 'cc-by', credit: 'Photo: A. Author'), isEmpty);
    expect(p(licence: 'found'), contains('Choose a licence.'));
    expect(p(source: 'http://x'), isNotEmpty);
    expect(mediaProblems(title: '', alt: '', credit: '', licence: 'cc0', sourceUrl: ''), hasLength(2));
  });

}
