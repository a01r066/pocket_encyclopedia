import { test } from 'node:test';
import assert from 'node:assert/strict';

import {
  articleHead,
  articleIdFromPath,
  articleMeta,
  buildSitemap,
  clip,
  injectIntoIndex,
  isTranslated,
  originOf,
  plainText,
  robotsTxt,
} from '../src/seo.js';

const ts = (iso) => ({ toDate: () => new Date(iso) });
const origin = 'https://example.web.app';
const volcanoes = {
  status: 'published',
  title: 'Volcanoes',
  summary: 'Openings in the crust where melted rock[^usgs] escapes. *Hot* stuff.',
  sections: [{ heading: 'Why they erupt', body: 'Pressure builds [^gvp] under the ground.' }],
  hero: { imageUrl: 'https://cdn.example/v.png', altText: 'A volcano' },
  updatedAt: ts('2026-12-01T10:00:00Z'),
  publishedAt: ts('2026-11-01T10:00:00Z'),
  creditLine: 'Text: Pocket Encyclopedia',
  i18n: { vi: { title: 'Núi lửa', summary: 'Nơi đá nóng chảy thoát ra.', sections: [{ heading: 'Vì sao', body: 'Áp suất tăng.' }] } },
};

test('translation rule matches the app', () => {
  assert.equal(isTranslated(volcanoes, 'en'), true);
  assert.equal(isTranslated(volcanoes, 'vi'), true);
  const partial = { ...volcanoes, i18n: { vi: { title: 'Núi lửa', summary: 'x', sections: [{ heading: 'Vì sao' }] } } };
  assert.equal(isTranslated(partial, 'vi'), false);
  assert.equal(isTranslated({ title: 'A', summary: 'B' }, 'vi'), false);
});

test('reader text loses citations and markdown; descriptions are clipped at a word', () => {
  assert.equal(plainText('Rock[^usgs] is *hot* [see](https://x)'), 'Rock is hot see');
  const long = 'word '.repeat(60);
  const c = clip(long, 50);
  assert.ok(c.length <= 50 && c.endsWith('…') && !c.includes('  '));
});

test('article meta, canonical and language links', () => {
  const en = articleMeta(origin, 'volcanoes', volcanoes, 'en');
  assert.equal(en.title, 'Volcanoes');
  assert.equal(en.description, 'Openings in the crust where melted rock escapes. Hot stuff.');
  assert.equal(en.url, 'https://example.web.app/article/volcanoes');
  assert.deepEqual(en.alternates.map((a) => a.lang), ['en', 'vi']);
  const vi = articleMeta(origin, 'volcanoes', volcanoes, 'vi');
  assert.equal(vi.title, 'Núi lửa');
  assert.equal(vi.url, 'https://example.web.app/article/volcanoes?lang=vi');
  // Not translated: English page and canonical, never a silent mix.
  const plain = articleMeta(origin, 'rivers', { title: 'Rivers', summary: 'Water.' }, 'vi');
  assert.equal(plain.lang, 'en');
  assert.equal(plain.url, 'https://example.web.app/article/rivers');
  assert.equal(plain.alternates.length, 1);
  assert.equal(articleMeta(origin, 'x', { title: 'X', summary: '' }, 'xx').description.length > 0, true);
});

test('the head is escaped and the app still boots', () => {
  const meta = articleMeta(origin, 'evil', { title: '</title><script>alert(1)</script>', summary: '"quoted" <b>' }, 'en');
  const { head, body } = articleHead(meta);
  assert.ok(!head.includes('<script>alert'));
  assert.ok(head.includes('&lt;/title&gt;'));
  assert.ok(!/<\/script><script>/i.test(head));
  const index = '<!DOCTYPE html>\n<html lang="en">\n<head>\n<title>Pocket Encyclopedia</title>\n<meta name="description" content="Old">\n</head>\n<body>\n<noscript>Turn on JS</noscript>\n<script src="flutter_bootstrap.js" async></script>\n</body>\n</html>';
  const html = injectIntoIndex(index, { head, body, lang: 'vi' });
  assert.equal((html.match(/<title>/g) ?? []).length, 1);
  assert.ok(!html.includes('content="Old"'));
  assert.ok(html.includes('<html lang="vi">'));
  assert.ok(html.includes('<noscript><article>'));
  assert.ok(html.includes('flutter_bootstrap.js'));
});

test('volcanoes head has JSON-LD, Open Graph and hreflang', () => {
  const { head, body } = articleHead(articleMeta(origin, 'volcanoes', volcanoes, 'en'));
  assert.ok(head.includes('<link rel="canonical" href="https://example.web.app/article/volcanoes">'));
  assert.ok(head.includes('hreflang="vi" href="https://example.web.app/article/volcanoes?lang=vi"'));
  assert.ok(head.includes('hreflang="x-default"'));
  assert.ok(head.includes('og:image" content="https://cdn.example/v.png"'));
  const ld = JSON.parse(/<script type="application\/ld\+json">(.*)<\/script>/.exec(head)[1]);
  assert.equal(ld['@type'], 'Article');
  assert.equal(ld.dateModified, '2026-12-01T10:00:00.000Z');
  assert.ok(body.includes('<h2>Why they erupt</h2>'));
});

test('sitemap lists pages, subjects, collections and each article language', () => {
  const xml = buildSitemap(origin, {
    articles: [{ id: 'volcanoes', doc: volcanoes }, { id: 'rivers', doc: { title: 'Rivers', summary: 'W' } }],
    categories: ['earth'],
    collections: ['our-planet-up-close'],
  });
  assert.ok(xml.startsWith('<?xml'));
  assert.ok(xml.includes('<loc>https://example.web.app/explore/category/earth</loc>'));
  assert.ok(xml.includes('<loc>https://example.web.app/collections/our-planet-up-close</loc>'));
  assert.ok(xml.includes('<loc>https://example.web.app/article/volcanoes?lang=vi</loc>'));
  assert.ok(xml.includes('<lastmod>2026-12-01</lastmod>'));
  assert.equal((xml.match(/article\/rivers/g) ?? []).length, 1);
  assert.equal((xml.match(/xhtml:link/g) ?? []).length, 4);
});

test('robots: dev never indexed; live keeps private pages out', () => {
  assert.equal(robotsTxt(origin, { indexable: false }), 'User-agent: *\nDisallow: /\n');
  const live = robotsTxt(origin, { indexable: true });
  assert.ok(live.includes('Disallow: /saved') && live.includes('Sitemap: https://example.web.app/sitemap.xml'));
});

test('paths and hosts are checked', () => {
  assert.equal(articleIdFromPath('/article/volcanoes'), 'volcanoes');
  assert.equal(articleIdFromPath('/article/great-pyramid/extra'), 'great-pyramid');
  assert.equal(articleIdFromPath('/article/%2E%2E%2Fadmin'), null);
  assert.equal(articleIdFromPath('/discover'), null);
  const req = (h) => ({ get: (k) => (k === 'x-forwarded-host' ? h : undefined), hostname: 'fn.run.app' });
  assert.equal(originOf(req('pocket.example.com'), 'p.web.app'), 'https://pocket.example.com');
  assert.equal(originOf(req('evil.com/<x>'), 'p.web.app'), 'https://p.web.app');
});
