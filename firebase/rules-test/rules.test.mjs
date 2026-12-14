// Security-rules tests against the Firestore emulator.
//   cd firebase/rules-test && npm install && npm test
import { after, before, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { ref, uploadBytes, getBytes, deleteObject } from 'firebase/storage';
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
    storage: { rules: readFileSync('../storage.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'categories/earth'), { title: 'Earth', order: 1 });
    await setDoc(doc(db, 'articles/live'), { title: 'Live', status: 'published', categoryId: 'earth' });
    await setDoc(doc(db, 'articles/draft'), { title: 'Draft', status: 'draft', categoryId: 'earth' });
    await setDoc(doc(db, 'quizzes/q1'), { title: 'Q', status: 'published', order: 1 });
    await setDoc(doc(db, 'daily/2026-12-03'), { articleId: 'live' });
    await setDoc(doc(db, 'contentSources/pocket-original'), { name: 'Pocket', creditLine: '©' });
    await setDoc(doc(db, 'users/alice/bookmarks/live'), { articleId: 'live', title: 'Live', categoryId: 'earth' });
    await setDoc(doc(db, 'fieldGuides/planet'), { title: 'Planet', status: 'published', order: 1, articleIds: ['live'] });
    await setDoc(doc(db, 'fieldGuides/secret'), { title: 'Secret', status: 'draft', order: 2, articleIds: [] });
    await setDoc(doc(db, 'answers/live'), { question: 'Why?', status: 'published', searchTerms: ['why'] });
    await setDoc(doc(db, 'answers/draft'), { question: 'Draft?', status: 'draft', searchTerms: ['x'] });
    await setDoc(doc(db, 'paths/live'), { title: 'Path', status: 'published', order: 1 });
    await setDoc(doc(db, 'paths/draft'), { title: 'Draft path', status: 'draft', order: 2 });
    await setDoc(doc(db, 'entitlements/alice'), { active: true, productId: 'premium_annual' });
    await setDoc(doc(db, 'purchaseLinks/app_store:1'), { uid: 'alice' });
  });
});

const guest = () => env.unauthenticatedContext().firestore();
const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();
const editorCtx = () => env.authenticatedContext('ed', { role: 'editor' });
const adminCtx = () => env.authenticatedContext('ada', { role: 'admin' });
const editor = () => editorCtx().firestore();
const admin = () => adminCtx().firestore();
const by = (uid) => ({ updatedBy: uid, updatedAt: serverTimestamp() });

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

  test('anyone reads the daily schedule; readers cannot write it', async () => {
    await assertSucceeds(getDoc(doc(guest(), 'daily/2026-12-03')));
    await assertSucceeds(getDoc(doc(guest(), 'daily/2030-01-01'))); // missing day
    await assertFails(setDoc(doc(alice(), 'daily/2026-12-04'), { articleId: 'live' }));
  });

  test('anyone reads content sources; readers cannot write them', async () => {
    await assertSucceeds(getDocs(collection(guest(), 'contentSources')));
    await assertFails(setDoc(doc(alice(), 'contentSources/x'), { name: 'Me' }));
  });

  test('readers cannot write content', async () => {
    await assertFails(setDoc(doc(alice(), 'articles/new'), { title: 'x', status: 'published' }));
    await assertFails(updateDoc(doc(alice(), 'articles/live'), { title: 'hacked' }));
    await assertFails(setDoc(doc(alice(), 'categories/x'), { title: 'x' }));
    await assertFails(setDoc(doc(alice(), 'quizzes/x'), { title: 'x', status: 'published' }));
  });
});

describe('staff (admin portal)', () => {
  test('editors read every status but cannot query other collections they do not own', async () => {
    await assertSucceeds(getDocs(collection(editor(), 'articles')));
    await assertSucceeds(getDoc(doc(editor(), 'articles/draft')));
    await assertSucceeds(getDocs(collection(editor(), 'contentPackages')));
    await assertFails(getDocs(collection(editor(), 'adminAudit')));
    await assertFails(getDocs(collection(editor(), 'users/alice/bookmarks')));
  });

  test('editors create and edit drafts and send them for review', async () => {
    await assertSucceeds(setDoc(doc(editor(), 'articles/new'), { title: 'New', status: 'draft', ...by('ed') }));
    await assertSucceeds(updateDoc(doc(editor(), 'articles/draft'), { title: 'Better', status: 'review', ...by('ed') }));
    await assertSucceeds(setDoc(doc(editor(), 'quizzes/qd'), { title: 'Q', status: 'draft', ...by('ed') }));
  });

  test('editors cannot publish, edit live content, sign off reviews or delete', async () => {
    await assertFails(setDoc(doc(editor(), 'articles/new'), { title: 'New', status: 'published', ...by('ed') }));
    await assertFails(updateDoc(doc(editor(), 'articles/draft'), { status: 'published', ...by('ed') }));
    await assertFails(updateDoc(doc(editor(), 'articles/live'), { title: 'x', ...by('ed') }));
    await assertFails(updateDoc(doc(editor(), 'articles/draft'), { reviewedAt: serverTimestamp(), reviewedBy: 'ed', ...by('ed') }));
    await assertFails(setDoc(doc(editor(), 'articles/new'), { title: 'New', status: 'draft', reviewedBy: 'ed', ...by('ed') }));
    await assertFails(deleteDoc(doc(editor(), 'articles/draft')));
    await assertFails(setDoc(doc(editor(), 'categories/x'), { title: 'x', ...by('ed') }));
    await assertFails(setDoc(doc(editor(), 'daily/2026-12-24'), { articleId: 'live', ...by('ed') }));
  });

  test('editors may clear a review after changing reviewed content', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), 'articles/draft'), { reviewedAt: new Date(), reviewedBy: 'ada' }));
    await assertSucceeds(updateDoc(doc(editor(), 'articles/draft'), { body: 'changed', reviewedAt: null, reviewedBy: null, ...by('ed') }));
  });

  test('every staff write is stamped with its author and server time', async () => {
    await assertFails(setDoc(doc(editor(), 'articles/new'), { title: 'New', status: 'draft' }));
    await assertFails(setDoc(doc(editor(), 'articles/new'), { title: 'New', status: 'draft', ...by('someone-else') }));
    await assertFails(setDoc(doc(admin(), 'categories/x'), { title: 'x', updatedBy: 'ada', updatedAt: new Date(0) }));
  });

  test('admins publish, schedule, credit and delete', async () => {
    await assertSucceeds(updateDoc(doc(admin(), 'articles/draft'),
      { status: 'published', publishedAt: serverTimestamp(), reviewedAt: serverTimestamp(), reviewedBy: 'ada', ...by('ada') }));
    await assertSucceeds(updateDoc(doc(admin(), 'articles/live'), { status: 'archived', ...by('ada') }));
    await assertSucceeds(setDoc(doc(admin(), 'categories/x'), { title: 'x', ...by('ada') }));
    await assertSucceeds(setDoc(doc(admin(), 'daily/2026-12-24'), { articleId: 'live', ...by('ada') }));
    await assertFails(setDoc(doc(admin(), 'daily/christmas'), { articleId: 'live', ...by('ada') }));
    await assertSucceeds(setDoc(doc(admin(), 'contentSources/x'), { name: 'X', creditLine: '©', ...by('ada') }));
    await assertSucceeds(deleteDoc(doc(admin(), 'quizzes/q1')));
    await assertSucceeds(getDocs(collection(admin(), 'adminAudit')));
  });

  test('nobody writes packages, the audit log or roles from the client', async () => {
    await assertFails(setDoc(doc(admin(), 'contentPackages/p'), { packageId: 'p' }));
    await assertFails(setDoc(doc(admin(), 'adminAudit/a'), { action: 'x' }));
    await assertFails(setDoc(doc(admin(), 'users/alice'), { role: 'admin' }));
  });
});

describe('storage', () => {
  const png = new Uint8Array([137, 80, 78, 71]);
  const meta = { contentType: 'image/png' };

  test('anyone reads content pictures', async () => {
    await env.withSecurityRulesDisabled((ctx) => uploadBytes(ref(ctx.storage(), 'content/pkg/a.png'), png, meta));
    await assertSucceeds(getBytes(ref(env.unauthenticatedContext().storage(), 'content/pkg/a.png')));
  });

  test('staff upload pictures to content/uploads only', async () => {
    await assertSucceeds(uploadBytes(ref(editorCtx().storage(), 'content/uploads/rainbows/hero.png'), png, meta));
    await assertFails(uploadBytes(ref(editorCtx().storage(), 'content/pkg/hero.png'), png, meta));
    await assertFails(uploadBytes(ref(editorCtx().storage(), 'content/uploads/rainbows/x.svg'), png, { contentType: 'image/svg+xml' }));
    await assertFails(uploadBytes(ref(env.authenticatedContext('alice').storage(), 'content/uploads/rainbows/hero.png'), png, meta));
  });

  test('only admins delete uploads', async () => {
    await env.withSecurityRulesDisabled((ctx) => uploadBytes(ref(ctx.storage(), 'content/uploads/r/h.png'), png, meta));
    await assertFails(deleteObject(ref(editorCtx().storage(), 'content/uploads/r/h.png')));
    await assertSucceeds(deleteObject(ref(adminCtx().storage(), 'content/uploads/r/h.png')));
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

describe('field guides', () => {
  test('readers list published guides only', async () => {
    const published = query(collection(guest(), 'fieldGuides'), where('status', '==', 'published'));
    await assertSucceeds(getDocs(published));
    await assertSucceeds(getDoc(doc(guest(), 'fieldGuides/planet')));
    await assertFails(getDoc(doc(guest(), 'fieldGuides/secret')));
    await assertFails(getDocs(collection(alice(), 'fieldGuides')));
  });

  test('readers cannot write; editors draft; admins publish', async () => {
    await assertFails(setDoc(doc(alice(), 'fieldGuides/x'), { title: 'x', status: 'draft', ...by('alice') }));
    await assertSucceeds(setDoc(doc(editor(), 'fieldGuides/d'), { title: 'D', status: 'draft', ...by('ed') }));
    await assertFails(setDoc(doc(editor(), 'fieldGuides/p'), { title: 'P', status: 'published', ...by('ed') }));
    await assertSucceeds(setDoc(doc(admin(), 'fieldGuides/p'), { title: 'P', status: 'published', ...by('ada') }));
    await assertFails(deleteDoc(doc(editor(), 'fieldGuides/planet')));
    await assertSucceeds(deleteDoc(doc(admin(), 'fieldGuides/planet')));
  });
});

describe('premium', () => {
  test('readers see only their own entitlement and never write it', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'entitlements/alice')));
    await assertFails(getDoc(doc(bob(), 'entitlements/alice')));
    await assertFails(getDoc(doc(guest(), 'entitlements/alice')));
    await assertFails(setDoc(doc(bob(), 'entitlements/bob'), { active: true }));
    await assertFails(updateDoc(doc(alice(), 'entitlements/alice'), { active: true }));
    await assertFails(setDoc(doc(admin(), 'entitlements/bob'), { active: true }));
  });

  test('purchase links are server-only', async () => {
    await assertFails(getDoc(doc(alice(), 'purchaseLinks/app_store:1')));
    await assertFails(setDoc(doc(bob(), 'purchaseLinks/app_store:2'), { uid: 'bob' }));
  });
});

describe('answers and paths', () => {
  for (const col of ['answers', 'paths']) {
    test(`${col}: readers see published only and never write`, async () => {
      await assertSucceeds(getDoc(doc(guest(), `${col}/live`)));
      await assertFails(getDoc(doc(guest(), `${col}/draft`)));
      await assertSucceeds(getDocs(query(collection(guest(), col), where('status', '==', 'published'))));
      await assertFails(getDocs(collection(alice(), col)));
      await assertFails(setDoc(doc(alice(), `${col}/x`), { title: 'x', status: 'draft', ...by('alice') }));
    });

    test(`${col}: editors draft, admins publish and delete`, async () => {
      await assertSucceeds(setDoc(doc(editor(), `${col}/d`), { title: 'D', status: 'draft', ...by('ed') }));
      await assertFails(setDoc(doc(editor(), `${col}/p`), { title: 'P', status: 'published', ...by('ed') }));
      await assertSucceeds(setDoc(doc(admin(), `${col}/p`), { title: 'P', status: 'published', ...by('ada') }));
      await assertFails(deleteDoc(doc(editor(), `${col}/live`)));
      await assertSucceeds(deleteDoc(doc(admin(), `${col}/live`)));
    });
  }
});

describe('explore and stats (v2.0)', () => {
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'config/explore'), { featuredId: 'live', editorsPickIds: ['live'] });
      await setDoc(doc(db, 'config/secrets'), { x: 1 });
      await setDoc(doc(db, 'stats/trending'), { articleIds: ['live'] });
      await setDoc(doc(db, 'stats/daily'), { views: 3 });
      await setDoc(doc(db, 'stats/daily/days/2026-12-10'), { views: 3 });
    });
  });

  test('anyone reads the explore choices and trending; nothing else in config or stats', async () => {
    await assertSucceeds(getDoc(doc(guest(), 'config/explore')));
    await assertSucceeds(getDoc(doc(guest(), 'stats/trending')));
    await assertFails(getDoc(doc(guest(), 'config/secrets')));
    await assertFails(getDoc(doc(alice(), 'stats/daily')));
    await assertFails(getDoc(doc(alice(), 'stats/daily/days/2026-12-10')));
    await assertSucceeds(getDoc(doc(editor(), 'stats/daily/days/2026-12-10')));
  });

  test('only admins change explore, stamped and with known fields; nobody writes stats', async () => {
    const valid = { featuredId: 'live', editorsPickIds: ['live'] };
    await assertFails(setDoc(doc(alice(), 'config/explore'), { ...valid, ...by('alice') }));
    await assertFails(setDoc(doc(editor(), 'config/explore'), { ...valid, ...by('ed') }));
    await assertFails(setDoc(doc(admin(), 'config/explore'), valid));
    await assertFails(setDoc(doc(admin(), 'config/explore'), { ...valid, extra: true, ...by('ada') }));
    await assertSucceeds(setDoc(doc(admin(), 'config/explore'), { ...valid, ...by('ada') }));
    await assertFails(setDoc(doc(admin(), 'config/other'), { ...valid, ...by('ada') }));
    await assertFails(setDoc(doc(admin(), 'stats/trending'), { articleIds: [] }));
  });
});

describe('reading library (v2.0)', () => {
  const at = (ms) => new Date(ms);
  const entry = (overrides = {}) => ({
    articleId: 'live', title: 'Live', categoryId: 'earth', progress: 0.4, language: 'en',
    readAt: at(Date.now() - 60_000), syncedAt: serverTimestamp(), ...overrides,
  });

  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'collections/wonders'), { title: 'Wonders', status: 'published', order: 1, articleIds: ['live'] });
      await setDoc(doc(db, 'collections/soon'), { title: 'Soon', status: 'draft', order: 2, articleIds: [] });
    });
  });

  test('readers list published collections only; staff follow the workflow', async () => {
    await assertSucceeds(getDocs(query(collection(guest(), 'collections'), where('status', '==', 'published'))));
    await assertFails(getDoc(doc(guest(), 'collections/soon')));
    await assertFails(setDoc(doc(alice(), 'collections/x'), { title: 'X', status: 'draft', ...by('alice') }));
    await assertSucceeds(setDoc(doc(editor(), 'collections/x'), { title: 'X', status: 'draft', order: 3, articleIds: [], ...by('ed') }));
    await assertFails(setDoc(doc(editor(), 'collections/y'), { title: 'Y', status: 'published', order: 3, articleIds: [], ...by('ed') }));
  });

  test('saved collections: owner only, shaped and immutable', async () => {
    const ok = { collectionId: 'wonders', title: 'Wonders', createdAt: serverTimestamp() };
    await assertSucceeds(setDoc(doc(alice(), 'users/alice/savedCollections/wonders'), ok));
    await assertFails(setDoc(doc(bob(), 'users/alice/savedCollections/wonders'), ok));
    await assertFails(setDoc(doc(alice(), 'users/alice/savedCollections/other'), ok));
    await assertFails(setDoc(doc(alice(), 'users/alice/savedCollections/wonders'), { ...ok, extra: 1 }));
    await assertFails(updateDoc(doc(alice(), 'users/alice/savedCollections/wonders'), { title: 'New' }));
    await assertSucceeds(deleteDoc(doc(alice(), 'users/alice/savedCollections/wonders')));
  });

  test('history: owner only, shaped, and newest reading wins', async () => {
    const ref = (db) => doc(db, 'users/alice/history/live');
    await assertSucceeds(setDoc(ref(alice()), entry()));
    await assertFails(setDoc(ref(bob()), entry()));
    await assertFails(getDoc(ref(guest())));
    await assertFails(setDoc(ref(alice()), entry({ progress: 1.5 })));
    await assertFails(setDoc(ref(alice()), entry({ language: 'fr' })));
    await assertFails(setDoc(ref(alice()), entry({ secret: true })));
    await assertFails(setDoc(doc(alice(), 'users/alice/history/other'), entry()));
    // A stale update from an offline device can't move readAt backwards.
    await assertFails(setDoc(ref(alice()), entry({ readAt: at(Date.now() - 3_600_000), progress: 0.1 })));
    await assertSucceeds(setDoc(ref(alice()), entry({ readAt: at(Date.now()), progress: 0.8 })));
    // No dates from the future.
    await assertFails(setDoc(ref(alice()), entry({ readAt: at(Date.now() + 3_600_000) })));
    await assertSucceeds(deleteDoc(ref(alice())));
  });
});

describe('feedback (v2.0)', () => {
  const report = (overrides = {}) => ({
    articleId: 'live', articleTitle: 'Live', kind: 'mistake', message: 'Wrong date.', language: 'en',
    status: 'new', createdAt: serverTimestamp(), ...overrides,
  });

  test('anyone can send a well-formed report; nobody outside staff reads it', async () => {
    await assertSucceeds(setDoc(doc(guest(), 'feedback/r1'), report()));
    await assertSucceeds(setDoc(doc(alice(), 'feedback/r2'), report({ kind: 'picture', message: '' })));
    await assertFails(setDoc(doc(guest(), 'feedback/r3'), report({ kind: 'spam' })));
    await assertFails(setDoc(doc(guest(), 'feedback/r4'), report({ message: 'x'.repeat(501) })));
    await assertFails(setDoc(doc(guest(), 'feedback/r5'), report({ email: 'kid@example.com' })));
    await assertFails(setDoc(doc(guest(), 'feedback/r6'), report({ status: 'resolved' })));
    await assertFails(getDoc(doc(guest(), 'feedback/r1')));
    await assertFails(getDoc(doc(alice(), 'feedback/r2')));
    await assertSucceeds(getDoc(doc(editor(), 'feedback/r1')));
  });

  test('staff change only the status and note, stamped; admins delete', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'feedback/r1'), { ...report(), createdAt: new Date() });
    });
    await assertSucceeds(updateDoc(doc(editor(), 'feedback/r1'), { status: 'resolved', note: 'Fixed', handledBy: 'ed', handledAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(editor(), 'feedback/r1'), { message: 'changed', handledBy: 'ed', handledAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(editor(), 'feedback/r1'), { status: 'resolved', handledBy: 'someone', handledAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(alice(), 'feedback/r1'), { status: 'dismissed', handledBy: 'alice', handledAt: serverTimestamp() }));
    await assertFails(deleteDoc(doc(editor(), 'feedback/r1')));
    await assertSucceeds(deleteDoc(doc(admin(), 'feedback/r1')));
  });
});

describe('CMS operations (v2.0)', () => {
  test('editors record article revisions as themselves; nobody edits them', async () => {
    const rev = (uid) => ({ snapshot: { title: { en: 'Draft' } }, action: 'save', by: uid, at: serverTimestamp() });
    await assertSucceeds(setDoc(doc(editor(), 'articles/draft/revisions/r1'), rev('ed')));
    await assertFails(setDoc(doc(editor(), 'articles/draft/revisions/r2'), rev('ada')));
    await assertFails(setDoc(doc(editor(), 'articles/draft/revisions/r3'), { ...rev('ed'), extra: true }));
    await assertFails(setDoc(doc(alice(), 'articles/draft/revisions/r4'), rev('alice')));
    await assertFails(getDoc(doc(alice(), 'articles/draft/revisions/r1')));
    await assertSucceeds(getDoc(doc(editor(), 'articles/draft/revisions/r1')));
    await assertFails(updateDoc(doc(admin(), 'articles/draft/revisions/r1'), { action: 'publish' }));
    await assertFails(deleteDoc(doc(editor(), 'articles/draft/revisions/r1')));
    await assertSucceeds(deleteDoc(doc(admin(), 'articles/draft/revisions/r1')));
  });

  test('media library entries need licence data; the file cannot be swapped', async () => {
    const pic = (overrides = {}) => ({
      url: 'https://firebasestorage.googleapis.com/v0/b/x/o/pic.png', path: 'content/uploads/media/m1-pic.png',
      contentType: 'image/png', bytes: 1200, title: 'Basalt columns', alt: 'Six-sided rock columns',
      credit: '', licence: 'original', sourceUrl: '', ...by('ed'), ...overrides,
    });
    await assertSucceeds(setDoc(doc(editor(), 'media/m1'), pic()));
    await assertFails(setDoc(doc(editor(), 'media/m2'), pic({ licence: 'cc-by' })));
    await assertSucceeds(setDoc(doc(editor(), 'media/m2'), pic({ licence: 'cc-by', credit: 'Photo: A. Author, CC BY 4.0' })));
    await assertFails(setDoc(doc(editor(), 'media/m3'), pic({ licence: 'found-online' })));
    await assertFails(setDoc(doc(editor(), 'media/m4'), pic({ alt: '' })));
    await assertFails(setDoc(doc(editor(), 'media/m5'), pic({ sourceUrl: 'http://example.com' })));
    await assertFails(setDoc(doc(editor(), 'media/m6'), pic({ path: 'content/other/x.png' })));
    await assertFails(setDoc(doc(editor(), 'media/m8'), pic({ packageId: 'pkg-1' })));
    await assertFails(setDoc(doc(alice(), 'media/m7'), pic(by('alice'))));
    await assertFails(getDoc(doc(alice(), 'media/m1')));
    await assertSucceeds(updateDoc(doc(editor(), 'media/m1'), { title: 'Columns', ...by('ed') }));
    await assertFails(updateDoc(doc(editor(), 'media/m1'), { url: 'https://evil.example/x.png', ...by('ed') }));
    await assertFails(deleteDoc(doc(editor(), 'media/m1')));
    await assertSucceeds(deleteDoc(doc(admin(), 'media/m1')));
    // Pictures the importer recorded can be corrected, but stay the package's.
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'media/pkg-1--rainbow'), pic({ path: 'content/pkg-1/images/rainbow.png', packageId: 'pkg-1' }));
    });
    await assertSucceeds(updateDoc(doc(editor(), 'media/pkg-1--rainbow'), { credit: 'Illustration: Pocket', ...by('ed') }));
    await assertFails(updateDoc(doc(editor(), 'media/pkg-1--rainbow'), { packageId: 'other', ...by('ed') }));
  });

  test('home sections are admin-only; daily counts are staff-only', async () => {
    const choice = { featuredId: 'live', editorsPickIds: ['live'] };
    await assertFails(setDoc(doc(editor(), 'config/explore'), { ...choice, ...by('ed') }));
    await assertSucceeds(setDoc(doc(admin(), 'config/explore'), { ...choice, ...by('ada') }));
    await assertFails(getDocs(collection(guest(), 'stats/daily/days')));
    await assertSucceeds(getDocs(collection(editor(), 'stats/daily/days')));
    await assertFails(getDocs(collection(editor(), 'adminAudit')));
    await assertSucceeds(getDocs(collection(admin(), 'adminAudit')));
  });
});

describe('History for other content (v2.2)', () => {
  test('quizzes, paths and collections keep revisions; other collections do not', async () => {
    const rev = (uid) => ({ snapshot: { title: 'Q' }, action: 'save', by: uid, at: serverTimestamp() });
    for (const col of ['quizzes', 'paths', 'collections', 'answers', 'fieldGuides']) {
      await assertSucceeds(setDoc(doc(editor(), `${col}/x/revisions/r1`), rev('ed')));
      await assertSucceeds(getDoc(doc(editor(), `${col}/x/revisions/r1`)));
      await assertFails(getDoc(doc(alice(), `${col}/x/revisions/r1`)));
      await assertFails(setDoc(doc(editor(), `${col}/x/revisions/r2`), rev('ada')));
      await assertFails(updateDoc(doc(admin(), `${col}/x/revisions/r1`), { action: 'publish' }));
    }
    await assertFails(setDoc(doc(editor(), 'users/ed/revisions/r1'), rev('ed')));
    await assertFails(setDoc(doc(editor(), 'categories/earth/revisions/r1'), rev('ed')));
  });
});

describe('Data migrations (v2.2)', () => {
  test('the schema record is for staff eyes only and written by the Admin SDK', async () => {
    await assertFails(getDoc(doc(guest(), 'config/schema')));
    await assertFails(getDoc(doc(alice(), 'config/schema')));
    await assertSucceeds(getDoc(doc(editor(), 'config/schema')));
    await assertFails(setDoc(doc(admin(), 'config/schema'), { version: 99 }));
  });
});
