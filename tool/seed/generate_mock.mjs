#!/usr/bin/env node
// Generates tool/seed/mock_content.json: DEV-ONLY mock data that fills the app
// out and exercises edge cases. Deterministic: re-running gives the same file.
//
//   node generate_mock.mjs
//
// Every id starts with "mock-" and every mock doc carries `mock: true`, so
// `node seed.mjs --clean-mock` can remove them. Text is clearly placeholder:
// nothing here is presented as a real fact. Curated sample content stays in
// content.json.

import { writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));

// Small deterministic PRNG (mulberry32) so output is stable.
let seed = 20261203;
const rand = () => {
  seed |= 0; seed = (seed + 0x6d2b79f5) | 0;
  let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};
const pick = (xs) => xs[Math.floor(rand() * xs.length)];
const slug = (s) => s.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '')
  .replace(/đ/g, 'd').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

// Same rules as the app's SearchQuery: lower case, singular-ish, no stop words.
const STOP = new Set(['a', 'an', 'the', 'of', 'and', 'in', 'on', 'to', 'for']);
const singular = (w) => {
  if (w.length <= 3 || /(ss|us|is)$/.test(w)) return w;
  if (/ies$/.test(w) && w.length > 4) return w.slice(0, -3) + 'y';
  if (/(oes|ches|shes|sses|xes|zes)$/.test(w)) return w.slice(0, -2);
  if (w.endsWith('s')) return w.slice(0, -1);
  return w;
};
const terms = (...texts) => [...new Set(texts.join(' ').toLowerCase()
  .split(/[^\p{L}\p{N}]+/u).filter((w) => w && !STOP.has(w)).map(singular))];

const TOPICS = {
  space: ['Mars', 'Jupiter', 'The Moon', 'Comets', 'Black holes', 'Stars', 'Astronauts'],
  earth: ['Earthquakes', 'Glaciers', 'Deserts', 'Rivers', 'Weather', 'Caves'],
  'living-world': ['Penguins', 'Rainforests', 'Sharks', 'Butterflies', 'Mushrooms', 'Elephants', 'Coral reefs', 'Octopuses'],
  'human-body': ['Bones', 'Lungs', 'The brain', 'Teeth', 'Muscles'],
  history: ['Ancient Rome', 'The Silk Road', 'Vikings', 'The printing press', 'Ancient China', 'Castles'],
  science: ['Electricity', 'Light', 'Sound', 'Gravity', 'Robots'],
};

const SENTENCES = [
  'This paragraph is placeholder text for testing how longer passages wrap on small screens.',
  'Mock articles like this one help check spacing, scrolling and the reading-level switch.',
  'Real content will replace this once an editor has written and reviewed it.',
  'Use this text to see how the layout behaves with a few sentences in a row.',
  'Nothing in this mock article is meant to be read as a real fact.',
  'Developers can search for this topic by name to test search ranking.',
];
const para = (n) => Array.from({ length: n }, () => pick(SENTENCES)).join(' ');

const MOCK_GLOSSARY = [
  { term: 'placeholder', definition: 'Text that stands in for real content while an app is being built.' },
  { term: 'mock', definition: 'Pretend data used for testing, not real information.' },
];

function article(id, title, categoryId, opts = {}) {
  const sectionCount = opts.sections ?? 2 + Math.floor(rand() * 2);
  const junior = opts.junior ?? rand() < 0.6;
  const sections = Array.from({ length: sectionCount }, (_, i) => ({
    heading: opts.headings?.[i] ?? ['Overview', 'Up close', 'Did you know?', 'Fun to try'][i % 4] + (i >= 4 ? ` ${i + 1}` : ''),
    body: `${i === 0 ? `This mock placeholder article is about ${title}. ` : ''}${para(2 + Math.floor(rand() * 3))}`,
    ...(junior ? { juniorBody: `Short mock text about ${title} for younger readers. ${pick(SENTENCES)}` } : {}),
  }));
  const doc = {
    id,
    mock: true,
    title,
    categoryId,
    status: opts.status ?? 'published',
    readingMinutes: Math.max(1, Math.round(sectionCount * 0.8)),
    summary: `Mock article about ${title}, used to test layouts, search and navigation in the dev app.`,
    ...(junior ? { juniorSummary: `A short mock summary about ${title} for younger readers.` } : {}),
    hero: opts.noHero ? undefined : {
      imageUrl: opts.imageUrl ?? null,
      altText: `Placeholder illustration for ${title}`,
      labels: Array.from({ length: opts.labels ?? Math.floor(rand() * 4) }, (_, i) => ({
        text: `Label ${i + 1}`,
        x: Number((0.15 + rand() * 0.7).toFixed(2)),
        y: Number((0.15 + rand() * 0.7).toFixed(2)),
        detail: `Mock detail for label ${i + 1}.`,
      })),
    },
    sections,
    keyFacts: opts.bare ? [] : Array.from({ length: 2 + Math.floor(rand() * 2) }, (_, i) => ({
      label: `Mock fact ${i + 1}`, value: `Example value ${Math.floor(rand() * 900) + 100}`,
    })),
    relatedIds: [],
    sources: opts.bare ? [] : [{ title: 'Mock source (placeholder)', url: 'https://example.com/' }],
    glossary: opts.bare ? [] : MOCK_GLOSSARY,
    searchTerms: terms(title, opts.extraTerms ?? ''),
    ...(opts.reviewed ? { reviewedAt: '2026-11-20T09:00:00Z', reviewedBy: 'Mock reviewer' } : {}),
  };
  if (!doc.hero) delete doc.hero;
  return doc;
}

// --- Articles ---------------------------------------------------------------
const articles = [];
for (const [categoryId, titles] of Object.entries(TOPICS)) {
  for (const title of titles) {
    articles.push(article(`mock-${slug(title)}`, title, categoryId, { reviewed: rand() < 0.35 }));
  }
}

// Edge cases.
articles.push(
  article('mock-very-long-article', 'A very long mock article for testing the Contents sheet', 'science', {
    sections: 10,
    headings: ['Beginning', 'Second part', 'Third part', 'Fourth part', 'Fifth part', 'Sixth part',
      'Seventh part', 'Eighth part', 'Ninth part', 'The end'],
    labels: 8,
    junior: true,
    extraTerms: 'contents scrolling',
  }),
  article('mock-long-title', 'An extraordinarily long mock title that keeps going to test how headings wrap across several lines', 'history'),
  article('mock-vinh-ha-long', 'Vịnh Hạ Long', 'earth', { extraTerms: 'ha long bay vietnam' }),
  article('mock-broken-image', 'Mock article with a broken image link', 'space', {
    imageUrl: 'https://example.invalid/missing-image.png', labels: 2,
  }),
  article('mock-bare-minimum', 'Mock article with only the basics', 'living-world', {
    noHero: true, bare: true, junior: false, sections: 1,
  }),
  // Must never appear in the app (rules + queries only allow published):
  article('mock-draft-article', 'Mock draft that should stay hidden', 'space', { status: 'draft' }),
  article('mock-archived-article', 'Mock archived article that should stay hidden', 'history', { status: 'archived' }),
  article('mock-culture-draft', 'Mock culture draft', 'mock-culture', { status: 'draft' }),
);

// Related links: neighbours in the same category, plus one link to a draft
// (the app must skip it silently).
const byCategory = {};
for (const a of articles.filter((x) => x.status === 'published')) {
  (byCategory[a.categoryId] ??= []).push(a);
}
for (const a of articles) {
  const siblings = (byCategory[a.categoryId] ?? []).filter((b) => b.id !== a.id && b.keyFacts.length > 0);
  a.relatedIds = siblings.slice(0, 3).map((b) => b.id);
}
articles.find((a) => a.id === 'mock-mars').relatedIds.push('mock-draft-article');
articles.find((a) => a.id === 'mock-bare-minimum').relatedIds = [];

// --- Categories -------------------------------------------------------------
// An extra category with no published articles, to test the empty state.
const categories = [
  { id: 'mock-culture', mock: true, title: 'Culture (mock, empty)', description: 'Mock category with no published topics, to test the empty state.', icon: 'culture', accent: '#8E4FB0', order: 99 },
];

// --- Quizzes ----------------------------------------------------------------
const published = articles.filter((a) => a.status === 'published' && a.id.startsWith('mock-') && !a.id.includes('long'));
const question = (a, i) => ({
  prompt: `Mock question ${i + 1}: which topic is this mock question about?`,
  options: [a.title, ...published.filter((b) => b.id !== a.id).sort(() => rand() - 0.5).slice(0, 3).map((b) => b.title)]
    .sort(() => rand() - 0.5),
  correctIndex: -1, // filled below
  explanation: `This mock question points to the mock article “${a.title}”.`,
  articleId: a.id,
});
const makeQuiz = (id, title, categoryId, n, extra = {}) => {
  const pool = published.filter((a) => !categoryId || a.categoryId === categoryId);
  const questions = Array.from({ length: n }, (_, i) => {
    const a = pool[i % pool.length];
    const q = question(a, i);
    q.correctIndex = q.options.indexOf(a.title);
    return q;
  });
  return { id, mock: true, title, description: `Mock quiz with ${n} questions.`, categoryId: categoryId ?? null, status: 'published', order: 100 + Number(extra.order ?? 0), questions, ...extra };
};
const quizzes = [
  makeQuiz('mock-quiz-space', 'Mock quiz: Space', 'space', 5, { order: 1 }),
  makeQuiz('mock-quiz-living', 'Mock quiz: Living world', 'living-world', 6, { order: 2 }),
  makeQuiz('mock-quiz-marathon', 'Mock quiz: Ten-question marathon', null, 10, { order: 3 }),
  makeQuiz('mock-quiz-history', 'Mock quiz: History', 'history', 4, { order: 4 }),
];
// One quiz with a broken question: the app must drop it and show the rest.
const broken = makeQuiz('mock-quiz-broken', 'Mock quiz with one broken question', 'science', 3, { order: 5 });
broken.questions.push({
  prompt: 'Mock broken question (answer index out of range, should be hidden)',
  options: ['Only option'], correctIndex: 4, _invalidOnPurpose: true,
});
quizzes.push(broken);
// A draft quiz that must stay hidden.
quizzes.push(makeQuiz('mock-quiz-draft', 'Mock draft quiz (hidden)', 'earth', 3, { order: 6, status: 'draft' }));

// --- Daily schedule: the next 14 days ---------------------------------------
const start = new Date(Date.UTC(2026, 11, 3));
const daily = Array.from({ length: 14 }, (_, i) => {
  const d = new Date(start); d.setUTCDate(start.getUTCDate() + i);
  const date = d.toISOString().slice(0, 10);
  const a = published[(i * 7) % published.length];
  const q = quizzes[i % 4];
  if (i === 3) return { date, mock: true, articleId: 'mock-draft-article', hook: 'Should fall back: draft' };
  if (i === 6) return { date, mock: true, quizId: q.id, questionIndex: 0 };
  return { date, mock: true, articleId: a.id, hook: `Mock hook for ${a.title}.`, quizId: q.id, questionIndex: i % q.questions.length };
});

// Timeline and map test data (v2.2): a separate generator so adding it
// leaves everything above unchanged. Mock dates and places are random and
// labelled as such; they are not real facts.
let seed2 = 20261210;
const rand2 = () => {
  seed2 |= 0; seed2 = (seed2 + 0x6d2b79f5) | 0;
  let t = Math.imul(seed2 ^ (seed2 >>> 15), 1 | seed2);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};
for (const a of articles) {
  if (a.status !== 'published') continue;
  if (a.categoryId === 'history' || (a.categoryId === 'science' && rand2() < 0.6)) {
    const start = Math.round(-3000 + rand2() * 5000);
    const span = rand2() < 0.4 ? Math.round(10 + rand2() * 300) : null;
    a.when = {
      start,
      ...(span ? { end: start + span } : {}),
      label: `Mock date (${start < 0 ? `${-start} BCE` : start})`,
    };
  }
  if (['earth', 'living-world', 'history'].includes(a.categoryId) && rand2() < 0.8) {
    a.place = {
      lat: Math.round((-55 + rand2() * 125) * 1000) / 1000,
      lng: Math.round((-170 + rand2() * 340) * 1000) / 1000,
      label: 'Mock place',
    };
  }
}
// Edge cases: a place at the date line and a far-north one.
const at = (id) => articles.find((a) => a.id === id);
at('mock-vinh-ha-long').place = { lat: 20.91, lng: 107.18, label: 'Quảng Ninh, Vietnam' };
at('mock-long-title').when = { start: 1450, end: 1455, label: 'Mock date range with a long label that should wrap' };

const out = {
  _note: 'DEV-ONLY mock data generated by generate_mock.mjs. Placeholder text, not real facts. Seed with: node seed.mjs --project pocketencyclopedia-dev --with-mock',
  categories, articles, quizzes, daily,
};
await writeFile(join(here, 'mock_content.json'), JSON.stringify(out, null, 2) + '\n');
console.log(`mock_content.json: ${categories.length} categories, ${articles.length} articles ` +
  `(${articles.filter((a) => a.status === 'published').length} published), ${quizzes.length} quizzes, ${daily.length} days`);
