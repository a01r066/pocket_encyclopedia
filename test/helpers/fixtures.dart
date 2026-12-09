import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/speech/speech_service.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Map<String, dynamic> articleDoc({
  required String title,
  String categoryId = 'earth',
  String status = 'published',
  List<String> searchTerms = const [],
  List<String> relatedIds = const [],
  DateTime? reviewedAt,
}) =>
    {
      'title': title,
      'categoryId': categoryId,
      'summary': 'About $title.',
      'status': status,
      'searchTerms': searchTerms,
      'relatedIds': relatedIds,
      'readingMinutes': 2,
      'sections': [
        {'heading': 'Overview', 'body': 'Body of $title.'},
      ],
      'keyFacts': [
        {'label': 'Fact', 'value': '42'},
      ],
      'reviewedAt': reviewedAt == null ? null : Timestamp.fromDate(reviewedAt),
    };

Future<FakeFirebaseFirestore> seededFirestore() async {
  final db = FakeFirebaseFirestore();
  final articles = db.collection('articles');
  await articles.doc('volcano').set(articleDoc(
        title: 'Volcanoes',
        searchTerms: ['volcano', 'erupt', 'eruption', 'lava', 'magma'],
        relatedIds: ['plate', 'draft-one', 'missing'],
        reviewedAt: DateTime.utc(2026, 11, 1),
      ));
  await articles.doc('plate').set(articleDoc(
        title: 'Tectonic plates',
        searchTerms: ['plate', 'earthquake', 'volcano'],
      ));
  await articles.doc('lava-lamp').set(articleDoc(
        title: 'Lava lamps',
        categoryId: 'science',
        searchTerms: ['lava', 'lamp', 'wax'],
      ));
  await articles.doc('draft-one').set(articleDoc(
        title: 'Unfinished draft',
        status: 'draft',
        searchTerms: ['volcano'],
      ));
  await db.collection('categories').doc('earth').set(
      {'title': 'Earth', 'description': 'Our planet', 'icon': 'earth', 'accent': '#B5532E', 'order': 1});
  await db.collection('categories').doc('science').set(
      {'title': 'Science', 'description': 'How things work', 'icon': 'science', 'accent': '#5B4FA8', 'order': 2});
  return db;
}

/// MaterialApp with localization delegates, for widget tests.
Widget testApp(Widget child, {List overrides = const []}) => ProviderScope(
      overrides: [...overrides],
      retry: (_, _) => null,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

/// Fresh, empty in-memory preferences.
Future<PrefsService> testPrefs() async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  return PrefsService.create();
}

/// Records what would have been spoken. Set [script] to report word
/// positions, and [hold] to keep "speaking" until it completes.
class FakeSpeechService implements SpeechService {
  final spoken = <List<String>>[];
  final spokenIds = <List<String>>[];
  final languages = <String>[];
  int stops = 0;
  List<SpeechProgress> script = const [];
  Completer<void>? hold;

  @override
  Future<void> speakAll(
    List<SpeechPart> parts, {
    String language = 'en',
    ValueChanged<SpeechProgress>? onProgress,
  }) async {
    spoken.add([for (final p in parts) p.text]);
    spokenIds.add([for (final p in parts) p.id]);
    languages.add(language);
    for (final p in script) {
      onProgress?.call(p);
    }
    if (hold case final h?) await h.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    if (hold case final h? when !h.isCompleted) h.complete();
  }
}
