import assert from 'node:assert/strict';
import { cpSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { after, describe, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { loadPackage, searchTerms, toFirestoreDocs, validatePackage } from '../lib.mjs';

const EXAMPLE = join(dirname(fileURLToPath(import.meta.url)), '..', 'example');
const temps = [];
after(() => temps.forEach((d) => rmSync(d, { recursive: true, force: true })));

/** Copy of the example with one file changed by `edit(json)`. */
function variant(file, edit) {
  const dir = mkdtempSync(join(tmpdir(), 'pkg-'));
  temps.push(dir);
  cpSync(EXAMPLE, dir, { recursive: true });
  const path = join(dir, file);
  const json = JSON.parse(readFileSync(path, 'utf8'));
  edit(json);
  writeFileSync(path, JSON.stringify(json));
  return loadPackage(dir);
}
const errorsOf = (pkg, opts) => validatePackage(pkg, opts).errors.join('\n');

describe('validatePackage', () => {
  test('the example package is valid', () => {
    const { errors, warnings } = validatePackage(loadPackage(EXAMPLE));
    assert.deepEqual(errors, []);
    assert.deepEqual(warnings, []);
  });

  test('catches common mistakes with clear messages', () => {
    const cases = [
      ['manifest.json', (m) => { m.packageId = 'Bad ID'; }, /packageId/],
      ['manifest.json', (m) => { m.languages = ['vi']; }, /must include "en"/],
      ['manifest.json', (m) => { delete m.source.creditLine; }, /creditLine: missing/],
      ['articles/rainbows.json', (a) => { a.categoryId = 'nope'; }, /unknown category "nope"/],
      ['articles/rainbows.json', (a) => { a.hero.image = 'images/missing.png'; }, /not found/],
      ['articles/rainbows.json', (a) => { a.hero.image = '../../secret.png'; }, /inside the package/],
      ['articles/rainbows.json', (a) => { a.hero.labels[0].x = 1.4; }, /x and y must be 0–1/],
      ['articles/rainbows.json', (a) => { a.glossary[0].term.en = 'prism'; }, /"prism" never appears in the en/],
      ['articles/rainbows.json', (a) => { a.title.fr = 'Arc-en-ciel'; }, /language "fr" is not in manifest.languages/],
      ['articles/rainbows.json', (a) => { a.sections = []; }, /at least one section/],
      ['articles/rainbows.json', (a) => { a.status = 'live'; }, /draft, published or archived/],
      ['articles/clouds.json', (a) => { a.id = 'rainbows'; }, /duplicate id "rainbows"/],
      ['quizzes/weather-basics.json', (q) => { q.questions[0].correctIndex = 3; }, /correctIndex/],
      ['categories.json', (c) => { c[0].icon = 'cloud'; }, /icon: one of/],
    ];
    for (const [file, edit, pattern] of cases) {
      assert.match(errorsOf(variant(file, edit)), pattern, `${file}: expected ${pattern}`);
    }
  });

  test('missing translations warn but do not fail', () => {
    const pkg = variant('articles/clouds.json', (a) => { delete a.summary.vi; });
    const { errors, warnings } = validatePackage(pkg);
    assert.deepEqual(errors, []);
    assert.match(warnings.join('\n'), /summary: no "vi" translation/);
  });

  test('existing categories can be allowed explicitly', () => {
    const pkg = variant('articles/rainbows.json', (a) => { a.categoryId = 'earth'; });
    assert.match(errorsOf(pkg), /unknown category "earth"/);
    assert.equal(errorsOf(pkg, { allowExistingCategories: true }), '');
  });
});

describe('toFirestoreDocs', () => {
  const pkg = loadPackage(EXAMPLE);

  test('English in the main fields, Vietnamese under i18n.vi, credit from the manifest', () => {
    const { articles, source } = toFirestoreDocs(pkg, { imageUrls: { 'images/rainbow.png': 'https://img' } });
    const r = articles.find((a) => a.id === 'rainbows').data;
    assert.equal(r.title, 'Rainbows');
    assert.equal(r.i18n.vi.title, 'Cầu vồng');
    assert.equal(r.i18n.vi.sections[1].heading, 'Nhìn về đâu');
    assert.equal(r.hero.imageUrl, 'https://img');
    assert.equal(r.i18n.vi.hero.labels[2].text, 'Mưa');
    assert.equal(r.creditLine, pkg.manifest.source.creditLine.en);
    assert.equal(r.i18n.vi.creditLine, pkg.manifest.source.creditLine.vi);
    assert.equal(r.sourceId, 'pocket-original');
    assert.equal(r.packageId, 'example-2026-12');
    assert.equal(source.data.i18n.vi.name, 'Nhóm biên tập Bách khoa bỏ túi');
  });

  test('search terms cover both languages and match the app\'s normaliser', () => {
    const r = toFirestoreDocs(pkg).articles.find((a) => a.id === 'rainbows').data;
    for (const t of ['rainbow', 'cầu', 'vồng', 'colour', 'mưa']) assert.ok(r.searchTerms.includes(t), t);
    assert.deepEqual(searchTerms('Why do volcanoes erupt?'), ['volcano', 'erupt']);
  });

  test('drafts stay drafts unless --publish', () => {
    const draftPkg = variant('articles/clouds.json', (a) => { delete a.status; });
    const plain = toFirestoreDocs(draftPkg).articles.find((a) => a.id === 'clouds');
    assert.equal(plain.status, 'draft');
    const published = toFirestoreDocs(draftPkg, { publish: true }).articles.find((a) => a.id === 'clouds');
    assert.equal(published.data.status, 'published');
  });

  test('incomplete option translations fall back to English as a set', () => {
    const p = variant('quizzes/weather-basics.json', (q) => { delete q.questions[0].options[1].vi; });
    const q = toFirestoreDocs(p).quizzes[0].data;
    assert.equal(q.i18n.vi.questions[0].options, undefined);
    assert.equal(q.i18n.vi.questions[0].prompt, 'Mặt Trời nên ở đâu khi bạn tìm cầu vồng?');
  });
});

test('builds the package registry entry the admin portal lists', () => {
  const pkg = loadPackage(new URL('../example', import.meta.url).pathname);
  const { package: entry } = toFirestoreDocs(pkg, { publish: true });
  assert.equal(entry.id, 'example-2026-12');
  assert.deepEqual(entry.data.counts, { categories: 1, articles: 2, quizzes: 1, images: 1 });
  assert.deepEqual(entry.data.languages, ['en', 'vi']);
  assert.equal(entry.data.sourceId, 'pocket-original');
  assert.equal(entry.data.published, true);
});
