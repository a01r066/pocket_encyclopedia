import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/firestore/localized_json.dart';
import 'package:pocket_encyclopedia/core/locale/content_language.dart';

Map<String, dynamic> doc() => {
  'id': 'rainbows',
  'title': 'Rainbows',
  'summary': 'Light split into colours.',
  'readingMinutes': 2,
  'hero': {
    'imageUrl': 'https://example.com/r.png',
    'altText': 'A rainbow',
    'labels': [
      {'text': 'Red', 'x': 0.2, 'y': 0.3},
      {'text': 'Violet', 'x': 0.8, 'y': 0.7},
    ],
  },
  'sections': [
    {'heading': 'Light', 'body': 'Sunlight is a mix.'},
    {'heading': 'Drops', 'body': 'Each raindrop bends light.'},
  ],
  'options': ['Red', 'Blue', 'Green'],
  'i18n': {
    'vi': {
      'title': 'Cầu vồng',
      'summary': '',
      'readingMinutes': 99,
      'hero': {
        'imageUrl': 'https://evil.example/x.png',
        'altText': 'Một cầu vồng',
        'labels': [
          {'text': 'Đỏ', 'x': 0.9},
        ],
      },
      'sections': [
        {'heading': 'Ánh sáng', 'body': 'Ánh nắng là hỗn hợp.'},
        {'heading': 'Giọt mưa'},
        {'heading': 'Extra', 'body': 'Ignored'},
      ],
      'options': ['Đỏ', 'Xanh dương'],
      'unknown': 'dropped',
    },
  },
};

void main() {
  group('localizedJson', () {
    test('English drops i18n and keeps the base fields', () {
      final out = localizedJson(doc(), 'en');
      expect(out.containsKey('i18n'), isFalse);
      expect(out['title'], 'Rainbows');
    });

    test('a missing language falls back to English', () {
      expect(localizedJson(doc(), 'fr')['title'], 'Rainbows');
      expect(localizedJson({'title': 'X'}, 'vi')['title'], 'X');
    });

    test('translated strings replace English; empty ones do not', () {
      final out = localizedJson(doc(), 'vi');
      expect(out['title'], 'Cầu vồng');
      expect(out['summary'], 'Light split into colours.');
      expect(out['hero']['altText'], 'Một cầu vồng');
    });

    test('lists merge by position and keep English where text is missing', () {
      final out = localizedJson(doc(), 'vi');
      final sections = out['sections'] as List;
      expect(sections, hasLength(2));
      expect(sections[0], {
        'heading': 'Ánh sáng',
        'body': 'Ánh nắng là hỗn hợp.',
      });
      expect(sections[1], {
        'heading': 'Giọt mưa',
        'body': 'Each raindrop bends light.',
      });
      final labels = out['hero']['labels'] as List;
      expect(labels[0], {'text': 'Đỏ', 'x': 0.2, 'y': 0.3});
      expect(labels[1]['text'], 'Violet');
    });

    test('non-text fields and unknown keys never come from the overlay', () {
      final out = localizedJson(doc(), 'vi');
      expect(out['readingMinutes'], 2);
      expect(out['hero']['imageUrl'], 'https://example.com/r.png');
      expect(out.containsKey('unknown'), isFalse);
    });

    test('string lists are replaced only when complete', () {
      expect(localizedJson(doc(), 'vi')['options'], ['Red', 'Blue', 'Green']);
      final full = doc();
      (full['i18n']['vi'] as Map)['options'] = ['Đỏ', 'Xanh dương', 'Xanh lá'];
      expect(localizedJson(full, 'vi')['options'], [
        'Đỏ',
        'Xanh dương',
        'Xanh lá',
      ]);
    });

    test('does not change the input', () {
      final input = doc();
      localizedJson(input, 'vi');
      expect(input['title'], 'Rainbows');
      expect(input.containsKey('i18n'), isTrue);
    });
  });

  group('contentLanguageFor', () {
    test('picks the first supported language, else English', () {
      expect(contentLanguageFor(const [Locale('vi', 'VN')]), 'vi');
      expect(contentLanguageFor(const [Locale('fr'), Locale('vi')]), 'vi');
      expect(
        contentLanguageFor(const [Locale('en', 'GB'), Locale('vi')]),
        'en',
      );
      expect(contentLanguageFor(const [Locale('ja')]), 'en');
      expect(contentLanguageFor(const []), 'en');
    });
  });
}
