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

describe('v2.2 fields', () => {
  test('blocks, kinds, subtitles, links and picture rights reach Firestore', () => {
    const docs = toFirestoreDocs(loadPackage(EXAMPLE), { imageUrls: { 'images/rainbow.png': 'https://img/r.png' } });
    const rainbows = docs.articles.find((a) => a.id === 'rainbows').data;
    assert.equal(rainbows.contentType, 'concept');
    assert.equal(rainbows.subtitle, 'Sunlight, raindrops and a band of colours');
    assert.equal(rainbows.i18n.vi.subtitle, 'Ánh nắng, giọt mưa và một dải màu sắc');
    assert.deepEqual(rainbows.sections[1].blocks, [
      { id: 'look-tip', type: 'callout', tone: 'tip', title: 'Try it', text: 'Stand with the sun behind you and look towards the rain.' },
    ]);
    assert.deepEqual(rainbows.i18n.vi.sections[1].blocks, [{ title: 'Thử xem', text: 'Đứng quay lưng về phía mặt trời và nhìn về phía cơn mưa.' }]);
    assert.deepEqual(rainbows.connections, [{ type: 'relatedTo', articleId: 'clouds' }]);
    assert.deepEqual(rainbows.connectionIds, ['clouds']);
    const clouds = docs.articles.find((a) => a.id === 'clouds').data;
    assert.deepEqual(clouds.sections[1].blocks[0].items.length, 3);
    assert.equal(clouds.i18n.vi.sections[1].blocks[0].items[0], 'Mây tích: bồng bềnh như bông');
    assert.equal('ordered' in clouds.i18n.vi.sections[1].blocks[0], false);
    assert.equal(docs.media.length, 1);
    assert.equal(docs.media[0].data.licence, 'original');
    assert.equal(docs.media[0].data.url, 'https://img/r.png');
    assert.match(docs.media[0].data.path, /^content\/example-2026-12\/images\/rainbow\.png$/);
    assert.ok(docs.media[0].data.bytes > 0);
  });

  test('tables, timelines, dates, places and sub-subjects', () => {
    const pkg = variant('articles/clouds.json', (a) => {
      a.when = { start: -350, end: -340, label: { en: 'About 350 BCE', vi: 'Khoảng năm 350 TCN' } };
      a.place = { lat: 37.97, lng: 23.72, label: { en: 'Athens', vi: 'Athens' } };
      a.sections[0].blocks = [
        { type: 'table', columns: [{ en: 'Cloud' }, { en: 'Height' }], rows: [[{ en: 'Cirrus' }, { en: 'High' }]] },
        { type: 'timeline', items: [{ date: { en: '1803' }, title: { en: 'Cloud names' } }] },
      ];
    });
    assert.deepEqual(validatePackage(pkg).errors, []);
    const clouds = toFirestoreDocs(pkg).articles.find((a) => a.id === 'clouds').data;
    assert.deepEqual(clouds.when, { start: -350, end: -340, label: 'About 350 BCE' });
    assert.equal(clouds.i18n.vi.when.label, 'Khoảng năm 350 TCN');
    assert.deepEqual(clouds.place, { lat: 37.97, lng: 23.72, label: 'Athens' });
    assert.deepEqual(clouds.sections[0].blocks[0], { id: 'b1', type: 'table', columns: ['Cloud', 'Height'], rows: [{ cells: ['Cirrus', 'High'] }] });
    assert.deepEqual(clouds.sections[0].blocks[1].items, [{ date: '1803', title: 'Cloud names' }]);

    const withChild = variant('categories.json', (cats) => {
      cats.push({ id: 'storms', parentId: cats[0].id, title: { en: 'Storms' }, icon: 'earth', accent: '#336699' });
    });
    assert.deepEqual(validatePackage(withChild).errors, []);
    assert.equal(toFirestoreDocs(withChild).categories.find((c) => c.id === 'storms').data.parentId, withChild.categories[0].id);
  });

  test('new mistakes get clear messages', () => {
    const cases = [
      ['articles/rainbows.json', (a) => { a.hero.licence = 'found-online'; }, /hero\.licence: one of/],
      ['articles/rainbows.json', (a) => { a.hero.licence = 'cc-by'; delete a.hero.credit; }, /credit: required for licence "cc-by"/],
      ['articles/rainbows.json', (a) => { a.hero.sourceUrl = 'http://x'; }, /sourceUrl: must start with https/],
      ['articles/rainbows.json', (a) => { a.contentType = 'robot'; }, /contentType: one of/],
      ['articles/rainbows.json', (a) => { a.sections[0].body.en += ' [^nasa]'; }, /cites "nasa", which no source has/],
      ['articles/rainbows.json', (a) => { a.sections[0].blocks = [{ type: 'poem', text: { en: 'x' } }]; }, /blocks\[0\]\.type: one of/],
      ['articles/rainbows.json', (a) => { a.sections[0].blocks = [{ type: 'table', columns: [{ en: 'A' }], rows: [[{ en: '1' }, { en: '2' }]] }]; }, /one cell per column/],
      ['articles/rainbows.json', (a) => { a.when = { start: 1900.5 }; }, /when\.start: a whole year/],
      ['articles/rainbows.json', (a) => { a.place = { lat: 100, lng: 0 }; }, /place: lat -90/],
      ['articles/rainbows.json', (a) => { a.connections = [{ type: 'likes', articleId: 'clouds' }]; }, /connections\[0\]\.type: one of/],
      ['articles/rainbows.json', (a) => { a.connections = [{ type: 'partOf', articleId: 'rainbows' }]; }, /links to itself/],
      ['categories.json', (c) => { c[0].parentId = c[0].id; }, /can't be itself/],
      ['categories.json', (c) => { c[0].parentId = 'ghost'; }, /unknown subject "ghost"/],
    ];
    for (const [file, edit, pattern] of cases) {
      assert.match(errorsOf(variant(file, edit)), pattern, `${file}: ${pattern}`);
    }
  });

  test('cited sources pass; uncited ones only warn', () => {
    const pkg = variant('articles/rainbows.json', (a) => {
      a.sources = [{ id: 'met', title: 'Met Office' }, { id: 'spare', title: 'Spare' }];
      a.sections[0].body.en += ' [^met]';
    });
    const { errors, warnings } = validatePackage(pkg);
    assert.deepEqual(errors, []);
    assert.ok(warnings.some((w) => /"spare" is never cited/.test(w)));
    assert.deepEqual(toFirestoreDocs(pkg).articles.find((a) => a.id === 'rainbows').data.sources[0], { id: 'met', title: 'Met Office' });
  });
});
