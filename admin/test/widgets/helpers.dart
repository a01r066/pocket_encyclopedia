import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/app.dart';
import 'package:pocket_admin/core/auth/staff.dart';
import 'package:pocket_admin/core/firebase/firebase_providers.dart';

const editor = Staff(uid: 'ed', email: 'ed@example.com', role: StaffRole.editor);
const admin = Staff(uid: 'ada', email: 'ada@example.com', role: StaffRole.admin);
const reader = Staff(uid: 'rita', email: 'rita@example.com');

/// Pumps the whole portal signed in as [staff] (null: signed out), on a
/// desktop-sized window, with [db] as Firestore.
Future<void> pumpPortal(WidgetTester tester, {Staff? staff, required FakeFirebaseFirestore db}) async {
  tester.view.physicalSize = const Size(1600, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      staffProvider.overrideWith((ref) async => staff),
      firestoreProvider.overrideWithValue(db),
    ],
    child: const AdminApp(),
  ));
  await tester.pumpAndSettle();
}

Future<FakeFirebaseFirestore> seeded() async {
  final db = FakeFirebaseFirestore();
  await db.doc('categories/earth').set({'title': 'Planet Earth', 'icon': 'earth', 'accent': '#2F7FC1', 'order': 10});
  await db.doc('articles/volcanoes').set({
    'title': 'Volcanoes',
    'categoryId': 'earth',
    'status': 'published',
    'summary': 'Where melted rock escapes.',
    'readingMinutes': 3,
    'sections': [
      {'heading': 'Why', 'body': 'Magma rises.'},
    ],
    'searchTerms': ['volcano'],
  });
  await db.doc('articles/rivers').set({
    'title': 'Rivers',
    'categoryId': 'earth',
    'status': 'draft',
    'summary': '',
    'sections': <Object>[],
    'searchTerms': ['river'],
  });
  return db;
}
