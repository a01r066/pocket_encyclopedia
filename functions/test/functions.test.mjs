// Runs against the Auth, Firestore and Storage emulators: `npm test`.
import { before, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';

import { requireAdmin, requireString } from '../src/roles.js';
import { listUsers, setUserRole } from '../src/users.js';
import { removePackage } from '../src/packages.js';

initializeApp({ projectId: 'demo-encyclopedia', storageBucket: 'demo-encyclopedia.appspot.com' });
const auth = getAuth();
const db = getFirestore();
const bucket = getStorage().bucket();

const clearAuth = async () => {
  const { users } = await auth.listUsers(1000);
  if (users.length) await auth.deleteUsers(users.map((u) => u.uid));
};
const clearCollection = async (name) => {
  const snap = await db.collection(name).get();
  await Promise.all(snap.docs.map((d) => d.ref.delete()));
};

describe('requireAdmin', () => {
  test('lets admins through and names the code for everyone else', () => {
    assert.equal(requireAdmin({ auth: { uid: 'a', token: { role: 'admin' } } }), 'a');
    assert.throws(() => requireAdmin({}), { code: 'unauthenticated' });
    assert.throws(() => requireAdmin({ auth: { uid: 'e', token: { role: 'editor' } } }), { code: 'permission-denied' });
    assert.throws(() => requireAdmin({ auth: { uid: 'r', token: {} } }), { code: 'permission-denied' });
  });

  test('requireString trims and rejects blanks', () => {
    assert.equal(requireString({ uid: ' x ' }, 'uid'), 'x');
    assert.throws(() => requireString({ uid: '  ' }, 'uid'), { code: 'invalid-argument' });
    assert.throws(() => requireString({}, 'uid'), { code: 'invalid-argument' });
  });
});

describe('users', () => {
  before(clearAuth);
  beforeEach(async () => {
    await clearAuth();
    await clearCollection('adminAudit');
    await auth.createUser({ uid: 'ada', email: 'ada@example.com' });
    await auth.setCustomUserClaims('ada', { role: 'admin' });
    await auth.createUser({ uid: 'reader', email: 'reader@example.com' });
    await auth.setCustomUserClaims('reader', { beta: true });
    await db.doc('users/reader/bookmarks/rainbows').set({ articleId: 'rainbows' });
    await db.doc('users/reader/bookmarks/clouds').set({ articleId: 'clouds' });
  });

  test('lists staff first with role and bookmark count', async () => {
    const { users } = await listUsers(auth, db);
    assert.deepEqual(users.map((u) => [u.email, u.role, u.bookmarks]),
      [['ada@example.com', 'admin', 0], ['reader@example.com', null, 2]]);
    assert.match(users[0].createdAt, /^\d{4}-\d{2}-\d{2}T/);
  });

  test('grants and clears a role, keeps other claims, and writes the audit log', async () => {
    const row = await setUserRole(auth, db, { actorUid: 'ada', uid: 'reader', role: 'editor' });
    assert.equal(row.role, 'editor');
    assert.deepEqual((await auth.getUser('reader')).customClaims, { beta: true, role: 'editor' });
    await setUserRole(auth, db, { actorUid: 'ada', uid: 'reader', role: null });
    assert.deepEqual((await auth.getUser('reader')).customClaims, { beta: true });
    const log = await db.collection('adminAudit').get();
    assert.deepEqual(log.docs.map((d) => d.data().to).sort(), ['editor', null].sort());
  });

  test('refuses unknown roles, self-changes and unknown users', async () => {
    await assert.rejects(setUserRole(auth, db, { actorUid: 'ada', uid: 'reader', role: 'owner' }), { code: 'invalid-argument' });
    await assert.rejects(setUserRole(auth, db, { actorUid: 'ada', uid: 'ada', role: null }), { code: 'failed-precondition' });
    await assert.rejects(setUserRole(auth, db, { actorUid: 'ada', uid: 'ghost', role: 'editor' }), { code: 'not-found' });
  });
});

describe('removePackage', () => {
  beforeEach(async () => {
    for (const c of ['articles', 'categories', 'quizzes', 'contentPackages', 'contentSources', 'adminAudit']) await clearCollection(c);
    const p = { packageId: 'pkg-1', sourceId: 'src' };
    await db.doc('articles/a1').set({ title: 'A1', ...p });
    await db.doc('articles/a2').set({ title: 'A2', ...p });
    await db.doc('articles/mine').set({ title: 'Mine' });
    await db.doc('categories/c1').set({ title: 'C1', ...p });
    await db.doc('quizzes/q1').set({ title: 'Q1', ...p });
    await db.doc('contentPackages/pkg-1').set({ packageId: 'pkg-1' });
    await db.doc('contentSources/src').set({ name: 'Source' });
    await bucket.file('content/pkg-1/images/a.png').save(Buffer.from([1, 2, 3]));
    await bucket.file('content/uploads/mine/b.png').save(Buffer.from([1, 2, 3]));
  });

  test("deletes only that package's docs and pictures and keeps the credit", async () => {
    const out = await removePackage(db, bucket, { actorUid: 'ada', packageId: 'pkg-1' });
    assert.deepEqual(out, { articles: 2, categories: 1, quizzes: 1, images: 1 });
    assert.equal((await db.doc('articles/mine').get()).exists, true);
    assert.equal((await db.doc('contentPackages/pkg-1').get()).exists, false);
    assert.equal((await db.doc('contentSources/src').get()).exists, true);
    const [left] = await bucket.getFiles({ prefix: 'content/' });
    assert.deepEqual(left.map((f) => f.name), ['content/uploads/mine/b.png']);
    assert.equal((await db.collection('adminAudit').get()).size, 1);
  });

  test('rejects ids that could match other paths', async () => {
    await assert.rejects(removePackage(db, bucket, { actorUid: 'ada', packageId: '../uploads' }), { code: 'invalid-argument' });
    await assert.rejects(removePackage(db, bucket, { actorUid: 'ada', packageId: '' }), { code: 'invalid-argument' });
  });
});
