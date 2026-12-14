#!/usr/bin/env node
// Seeds editorial content into Firestore with the Admin SDK (bypasses rules,
// which deny all client writes to content).
//
//   cd tool/seed && npm install
//   node seed.mjs --dry-run                       # validate content.json only
//   FIRESTORE_EMULATOR_HOST=localhost:8080 node seed.mjs --project demo-encyclopedia
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node seed.mjs --project <dev-project-id>
//
// Dev-only mock data (mock_content.json, from generate_mock.mjs):
//   node seed.mjs --project pocketencyclopedia-dev --with-mock   # curated + mock
//   node seed.mjs --project pocketencyclopedia-dev --clean-mock  # delete all mock docs
//   node seed.mjs --dry-run --with-mock                         # validate both files
//
// Refuses to write to a project whose id doesn't look like dev/demo unless
// --allow-prod is passed. Mock data is NEVER written to such a project, even
// with --allow-prod.

import { readFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
const flag = (name) => args.includes(`--${name}`);
const option = (name) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : undefined;
};

const here = dirname(fileURLToPath(import.meta.url));
const withMock = flag('with-mock');
const cleanMock = flag('clean-mock');
const content = JSON.parse(await readFile(join(here, 'content.json'), 'utf8'));

if (withMock) {
  const mock = JSON.parse(await readFile(join(here, 'mock_content.json'), 'utf8'));
  for (const key of ['categories', 'articles', 'quizzes', 'daily']) {
    content[key] = [...(content[key] ?? []), ...(mock[key] ?? [])];
  }
  // Curated days win over mock days on the same date.
  const seen = new Set();
  content.daily = content.daily.filter((d) => !seen.has(d.date) && seen.add(d.date));
}

const errors = validate(content);
if (errors.length) {
  console.error(`content${withMock ? ' + mock' : ''} has ${errors.length} problem(s):`);
  for (const e of errors) console.error(`  - ${e}`);
  process.exit(1);
}
const { categories, articles, quizzes, daily = [], fieldGuides = [], answers = [], paths = [], collections = [], explore = null } = content;
console.log(
  `${withMock ? 'content.json + mock_content.json' : 'content.json'} OK: ${categories.length} categories, ${collections.length} collections, ` +
    `${articles.length} articles, ${quizzes.length} quizzes, ${daily.length} scheduled days, ` +
    `${fieldGuides.length} field guides, ${answers.length} answers, ${paths.length} paths`,
);
if (flag('dry-run')) process.exit(0);

const projectId = option('project');
if (!projectId) {
  console.error('Pass --project <id>.');
  process.exit(1);
}
const usingEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
const looksLikeDev = usingEmulator || /(dev|demo|staging|test)/i.test(projectId);
if ((withMock || cleanMock) && !looksLikeDev) {
  console.error(`Refusing to touch mock data in "${projectId}": mock data is dev-only.`);
  process.exit(1);
}
if (!looksLikeDev && !flag('allow-prod')) {
  console.error(`Refusing to seed "${projectId}" (looks like production). Pass --allow-prod to override.`);
  process.exit(1);
}

const { initializeApp, applicationDefault } = await import('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } = await import('firebase-admin/firestore');

initializeApp(usingEmulator ? { projectId } : { projectId, credential: applicationDefault() });
const db = getFirestore();

if (cleanMock) {
  let removed = 0;
  for (const col of ['categories', 'articles', 'quizzes', 'daily', 'fieldGuides', 'answers', 'paths', 'collections']) {
    const snap = await db.collection(col).where('mock', '==', true).get();
    for (let i = 0; i < snap.docs.length; i += 400) {
      const del = db.batch();
      snap.docs.slice(i, i + 400).forEach((d) => del.delete(d.ref));
      await del.commit();
    }
    removed += snap.size;
  }
  console.log(`Removed ${removed} mock docs from ${projectId}${usingEmulator ? ' (emulator)' : ''}.`);
  process.exit(0);
}

const batch = db.batch();

for (const { id, ...data } of categories) {
  batch.set(db.collection('categories').doc(id), data);
}
for (const { id, ...data } of articles) {
  batch.set(db.collection('articles').doc(id), {
    ...data,
    publishedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
    updatedBy: 'seed',
    // Curated content is reviewed by an editor, never by this script. Only
    // mock docs may carry a (fake) review date, to show the badge in dev.
    reviewedAt: data.mock && data.reviewedAt ? Timestamp.fromDate(new Date(data.reviewedAt)) : null,
    reviewedBy: data.mock ? (data.reviewedBy ?? null) : null,
  });
}
for (const { id, ...data } of quizzes) {
  batch.set(db.collection('quizzes').doc(id), data);
}

for (const { date, ...data } of daily) {
  batch.set(db.collection('daily').doc(date), data);
}
for (const { id, ...data } of [...answers.map((a) => ({ ...a, _col: 'answers' })), ...paths.map((p) => ({ ...p, _col: 'paths' }))]) {
  const { _col, ...doc } = data;
  batch.set(db.collection(_col).doc(id), {
    ...doc,
    publishedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
}
for (const { id, ...data } of collections) {
  batch.set(db.collection('collections').doc(id), {
    ...data,
    publishedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
    updatedBy: 'seed',
  });
}
for (const { id, ...data } of fieldGuides) {
  batch.set(db.collection('fieldGuides').doc(id), {
    ...data,
    publishedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
}

// Explore tab: featured article and editors' picks (Admin → Home sections).
if (explore) {
  batch.set(db.collection('config').doc('explore'), {
    featuredId: explore.featuredId ?? null,
    editorsPickIds: explore.editorsPickIds ?? [],
    updatedAt: FieldValue.serverTimestamp(),
    updatedBy: 'seed',
  });
}

await batch.commit();
console.log(`Seeded ${projectId}${usingEmulator ? ' (emulator)' : ''}.`);

function validate({ categories = [], articles = [], quizzes = [], daily = [], fieldGuides = [], answers = [], paths = [], collections = [], explore = null }) {
  const out = [];
  const catIds = new Set(categories.map((c) => c.id));
  const articleIds = new Set(articles.map((a) => a.id));
  const icons = new Set(['space', 'earth', 'living_world', 'human_body', 'history', 'science', 'culture', 'other']);

  for (const c of categories) {
    if (!icons.has(c.icon)) out.push(`category ${c.id}: unknown icon "${c.icon}"`);
    if (!/^#[0-9a-f]{6}$/i.test(c.accent)) out.push(`category ${c.id}: accent must be #RRGGBB`);
    if (c.parentId !== undefined) {
      const parent = categories.find((p) => p.id === c.parentId);
      if (!parent || c.parentId === c.id) out.push(`category ${c.id}: unknown parent ${c.parentId}`);
      else if (parent.parentId) out.push(`category ${c.id}: sub-subjects go one level deep (${c.parentId} is itself a sub-subject)`);
    }
  }
  for (const a of articles) {
    const where = `article ${a.id}`;
    if (!catIds.has(a.categoryId)) out.push(`${where}: unknown category ${a.categoryId}`);
    if (!['draft', 'published', 'archived'].includes(a.status)) out.push(`${where}: bad status`);
    if (a.when !== undefined) {
      const { start, end } = a.when ?? {};
      if (!Number.isInteger(start)) out.push(`${where}: when.start must be a whole year (negative for BCE)`);
      if (end !== undefined && (!Number.isInteger(end) || end < start)) out.push(`${where}: when.end must be a year after start`);
    }
    if (a.connections !== undefined) {
      const types = ['partOf', 'includes', 'causes', 'causedBy', 'influenced', 'influencedBy', 'createdBy', 'created', 'locatedIn', 'locationOf', 'relatedTo'];
      for (const c of a.connections) {
        if (!types.includes(c.type)) out.push(`${where}: unknown connection type ${c.type}`);
        if (!articleIds.has(c.articleId) || c.articleId === a.id) out.push(`${where}: connection to unknown article ${c.articleId}`);
      }
      const ids = [...new Set(a.connections.map((c) => c.articleId))].sort();
      if (JSON.stringify([...(a.connectionIds ?? [])].sort()) !== JSON.stringify(ids)) {
        out.push(`${where}: connectionIds must list each connected article once`);
      }
    }
    if (a.place !== undefined) {
      const { lat, lng } = a.place ?? {};
      if (typeof lat !== 'number' || Math.abs(lat) > 90 || typeof lng !== 'number' || Math.abs(lng) > 180) {
        out.push(`${where}: place needs lat (-90…90) and lng (-180…180)`);
      }
    }
    for (const r of a.relatedIds ?? []) {
      if (!articleIds.has(r)) out.push(`${where}: related id "${r}" not found`);
      if (r === a.id) out.push(`${where}: relates to itself`);
    }
    for (const l of a.hero?.labels ?? []) {
      if (!(l.x >= 0 && l.x <= 1 && l.y >= 0 && l.y <= 1)) out.push(`${where}: label "${l.text}" outside 0–1`);
    }
    if (a.hero && !a.hero.altText) out.push(`${where}: hero needs altText`);
    const terms = a.searchTerms ?? [];
    if (!terms.length) out.push(`${where}: no searchTerms`);
    for (const t of terms) {
      if (t !== t.toLowerCase() || /\s/.test(t)) out.push(`${where}: search term "${t}" must be one lower-case word`);
    }
    if (terms.length > 40) out.push(`${where}: keep searchTerms under 40`);

    // Reading levels and glossary (see docs/specs/v1.1-reading-levels.md).
    const text = (a.sections ?? []).flatMap((s) => [s.body, s.juniorBody ?? '']).join('\n');
    for (const g of a.glossary ?? []) {
      const escaped = g.term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      const re = new RegExp(`(?<![\\p{L}\\p{N}])${escaped}(?![\\p{L}\\p{N}])`, 'iu');
      if (!re.test(text)) out.push(`${where}: glossary term "${g.term}" never appears in a section`);
      if (!g.definition) out.push(`${where}: glossary term "${g.term}" has no definition`);
    }
    if (a.juniorSummary !== undefined && !a.juniorSummary) out.push(`${where}: empty juniorSummary`);

    // v2.0: kinds, citations and blocks (docs/specs/v2.0-richer-articles.md).
    const kinds = ['article', 'person', 'place', 'event', 'concept', 'organization', 'species'];
    if (a.contentType !== undefined && !kinds.includes(a.contentType)) out.push(`${where}: unknown contentType "${a.contentType}"`);
    const sourceIds = new Set((a.sources ?? []).map((src) => src.id).filter(Boolean));
    for (const m of text.matchAll(/\[\^([A-Za-z0-9_-]{1,40})\]/g)) {
      if (!sourceIds.has(m[1])) out.push(`${where}: citation [^${m[1]}] names no source`);
    }
    for (const [si, sec] of (a.sections ?? []).entries()) {
      for (const [bi, blk] of (sec.blocks ?? []).entries()) {
        const bw = `${where} section ${si + 1} block ${bi + 1}`;
        const ok = {
          quote: () => !!blk.text,
          callout: () => !!blk.text && ['info', 'tip', 'warning'].includes(blk.tone ?? 'info'),
          list: () => Array.isArray(blk.items) && blk.items.length > 0,
          infobox: () => Array.isArray(blk.items) && blk.items.every((i) => i.label && i.value),
          table: () => Array.isArray(blk.columns) && Array.isArray(blk.rows) && blk.rows.length > 0
            && blk.rows.every((r) => Array.isArray(r.cells) && r.cells.length === blk.columns.length),
          timeline: () => Array.isArray(blk.items) && blk.items.every((i) => i.date && i.title),
        }[blk.type];
        if (!ok) out.push(`${bw}: unknown block type "${blk.type}"`);
        else if (!ok()) out.push(`${bw}: incomplete ${blk.type}`);
        if (!blk.id) out.push(`${bw}: no id`);
      }
    }
  }
  for (const day of daily) {
    const where = `daily ${day.date}`;
    if (!/^\d{4}-\d{2}-\d{2}$/.test(day.date ?? '')) out.push(`${where}: date must be yyyy-MM-dd`);
    if (day.articleId && !articleIds.has(day.articleId)) out.push(`${where}: article "${day.articleId}" not found`);
    const quiz = quizzes.find((q) => q.id === day.quizId);
    if (day.quizId && !quiz) out.push(`${where}: quiz "${day.quizId}" not found`);
    if (quiz && !(day.questionIndex >= 0 && day.questionIndex < quiz.questions.length)) {
      out.push(`${where}: questionIndex out of range`);
    }
  }
  const published = new Set(articles.filter((a) => a.status === 'published').map((a) => a.id));
  for (const g of fieldGuides) {
    const where = `field guide ${g.id}`;
    if (!g.title) out.push(`${where}: no title`);
    if (!Array.isArray(g.articleIds) || g.articleIds.length === 0) out.push(`${where}: no articles`);
    for (const id of g.articleIds ?? []) {
      if (!published.has(id)) out.push(`${where}: article "${id}" not found or not published`);
    }
    if (!Number.isInteger(g.version) || g.version < 1) out.push(`${where}: version must be a whole number from 1`);
  }
  for (const a of answers) {
    const where = `answer ${a.id}`;
    if (!a.question || !a.answer) out.push(`${where}: question and answer are required`);
    if ((a.answer ?? '').length > 400) out.push(`${where}: answer longer than 400 characters`);
    if (!published.has(a.articleId)) out.push(`${where}: article "${a.articleId}" not found or not published`);
    if (!Array.isArray(a.searchTerms) || a.searchTerms.length < 2) out.push(`${where}: needs at least two searchTerms`);
  }
  const quizIds = new Set(quizzes.map((q) => q.id));
  for (const p of paths) {
    const where = `path ${p.id}`;
    if (!p.title) out.push(`${where}: no title`);
    if (!Array.isArray(p.steps) || p.steps.length < 2) out.push(`${where}: needs at least two steps`);
    for (const st of p.steps ?? []) {
      if (!published.has(st.articleId)) out.push(`${where}: article "${st.articleId}" not found or not published`);
    }
    if (p.categoryId && !catIds.has(p.categoryId)) out.push(`${where}: unknown category`);
    if (p.quizId && !quizIds.has(p.quizId)) out.push(`${where}: quiz "${p.quizId}" not found`);
  }
  for (const q of quizzes) {
    if (q.categoryId && !catIds.has(q.categoryId)) out.push(`quiz ${q.id}: unknown category`);
    q.questions.forEach((qq, i) => {
      const where = `quiz ${q.id} Q${i + 1}`;
      if (!qq._invalidOnPurpose && !(qq.correctIndex >= 0 && qq.correctIndex < qq.options.length)) {
        out.push(`${where}: correctIndex out of range`);
      }
      if (qq.articleId && !articleIds.has(qq.articleId)) out.push(`${where}: article "${qq.articleId}" not found`);
    });
  }
  for (const c of collections) {
    const where = `collection ${c.id}`;
    const pub = new Set(articles.filter((a) => a.status === 'published').map((a) => a.id));
    if (!c.title) out.push(`${where}: no title`);
    if (!Array.isArray(c.articleIds) || c.articleIds.length === 0) out.push(`${where}: no articles`);
    if ((c.articleIds ?? []).length > 30) out.push(`${where}: at most 30 articles`);
    for (const id of c.articleIds ?? []) {
      if (!pub.has(id)) out.push(`${where}: article "${id}" not found or not published`);
    }
  }
  if (explore) {
    const pub = new Set(articles.filter((a) => a.status === 'published').map((a) => a.id));
    for (const id of [explore.featuredId, ...(explore.editorsPickIds ?? [])].filter(Boolean)) {
      if (!pub.has(id)) out.push(`explore: article "${id}" not found or not published`);
    }
  }
  return out;
}
