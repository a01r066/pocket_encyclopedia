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

describe('deleteAccount', () => {
  beforeEach(async () => {
    await clearAuth();
    await clearCollection('entitlements');
    await clearCollection('purchaseLinks');
    await auth.createUser({ uid: 'leaver', email: 'leaver@example.com' });
    await auth.createUser({ uid: 'stayer', email: 'stayer@example.com' });
    await db.doc('users/leaver/bookmarks/rainbows').set({ articleId: 'rainbows' });
    await db.doc('users/leaver/history/rainbows').set({ articleId: 'rainbows' });
    await db.doc('users/stayer/bookmarks/clouds').set({ articleId: 'clouds' });
    await db.doc('entitlements/leaver').set({ active: true });
    await db.doc('purchaseLinks/paypal:I-LEAVER').set({ uid: 'leaver' });
    await db.doc('purchaseLinks/paypal:I-STAYER').set({ uid: 'stayer' });
  });

  test('removes the account, its data and links, and nobody else\'s', async () => {
    const { deleteAccount } = await import('../src/account.js');
    const result = await deleteAccount(auth, db, 'leaver');
    assert.deepEqual(result, { deleted: true, purchaseLinks: 1 });
    assert.equal((await db.collection('users/leaver/bookmarks').get()).size, 0);
    assert.equal((await db.collection('users/leaver/history').get()).size, 0);
    assert.equal((await db.doc('entitlements/leaver').get()).exists, false);
    assert.equal((await db.doc('purchaseLinks/paypal:I-LEAVER').get()).exists, false);
    assert.equal((await db.doc('purchaseLinks/paypal:I-STAYER').get()).exists, true);
    assert.equal((await db.collection('users/stayer/bookmarks').get()).size, 1);
    await assert.rejects(auth.getUser('leaver'), { code: 'auth/user-not-found' });
    // Running it again is harmless.
    assert.equal((await deleteAccount(auth, db, 'leaver')).deleted, true);
  });
});

describe('usage stats and scheduling (v2.0)', () => {
  beforeEach(async () => {
    for (const c of ['articles', 'adminAudit']) await clearCollection(c);
    const days = await db.collection('stats/daily/days').get();
    await Promise.all(days.docs.map((d) => d.ref.delete()));
    await db.doc('articles/volcanoes').set({ title: 'Volcanoes', status: 'published' });
    await db.doc('articles/saturn').set({ title: 'Saturn', status: 'published' });
    await db.doc('articles/secret').set({ title: 'Secret', status: 'draft' });
  });

  test('only counts survive: junk ids, long text and extra fields are dropped', async () => {
    const { sanitizeUsage } = await import('../src/stats.js');
    const u = sanitizeUsage({
      views: { volcanoes: 3, 'Bad Id!': 2, saturn: 999 },
      searches: 4, zeroResults: 9, zeroTerms: ['Dragons', 'my name is ann', 'x', 'dragons'],
      platform: 'ios', language: 'vi', uid: 'someone', email: 'a@b.c',
    });
    assert.deepEqual(u, {
      views: { volcanoes: 3, saturn: 50 }, searches: 4, zeroResults: 4, zeroTerms: ['dragons'],
      platform: 'ios', language: 'vi',
    });
  });

  test('batches add up per day; trending lists the most read published articles', async () => {
    const { recordUsage, computeTrending } = await import('../src/stats.js');
    const now = new Date('2026-12-10T10:00:00Z');
    await recordUsage(db, { views: { volcanoes: 2, secret: 9 }, searches: 2, zeroResults: 1, zeroTerms: ['dragons'] }, now);
    await recordUsage(db, { views: { volcanoes: 1, saturn: 5 }, searches: 1 }, now);
    const day = (await db.doc('stats/daily/days/2026-12-10').get()).data();
    assert.deepEqual(day.views, { volcanoes: 3, secret: 9, saturn: 5 });
    assert.equal(day.totalViews, 17);
    assert.equal(day.searches, 3);
    assert.equal(day.zeroResults, 1);
    assert.deepEqual(day.zeroTerms, { dragons: 1 });
    const { articleIds } = await computeTrending(db, now);
    assert.deepEqual(articleIds, ['saturn', 'volcanoes'], 'drafts never trend');
    assert.deepEqual((await db.doc('stats/trending').get()).data().articleIds, ['saturn', 'volcanoes']);
    // Zero-result words are forgotten after 30 days.
    await computeTrending(db, new Date('2027-01-20T10:00:00Z'));
    assert.equal((await db.doc('stats/daily/days/2026-12-10').get()).data().zeroTerms, undefined);
  });

  test('scheduled items publish themselves when their time comes', async () => {
    const { publishScheduled } = await import('../src/stats.js');
    const { Timestamp } = await import('firebase-admin/firestore');
    await db.doc('articles/soon').set({ title: 'Soon', status: 'scheduled', scheduledAt: Timestamp.fromDate(new Date('2026-12-10T09:00:00Z')) });
    await db.doc('articles/later').set({ title: 'Later', status: 'scheduled', scheduledAt: Timestamp.fromDate(new Date('2026-12-11T09:00:00Z')) });
    await db.doc('quizzes/q-soon').set({ title: 'Quiz', status: 'scheduled', scheduledAt: Timestamp.fromDate(new Date('2026-12-10T08:00:00Z')) });
    const { published } = await publishScheduled(db, new Date('2026-12-10T10:00:00Z'));
    assert.deepEqual(published, ['articles/soon', 'quizzes/q-soon']);
    assert.equal((await db.doc('quizzes/q-soon').get()).data().status, 'published');
    const soon = (await db.doc('articles/soon').get()).data();
    assert.equal(soon.status, 'published');
    assert.equal(soon.updatedBy, 'scheduler');
    assert.equal(soon.scheduledAt, undefined);
    assert.ok(soon.publishedAt);
    assert.equal((await db.doc('articles/later').get()).data().status, 'scheduled');
  });
});
