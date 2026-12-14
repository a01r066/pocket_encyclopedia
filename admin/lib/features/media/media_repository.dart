import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/staff.dart';
import '../../core/firebase/firebase_providers.dart';
import '../../core/firestore/staff_write.dart';

/// How a picture may be used. Every picture in the library needs one.
const mediaLicences = {
  'original': 'Our own work',
  'licensed': 'Licensed to us',
  'cc0': 'CC0 / public domain dedication',
  'public-domain': 'Public domain',
  'cc-by': 'CC BY (credit needed)',
  'cc-by-sa': 'CC BY-SA (credit, share alike)',
};

/// Licences whose terms require the credit line to be shown.
const creditRequired = {'licensed', 'cc-by', 'cc-by-sa'};

const mediaTypes = {'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'webp': 'image/webp'};
const mediaMaxBytes = 5 * 1024 * 1024;

class MediaItem {
  const MediaItem({
    required this.id,
    required this.url,
    required this.title,
    required this.alt,
    required this.credit,
    required this.licence,
    required this.sourceUrl,
    required this.bytes,
    required this.updatedAt,
  });

  final String id;
  final String url;
  final String title;
  final String alt;
  final String credit;
  final String licence;
  final String sourceUrl;
  final int bytes;
  final DateTime? updatedAt;

  static MediaItem from(String id, Map<String, dynamic> m) {
    String s(String k) => m[k] is String ? m[k] as String : '';
    return MediaItem(
      id: id,
      url: s('url'),
      title: s('title'),
      alt: s('alt'),
      credit: s('credit'),
      licence: s('licence'),
      sourceUrl: s('sourceUrl'),
      bytes: m['bytes'] is num ? (m['bytes'] as num).toInt() : 0,
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Problems that stop the picture being used.
  List<String> get problems => mediaProblems(title: title, alt: alt, credit: credit, licence: licence, sourceUrl: sourceUrl);
}

List<String> mediaProblems({
  required String title,
  required String alt,
  required String credit,
  required String licence,
  required String sourceUrl,
}) => [
  if (title.trim().isEmpty) 'Add a title.',
  if (alt.trim().isEmpty) 'Describe the picture (alt text).',
  if (!mediaLicences.containsKey(licence)) 'Choose a licence.',
  if (creditRequired.contains(licence) && credit.trim().isEmpty) 'This licence needs a credit line.',
  if (sourceUrl.isNotEmpty && !sourceUrl.startsWith('https://')) 'The source link must start with https://.',
];

final mediaRepositoryProvider = Provider(
  (ref) => MediaRepository(ref.watch(firestoreProvider), () => ref.read(storageProvider)),
);

final mediaListProvider = StreamProvider.autoDispose<List<MediaItem>>((ref) => ref
    .watch(firestoreProvider)
    .collection('media')
    .orderBy('updatedAt', descending: true)
    .limit(300)
    .snapshots()
    .map((s) => [for (final d in s.docs) MediaItem.from(d.id, d.data())]));

class MediaRepository {
  MediaRepository(this._db, this._storage);
  final FirebaseFirestore _db;
  final FirebaseStorage Function() _storage;

  /// Uploads to `content/uploads/media/...` (allowed by storage.rules) and
  /// records the licence data in `media/{id}`.
  Future<void> add(
    Staff staff, {
    required Uint8List data,
    required String fileName,
    required String contentType,
    required String title,
    required String alt,
    required String credit,
    required String licence,
    required String sourceUrl,
  }) async {
    final doc = _db.collection('media').doc();
    final safe = fileName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._-]+'), '-');
    final path = 'content/uploads/media/${doc.id}-$safe';
    final ref = _storage().ref(path);
    await ref.putData(data, SettableMetadata(contentType: contentType, cacheControl: 'public, max-age=31536000'));
    final url = await ref.getDownloadURL();
    await doc.set(stampedBy(staff, {
      'url': url,
      'path': path,
      'contentType': contentType,
      'bytes': data.length,
      'title': title.trim(),
      'alt': alt.trim(),
      'credit': credit.trim(),
      'licence': licence,
      'sourceUrl': sourceUrl.trim(),
    }));
  }

  Future<void> update(Staff staff, MediaItem item,
      {required String title, required String alt, required String credit, required String licence, required String sourceUrl}) =>
      _db.collection('media').doc(item.id).update(stampedBy(staff, {
        'title': title.trim(),
        'alt': alt.trim(),
        'credit': credit.trim(),
        'licence': licence,
        'sourceUrl': sourceUrl.trim(),
      }));

  /// Removes the library entry. The file stays, because published content may
  /// still point at it.
  Future<void> remove(String id) => _db.collection('media').doc(id).delete();
}
