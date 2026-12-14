// Search-engine and link-preview support for the web reader (a Flutter app,
// so pages are drawn in the browser). Hosting sends /article/<id> here: the
// function returns the app's own index.html with the article's title,
// description, canonical and language links, Open Graph tags, JSON-LD and a
// plain-text version for crawlers that don't run JavaScript. The app then
// starts as usual. Also builds sitemap.xml and robots.txt.
//
// Language: English at /article/<id>, Vietnamese at /article/<id>?lang=vi,
// only when the whole article is translated (the app's own rule).

export const SITE_NAME = 'Pocket Encyclopedia';
export const LANGUAGES = ['en', 'vi'];

const DEFAULT_DESCRIPTION = {
  en: 'Illustrated, carefully reviewed articles for curious kids and the grown-ups who read with them.',
  vi: 'Những bài viết có minh hoạ, được biên tập cẩn thận, cho trẻ ham tìm hiểu và người lớn cùng đọc.',
};

export function escapeHtml(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

const filled = (v) => typeof v === 'string' && v.trim().length > 0;

/** Same rule as the app's isArticleTranslated (lib/core/firestore/localized_json.dart). */
export function isTranslated(doc, lang) {
  if (lang === 'en') return true;
  const o = doc?.i18n?.[lang];
  if (!o || !filled(o.title) || !filled(o.summary)) return false;
  const base = Array.isArray(doc.sections) ? doc.sections : [];
  if (base.length === 0) return true;
  const t = Array.isArray(o.sections) ? o.sections : [];
  if (t.length < base.length) return false;
  return base.every((_, i) => filled(t[i]?.heading) && filled(t[i]?.body));
}

/** Reader text without citation markers or simple markdown. */
export function plainText(text) {
  return String(text ?? '')
    .replace(/\s?\[\^[A-Za-z0-9_-]{1,40}\]/g, '')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/^[ \t]*(#{1,6}|>)[ \t]*/gm, '')
    .replace(/\*\*|__|\*|`/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Shortens to about [max] characters at a word boundary. */
export function clip(text, max = 160) {
  const t = plainText(text);
  if (t.length <= max) return t;
  const cut = t.slice(0, max - 1);
  const space = cut.lastIndexOf(' ');
  return `${(space > max * 0.6 ? cut.slice(0, space) : cut).trim()}…`;
}

export function articleLanguages(doc) {
  return LANGUAGES.filter((l) => isTranslated(doc, l));
}

export function articleUrl(origin, id, lang) {
  return `${origin}/article/${encodeURIComponent(id)}${lang === 'en' ? '' : `?lang=${lang}`}`;
}

/** What the page says about a published article, in [lang] (falls back to English). */
export function articleMeta(origin, id, doc, requested) {
  const lang = LANGUAGES.includes(requested) && isTranslated(doc, requested) ? requested : 'en';
  const text = lang === 'en' ? doc : { ...doc, ...doc.i18n[lang] };
  const sections = (Array.isArray(text.sections) ? text.sections : []).map((s) => ({
    heading: plainText(s?.heading),
    body: plainText(s?.body),
  }));
  const updated = doc.updatedAt?.toDate?.() ?? null;
  const published = doc.publishedAt?.toDate?.() ?? null;
  const image = typeof doc.hero?.imageUrl === 'string' && doc.hero.imageUrl.startsWith('https://')
    ? doc.hero.imageUrl : null;
  return {
    lang,
    title: plainText(text.title) || id,
    description: clip(text.summary) || DEFAULT_DESCRIPTION[lang],
    summary: plainText(text.summary),
    subtitle: plainText(text.subtitle),
    sections,
    url: articleUrl(origin, id, lang),
    alternates: articleLanguages(doc).map((l) => ({ lang: l, url: articleUrl(origin, id, l) })),
    image,
    imageAlt: plainText(lang === 'en' ? doc.hero?.altText : (doc.i18n?.[lang]?.hero?.altText ?? doc.hero?.altText)),
    updated,
    published,
    credit: plainText(doc.creditLine),
  };
}

/** The <head> additions and <noscript> body for an article. */
export function articleHead(meta) {
  const ld = {
    '@context': 'https://schema.org',
    '@type': 'Article',
    headline: meta.title,
    description: meta.description,
    inLanguage: meta.lang,
    mainEntityOfPage: meta.url,
    publisher: { '@type': 'Organization', name: SITE_NAME },
    ...(meta.image ? { image: [meta.image] } : {}),
    ...(meta.published ? { datePublished: meta.published.toISOString() } : {}),
    ...(meta.updated ? { dateModified: meta.updated.toISOString() } : {}),
  };
  const lines = [
    `<title>${escapeHtml(`${meta.title} · ${SITE_NAME}`)}</title>`,
    `<meta name="description" content="${escapeHtml(meta.description)}">`,
    `<link rel="canonical" href="${escapeHtml(meta.url)}">`,
    ...meta.alternates.map((a) => `<link rel="alternate" hreflang="${a.lang}" href="${escapeHtml(a.url)}">`),
    ...(meta.alternates.length > 1
      ? [`<link rel="alternate" hreflang="x-default" href="${escapeHtml(meta.alternates[0].url)}">`]
      : []),
    `<meta property="og:site_name" content="${SITE_NAME}">`,
    '<meta property="og:type" content="article">',
    `<meta property="og:title" content="${escapeHtml(meta.title)}">`,
    `<meta property="og:description" content="${escapeHtml(meta.description)}">`,
    `<meta property="og:url" content="${escapeHtml(meta.url)}">`,
    `<meta property="og:locale" content="${meta.lang === 'vi' ? 'vi_VN' : 'en_US'}">`,
    ...(meta.image
      ? [
          `<meta property="og:image" content="${escapeHtml(meta.image)}">`,
          ...(meta.imageAlt ? [`<meta property="og:image:alt" content="${escapeHtml(meta.imageAlt)}">`] : []),
          '<meta name="twitter:card" content="summary_large_image">',
        ]
      : ['<meta name="twitter:card" content="summary">']),
    // JSON-LD: escape "<" so the text can't close the script element.
    `<script type="application/ld+json">${JSON.stringify(ld).replaceAll('<', '\\u003c')}</script>`,
  ];
  const body = [
    '<article>',
    `<h1>${escapeHtml(meta.title)}</h1>`,
    ...(meta.subtitle ? [`<p><em>${escapeHtml(meta.subtitle)}</em></p>`] : []),
    `<p>${escapeHtml(meta.summary)}</p>`,
    ...meta.sections.flatMap((s) => [`<h2>${escapeHtml(s.heading)}</h2>`, `<p>${escapeHtml(s.body)}</p>`]),
    ...(meta.credit ? [`<p><small>${escapeHtml(meta.credit)}</small></p>`] : []),
    '</article>',
  ];
  return { head: lines.join('\n  '), body: body.join('\n') };
}

/**
 * Puts [head] into the app's index.html (replacing its title and
 * description), sets the page language and adds [body] inside <noscript>.
 */
export function injectIntoIndex(indexHtml, { head, body, lang }) {
  let html = indexHtml
    .replace(/<title>[\s\S]*?<\/title>\s*/i, '')
    .replace(/<meta\s+name="description"[^>]*>\s*/i, '')
    .replace(/<html([^>]*)\slang="[^"]*"/i, '<html$1')
    .replace(/<html/i, `<html lang="${lang}"`);
  html = html.replace(/<\/head>/i, `  ${head}\n</head>`);
  const noscript = `<noscript>${body}</noscript>`;
  html = /<noscript>[\s\S]*?<\/noscript>/i.test(html)
    ? html.replace(/<noscript>[\s\S]*?<\/noscript>/i, noscript)
    : html.replace(/<\/body>/i, `${noscript}\n</body>`);
  return html;
}

/** Used when the app's index.html can't be fetched: still starts the app. */
export const FALLBACK_INDEX = `<!DOCTYPE html>
<html lang="en">
<head>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${SITE_NAME}</title>
  <meta name="description" content="${DEFAULT_DESCRIPTION.en}">
</head>
<body>
  <noscript></noscript>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>`;

const xmlDate = (d) => (d instanceof Date && !Number.isNaN(d.getTime()) ? d.toISOString().slice(0, 10) : null);

/**
 * sitemap.xml for published articles (with their languages), subjects and
 * collections. [articles]: [{id, doc}], [categories]/[collections]: ids.
 */
export function buildSitemap(origin, { articles = [], categories = [], collections = [] }) {
  const url = (loc, { lastmod, alternates = [] } = {}) =>
    [
      '  <url>',
      `    <loc>${escapeHtml(loc)}</loc>`,
      ...(lastmod ? [`    <lastmod>${lastmod}</lastmod>`] : []),
      ...(alternates.length > 1
        ? alternates.map((a) => `    <xhtml:link rel="alternate" hreflang="${a.lang}" href="${escapeHtml(a.url)}"/>`)
        : []),
      '  </url>',
    ].join('\n');
  const entries = [
    url(`${origin}/discover`),
    url(`${origin}/explore`),
    url(`${origin}/timeline`),
    url(`${origin}/map`),
    ...categories.map((id) => url(`${origin}/explore/category/${encodeURIComponent(id)}`)),
    ...collections.map((id) => url(`${origin}/collections/${encodeURIComponent(id)}`)),
    ...articles.flatMap(({ id, doc }) => {
      const alternates = articleLanguages(doc).map((l) => ({ lang: l, url: articleUrl(origin, id, l) }));
      const lastmod = xmlDate(doc.updatedAt?.toDate?.() ?? doc.publishedAt?.toDate?.());
      return alternates.map((a) => url(a.url, { lastmod, alternates }));
    }),
  ];
  return [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    ...entries,
    '</urlset>',
    '',
  ].join('\n');
}

/** Dev sites are never indexed; live sites keep private pages out. */
export function robotsTxt(origin, { indexable }) {
  if (!indexable) return 'User-agent: *\nDisallow: /\n';
  return [
    'User-agent: *',
    'Disallow: /saved',
    'Disallow: /profile',
    'Disallow: /settings',
    'Disallow: /login',
    'Disallow: /account',
    'Disallow: /profiles',
    'Disallow: /family-report',
    '',
    `Sitemap: ${origin}/sitemap.xml`,
    '',
  ].join('\n');
}

/** The public origin Hosting forwarded the request from. */
export function originOf(req, fallbackHost) {
  const host = String(req.get?.('x-forwarded-host') ?? req.headers?.['x-forwarded-host'] ?? req.hostname ?? fallbackHost)
    .split(',')[0]
    .trim();
  return /^[a-z0-9.-]+(:\d+)?$/i.test(host) ? `https://${host}` : `https://${fallbackHost}`;
}

/** Article id from /article/<id>[/...]; null when it isn't a valid id. */
export function articleIdFromPath(path) {
  const m = /^\/article\/([^/?#]+)/.exec(path ?? '');
  if (!m) return null;
  let id;
  try {
    id = decodeURIComponent(m[1]);
  } catch {
    return null;
  }
  return /^[A-Za-z0-9_-]{1,120}$/.test(id) ? id : null;
}
