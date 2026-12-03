// Security-rules tests against the Firestore emulator.
//   cd firebase/rules-test && npm install && npm test
import { after, before, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-encyclopedia',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'categories/earth'), { title: 'Earth', order: 1 });
    await setDoc(doc(db, 'articles/live'), { title: 'Live', status: 'published', categoryId: 'earth' });
    await setDoc(doc(db, 'articles/draft'), { title: 'Draft', status: 'draft', categoryId: 'earth' });
    await setDoc(doc(db, 'quizzes/q1'), { title: 'Q', status: 'published', order: 1 });
    await setDoc(doc(db, 'daily/2026-12-03'), { articleId: 'live' });
    await setDoc(doc(db, 'users/alice/bookmarks/live'), { articleId: 'live', title: 'Live', categoryId: 'earth' });
  });
});

const guest = () => env.unauthenticatedContext().firestore();
const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();

describe('editorial content', () => {
  test('guests read categories and published articles', async () => {
    await assertSucceeds(getDocs(collection(guest(), 'categories')));
    await assertSucceeds(getDoc(doc(guest(), 'articles/live')));
    await assertSucceeds(
      getDocs(query(collection(guest(), 'articles'), where('status', '==', 'published'))),
    );
  });

  test('drafts are hidden, and unfiltered article queries are rejected', async () => {
    await assertFails(getDoc(doc(guest(), 'articles/draft')));
    await assertFails(getDocs(collection(guest(), 'articles')));
  });

  test('anyone reads the daily schedule; nobody writes it', async () => {
    await assertSucceeds(getDoc(doc(guest(), 'daily/2026-12-03')));
    await assertSucceeds(getDoc(doc(guest(), 'daily/2030-01-01'))); // missing day
    await assertFails(setDoc(doc(alice(), 'daily/2026-12-04'), { articleId: 'live' }));
  });

  test('nobody writes content from the client', async () => {
    await assertFails(setDoc(doc(alice(), 'articles/new'), { title: 'x', status: 'published' }));
    await assertFails(updateDoc(doc(alice(), 'articles/live'), { title: 'hacked' }));
    await assertFails(setDoc(doc(alice(), 'categories/x'), { title: 'x' }));
    await assertFails(setDoc(doc(alice(), 'quizzes/x'), { title: 'x', status: 'published' }));
  });
});

describe('bookmarks', () => {
  const valid = (db, id = 'live') =>
    setDoc(doc(db, `users/alice/bookmarks/${id}`), {
      articleId: id,
      title: 'Live',
      categoryId: 'earth',
      createdAt: serverTimestamp(),
    });

  test('owner can list, create and delete', async () => {
    await assertSucceeds(getDocs(collection(alice(), 'users/alice/bookmarks')));
    await assertSucceeds(valid(alice(), 'other'));
    await assertSucceeds(deleteDoc(doc(alice(), 'users/alice/bookmarks/live')));
  });

  test('other users and guests are locked out', async () => {
    await assertFails(getDocs(collection(bob(), 'users/alice/bookmarks')));
    await assertFails(getDocs(collection(guest(), 'users/alice/bookmarks')));
    await assertFails(valid(bob(), 'other'));
    await assertFails(deleteDoc(doc(bob(), 'users/alice/bookmarks/live')));
  });

  test('shape is enforced', async () => {
    const ref = doc(alice(), 'users/alice/bookmarks/other');
    // id mismatch
    await assertFails(setDoc(ref, { articleId: 'live', title: 'x', categoryId: 'earth', createdAt: serverTimestamp() }));
    // extra field
    await assertFails(setDoc(ref, { articleId: 'other', title: 'x', categoryId: 'earth', createdAt: serverTimestamp(), admin: true }));
    // client-chosen timestamp
    await assertFails(setDoc(ref, { articleId: 'other', title: 'x', categoryId: 'earth', createdAt: new Date(0) }));
    // oversized title
    await assertFails(setDoc(ref, { articleId: 'other', title: 'x'.repeat(201), categoryId: 'earth', createdAt: serverTimestamp() }));
  });

  test('bookmarks are immutable', async () => {
    await assertFails(updateDoc(doc(alice(), 'users/alice/bookmarks/live'), { title: 'changed' }));
  });

  test('user profile docs are not client-writable', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice'), { role: 'admin' }));
  });
});
