#!/usr/bin/env node
// Seeds editorial content into Firestore with the Admin SDK (bypasses rules,
// which deny all client writes to content).
//
//   cd tool/seed && npm install
//   node seed.mjs --dry-run                       # validate content.json only
//   FIRESTORE_EMULATOR_HOST=localhost:8080 node seed.mjs --project demo-encyclopedia
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node seed.mjs --project <dev-project-id>
//
// Refuses to write to a project whose id doesn't look like dev/demo unless
// --allow-prod is passed.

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
const content = JSON.parse(await readFile(join(here, 'content.json'), 'utf8'));

const errors = validate(content);
if (errors.length) {
  console.error(`content.json has ${errors.length} problem(s):`);
  for (const e of errors) console.error(`  - ${e}`);
  process.exit(1);
}
const { categories, articles, quizzes, daily = [] } = content;
console.log(
  `content.json OK: ${categories.length} categories, ${articles.length} articles, ${quizzes.length} quizzes, ${daily.length} scheduled days`,
);
if (flag('dry-run')) process.exit(0);

const projectId = option('project');
if (!projectId) {
  console.error('Pass --project <id>.');
  process.exit(1);
}
const usingEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
if (!usingEmulator && !/(dev|demo|staging|test)/i.test(projectId) && !flag('allow-prod')) {
  console.error(`Refusing to seed "${projectId}" (looks like production). Pass --allow-prod to override.`);
  process.exit(1);
}

const { initializeApp, applicationDefault } = await import('firebase-admin/app');
const { getFirestore, FieldValue } = await import('firebase-admin/firestore');

initializeApp(usingEmulator ? { projectId } : { projectId, credential: applicationDefault() });
const db = getFirestore();
const batch = db.batch();

for (const { id, ...data } of categories) {
  batch.set(db.collection('categories').doc(id), data);
}
for (const { id, ...data } of articles) {
  batch.set(db.collection('articles').doc(id), {
    ...data,
    publishedAt: FieldValue.serverTimestamp(),
    // Set by an editor after fact-checking — never by this script.
    reviewedAt: null,
    reviewedBy: null,
  });
}
for (const { id, ...data } of quizzes) {
  batch.set(db.collection('quizzes').doc(id), data);
}

for (const { date, ...data } of daily) {
  batch.set(db.collection('daily').doc(date), data);
}

await batch.commit();
console.log(`Seeded ${projectId}${usingEmulator ? ' (emulator)' : ''}.`);

function validate({ categories = [], articles = [], quizzes = [], daily = [] }) {
  const out = [];
  const catIds = new Set(categories.map((c) => c.id));
  const articleIds = new Set(articles.map((a) => a.id));
  const icons = new Set(['space', 'earth', 'living_world', 'human_body', 'history', 'science', 'culture', 'other']);

  for (const c of categories) {
    if (!icons.has(c.icon)) out.push(`category ${c.id}: unknown icon "${c.icon}"`);
    if (!/^#[0-9a-f]{6}$/i.test(c.accent)) out.push(`category ${c.id}: accent must be #RRGGBB`);
  }
  for (const a of articles) {
    const where = `article ${a.id}`;
    if (!catIds.has(a.categoryId)) out.push(`${where}: unknown category ${a.categoryId}`);
    if (!['draft', 'published', 'archived'].includes(a.status)) out.push(`${where}: bad status`);
    for (const r of a.relatedIds ?? []) {
      if (!articleIds.has(r)) out.push(`${where}: related id "${r}" not found`);
      if (r === a.id) out.push(`${where}: relates to itself`);
    }
    for (const l of a.hero?.labels ?? []) {
      if (!(l.x >= 0 && l.x <= 1 && l.y >= 0 && l.y <= 1)) out.push(`${where}: label "${l.text}" outside 0–1`);
    }
    if (!a.hero?.altText) out.push(`${where}: hero needs altText`);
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
  for (const q of quizzes) {
    if (q.categoryId && !catIds.has(q.categoryId)) out.push(`quiz ${q.id}: unknown category`);
    q.questions.forEach((qq, i) => {
      const where = `quiz ${q.id} Q${i + 1}`;
      if (!(qq.correctIndex >= 0 && qq.correctIndex < qq.options.length)) out.push(`${where}: correctIndex out of range`);
      if (qq.articleId && !articleIds.has(qq.articleId)) out.push(`${where}: article "${qq.articleId}" not found`);
    });
  }
  return out;
}
