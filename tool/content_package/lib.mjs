// Shared by validate.mjs, import.mjs and the tests: load a content package,
// validate it, and turn it into Firestore documents. See docs/content-package.md.

import { createHash } from 'node:crypto';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { extname, join, normalize, relative, resolve, sep } from 'node:path';

export const ICONS = new Set(['space', 'earth', 'living_world', 'human_body', 'history', 'science', 'culture', 'other']);
export const STATUSES = new Set(['draft', 'published', 'archived']);
export const IMAGE_TYPES = { '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp' };
export const MAX_IMAGE_BYTES = 5 * 1024 * 1024;
// Same lists as the app (article_blocks.dart, connection.dart) and the
// portal's media library (media_repository.dart).
export const CONTENT_TYPES = new Set(['article', 'person', 'place', 'event', 'concept', 'organization', 'species']);
export const BLOCK_TYPES = new Set(['quote', 'list', 'callout', 'infobox', 'table', 'timeline']);
export const CALLOUT_TONES = new Set(['info', 'tip', 'warning']);
export const CONNECTION_TYPES = new Set(['partOf', 'includes', 'causes', 'causedBy', 'influenced', 'influencedBy',
  'createdBy', 'created', 'locatedIn', 'locationOf', 'relatedTo']);
export const LICENCES = new Set(['original', 'licensed', 'cc0', 'public-domain', 'cc-by', 'cc-by-sa']);
export const CREDIT_REQUIRED = new Set(['licensed', 'cc-by', 'cc-by-sa']);
const CITATION = /\[\^([A-Za-z0-9_-]{1,40})\]/g;
const ID = /^[a-z0-9][a-z0-9-]{0,79}$/;

// ---------------------------------------------------------------- loading
const readJson = (file) => {
  try {
    return JSON.parse(readFileSync(file, 'utf8'));
  } catch (e) {
    throw new Error(`${file}: ${e.message}`);
  }
};

const jsonFiles = (dir) =>
  existsSync(dir) ? readdirSync(dir).filter((f) => f.endsWith('.json')).sort().map((f) => join(dir, f)) : [];

export function loadPackage(dir) {
  const root = resolve(dir);
  if (!existsSync(join(root, 'manifest.json'))) throw new Error(`${root}: no manifest.json`);
  return {
    root,
    manifest: readJson(join(root, 'manifest.json')),
    categories: existsSync(join(root, 'categories.json')) ? readJson(join(root, 'categories.json')) : [],
    articles: jsonFiles(join(root, 'articles')).map((f) => ({ ...readJson(f), _file: relative(root, f) })),
    quizzes: jsonFiles(join(root, 'quizzes')).map((f) => ({ ...readJson(f), _file: relative(root, f) })),
  };
}

/** Resolves an image path inside the package; null if it escapes the folder. */
export function imagePath(pkg, rel) {
  const full = normalize(join(pkg.root, rel ?? ''));
  return full.startsWith(pkg.root + sep) ? full : null;
}

// ------------------------------------------------------- search terms
// Mirrors the app's SearchQuery.parse so stored terms match typed queries.
const STOP = new Set(('a an the and or of in on at to for from with about by as into than then so why how what who whom ' +
  'where when which do does did done doing is are was were be been being am can could will would should shall may ' +
  'might must has have had it its they them their there this that these those i me my you your we our he she his ' +
  'her many much very really some any tell explain happen happens make makes get gets').split(' '));

export function singularize(w) {
  if (w.length <= 3 || /(ss|us|is)$/.test(w)) return w;
  if (w.endsWith('ies') && w.length > 4) return `${w.slice(0, -3)}y`;
  if (/(oes|ches|shes|sses|xes|zes)$/.test(w)) return w.slice(0, -2);
  if (w.endsWith('s')) return w.slice(0, -1);
  return w;
}

export function searchTerms(...texts) {
  const out = new Set();
  for (const t of texts.flat()) {
    for (const w of String(t ?? '').toLowerCase().replace(/['’]s\b/gu, '').replace(/['’]/gu, '')
      .split(/[^\p{L}\p{N}]+/u)) {
      if (w && !STOP.has(w)) out.add(singularize(w));
    }
  }
  return [...out];
}

// ------------------------------------------------------------ validation
const containsWord = (text, term) => {
  const esc = term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return new RegExp(`(?<![\\p{L}\\p{N}])${esc}(?![\\p{L}\\p{N}])`, 'iu').test(text);
};

/**
 * @returns {{errors: string[], warnings: string[]}}
 * opts.existingCategoryIds: ids already in Firestore (allowed as categoryId).
 */
function validateBlock(where, b, loc, errors) {
  if (!BLOCK_TYPES.has(b?.type)) {
    errors.push(`${where}.type: one of ${[...BLOCK_TYPES].join(', ')}`);
    return;
  }
  switch (b.type) {
    case 'quote':
      loc(`${where}.text`, b.text);
      loc(`${where}.attribution`, b.attribution, { required: false });
      break;
    case 'callout':
      if (b.tone !== undefined && !CALLOUT_TONES.has(b.tone)) errors.push(`${where}.tone: info, tip or warning`);
      loc(`${where}.title`, b.title, { required: false });
      loc(`${where}.text`, b.text);
      break;
    case 'list':
      if (!Array.isArray(b.items) || !b.items.length) errors.push(`${where}.items: at least one`);
      (b.items ?? []).forEach((x, i) => loc(`${where}.items[${i}]`, x));
      break;
    case 'infobox':
      loc(`${where}.title`, b.title, { required: false });
      if (!Array.isArray(b.items) || !b.items.length) errors.push(`${where}.items: at least one`);
      (b.items ?? []).forEach((x, i) => { loc(`${where}.items[${i}].label`, x.label); loc(`${where}.items[${i}].value`, x.value); });
      break;
    case 'table':
      loc(`${where}.caption`, b.caption, { required: false });
      if (!Array.isArray(b.columns) || !b.columns.length) errors.push(`${where}.columns: at least one`);
      (b.columns ?? []).forEach((x, i) => loc(`${where}.columns[${i}]`, x));
      if (!Array.isArray(b.rows) || !b.rows.length) errors.push(`${where}.rows: at least one`);
      (b.rows ?? []).forEach((r, i) => {
        if (!Array.isArray(r) || r.length !== (b.columns ?? []).length) errors.push(`${where}.rows[${i}]: one cell per column`);
        else r.forEach((x, j) => loc(`${where}.rows[${i}][${j}]`, x));
      });
      break;
    case 'timeline':
      if (!Array.isArray(b.items) || !b.items.length) errors.push(`${where}.items: at least one`);
      (b.items ?? []).forEach((x, i) => {
        loc(`${where}.items[${i}].date`, x.date);
        loc(`${where}.items[${i}].title`, x.title);
        loc(`${where}.items[${i}].text`, x.text, { required: false });
      });
      break;
  }
}

/**
 * A block in one language, in the shape the app reads (article_blocks.dart).
 * English carries everything; other languages only the text (an overlay).
 */
export function blockFor(b, lang, index) {
  const t = (v) => (lang === 'en' ? en(v) : tr(v, lang));
  const main = lang === 'en';
  const base = main ? { id: b.id ?? `b${index + 1}`, type: b.type } : {};
  switch (b.type) {
    case 'quote':
      return prune({ ...base, text: t(b.text), attribution: t(b.attribution) });
    case 'callout':
      return prune({ ...base, tone: main ? (b.tone ?? 'info') : undefined, title: t(b.title), text: t(b.text) });
    case 'list':
      return prune({ ...base, ordered: main ? b.ordered === true : undefined, items: b.items.map(t) });
    case 'infobox':
      return prune({ ...base, title: t(b.title), items: b.items.map((x) => prune({ label: t(x.label), value: t(x.value) })) });
    case 'table':
      // Rows as maps: Firestore can't store arrays inside arrays.
      return prune({ ...base, caption: t(b.caption), columns: b.columns.map(t), rows: b.rows.map((r) => ({ cells: r.map(t) })) });
    case 'timeline':
      return prune({ ...base, items: b.items.map((x) => prune({ date: t(x.date), title: t(x.title), text: t(x.text) })) });
    default:
      return undefined;
  }
}

export function validatePackage(pkg, opts = {}) {
  const errors = [];
  const warnings = [];
  const { manifest: m } = pkg;
  const langs = Array.isArray(m.languages) ? m.languages : [];

  const loc = (where, value, { required = true } = {}) => {
    if (value === undefined || value === null) {
      if (required) errors.push(`${where}: missing`);
      return;
    }
    if (typeof value !== 'object' || Array.isArray(value)) {
      errors.push(`${where}: must be an object like {"en": "…"}`);
      return;
    }
    if (typeof value.en !== 'string' || !value.en.trim()) errors.push(`${where}: "en" text is required`);
    for (const [lang, text] of Object.entries(value)) {
      if (!langs.includes(lang)) errors.push(`${where}: language "${lang}" is not in manifest.languages`);
      else if (typeof text !== 'string' || !text.trim()) errors.push(`${where}.${lang}: empty`);
    }
    for (const lang of langs) {
      if (lang !== 'en' && !(lang in value)) warnings.push(`${where}: no "${lang}" translation (English will show)`);
    }
  };

  // Manifest.
  if (!ID.test(m.packageId ?? '')) errors.push('manifest.packageId: use lower-case letters, digits and "-"');
  if (typeof m.version !== 'string') errors.push('manifest.version: required (e.g. "1.0.0")');
  if (!langs.includes('en')) errors.push('manifest.languages: must include "en"');
  if (!ID.test(m.source?.id ?? '')) errors.push('manifest.source.id: use lower-case letters, digits and "-"');
  loc('manifest.source.name', m.source?.name);
  loc('manifest.source.creditLine', m.source?.creditLine);

  // Categories.
  const catIds = new Set(opts.existingCategoryIds ?? []);
  const seenCat = new Set();
  pkg.categories.forEach((c, i) => {
    const where = `categories[${i}] (${c.id ?? '?'})`;
    if (!ID.test(c.id ?? '')) errors.push(`${where}: invalid id`);
    if (seenCat.has(c.id)) errors.push(`${where}: duplicate id`);
    seenCat.add(c.id);
    catIds.add(c.id);
    loc(`${where}.title`, c.title);
    loc(`${where}.description`, c.description, { required: false });
    if (!ICONS.has(c.icon)) errors.push(`${where}.icon: one of ${[...ICONS].join(', ')}`);
    if (!/^#[0-9a-f]{6}$/i.test(c.accent ?? '')) errors.push(`${where}.accent: use #RRGGBB`);
  });
  pkg.categories.forEach((c, i) => {
    if (c.parentId === undefined) return;
    const where = `categories[${i}] (${c.id ?? '?'})`;
    const parent = pkg.categories.find((p) => p.id === c.parentId);
    if (c.parentId === c.id) errors.push(`${where}.parentId: can't be itself`);
    else if (parent?.parentId) errors.push(`${where}.parentId: "${c.parentId}" is itself a sub-subject (one level only)`);
    else if (!parent) {
      if (opts.allowExistingCategories) warnings.push(`${where}.parentId: "${c.parentId}" must already exist in Firestore as a top-level subject`);
      else errors.push(`${where}.parentId: unknown subject "${c.parentId}"`);
    }
  });

  // Articles.
  const articleIds = new Set();
  for (const a of pkg.articles) {
    const where = a._file;
    if (!ID.test(a.id ?? '')) errors.push(`${where}: invalid id`);
    if (articleIds.has(a.id)) errors.push(`${where}: duplicate id "${a.id}"`);
    articleIds.add(a.id);
  }
  for (const a of pkg.articles) {
    const where = a._file;
    if (!catIds.has(a.categoryId)) {
      if (opts.allowExistingCategories) warnings.push(`${where}: category "${a.categoryId}" must already exist in Firestore`);
      else errors.push(`${where}: unknown category "${a.categoryId}" (add it to categories.json or pass --allow-existing-categories)`);
    }
    if (a.status !== undefined && !STATUSES.has(a.status)) errors.push(`${where}.status: draft, published or archived`);
    if (a.readingMinutes !== undefined && !(Number.isInteger(a.readingMinutes) && a.readingMinutes > 0)) {
      errors.push(`${where}.readingMinutes: positive whole number`);
    }
    loc(`${where}.title`, a.title);
    loc(`${where}.summary`, a.summary);
    loc(`${where}.juniorSummary`, a.juniorSummary, { required: false });

    if (!Array.isArray(a.sections) || !a.sections.length) errors.push(`${where}.sections: at least one section`);
    (a.sections ?? []).forEach((s, i) => {
      loc(`${where}.sections[${i}].heading`, s.heading);
      loc(`${where}.sections[${i}].body`, s.body);
      loc(`${where}.sections[${i}].juniorBody`, s.juniorBody, { required: false });
    });

    if (a.hero) {
      const file = imagePath(pkg, a.hero.image);
      if (!a.hero.image) errors.push(`${where}.hero.image: required when hero is given`);
      else if (!file) errors.push(`${where}.hero.image: must be inside the package`);
      else if (!existsSync(file)) errors.push(`${where}.hero.image: ${a.hero.image} not found`);
      else {
        if (!IMAGE_TYPES[extname(file).toLowerCase()]) errors.push(`${where}.hero.image: use png, jpg or webp`);
        if (statSync(file).size > MAX_IMAGE_BYTES) errors.push(`${where}.hero.image: larger than 5 MB`);
      }
      loc(`${where}.hero.altText`, a.hero.altText);
      loc(`${where}.hero.credit`, a.hero.credit, { required: false });
      (a.hero.labels ?? []).forEach((l, i) => {
        loc(`${where}.hero.labels[${i}].text`, l.text);
        loc(`${where}.hero.labels[${i}].detail`, l.detail, { required: false });
        if (!(l.x >= 0 && l.x <= 1 && l.y >= 0 && l.y <= 1)) errors.push(`${where}.hero.labels[${i}]: x and y must be 0–1`);
      });
    }

    if (a.hero) {
      if (!LICENCES.has(a.hero.licence)) {
        errors.push(`${where}.hero.licence: one of ${[...LICENCES].join(', ')} (every picture needs its rights recorded)`);
      } else if (CREDIT_REQUIRED.has(a.hero.licence) && !en(a.hero.credit)) {
        errors.push(`${where}.hero.credit: required for licence "${a.hero.licence}"`);
      }
      if (a.hero.sourceUrl !== undefined && !/^https:\/\//.test(a.hero.sourceUrl)) {
        errors.push(`${where}.hero.sourceUrl: must start with https://`);
      }
    }

    if (a.contentType !== undefined && !CONTENT_TYPES.has(a.contentType)) {
      errors.push(`${where}.contentType: one of ${[...CONTENT_TYPES].join(', ')}`);
    }
    loc(`${where}.subtitle`, a.subtitle, { required: false });

    // Citations: [^id] in section text must name one of the sources.
    const sourceIds = new Set((a.sources ?? []).map((s) => s.id).filter(Boolean));
    const cited = new Set();
    (a.sections ?? []).forEach((s, i) => {
      for (const field of ['body', 'juniorBody']) {
        for (const [lang, text] of Object.entries(s[field] ?? {})) {
          for (const m of String(text).matchAll(CITATION)) {
            cited.add(m[1]);
            if (!sourceIds.has(m[1])) errors.push(`${where}.sections[${i}].${field}.${lang}: cites "${m[1]}", which no source has as its id`);
          }
        }
      }
      (s.blocks ?? []).forEach((b, j) => validateBlock(`${where}.sections[${i}].blocks[${j}]`, b, loc, errors));
    });
    for (const id of sourceIds) {
      if (!cited.has(id)) warnings.push(`${where}.sources: "${id}" is never cited`);
    }
    const seenSourceIds = new Set();
    (a.sources ?? []).forEach((s, i) => {
      if (s.id === undefined) return;
      if (!/^[A-Za-z0-9_-]{1,40}$/.test(s.id)) errors.push(`${where}.sources[${i}].id: letters, digits, - and _ only`);
      if (seenSourceIds.has(s.id)) errors.push(`${where}.sources[${i}].id: "${s.id}" is used twice`);
      seenSourceIds.add(s.id);
    });

    if (a.when !== undefined) {
      const { start, end } = a.when ?? {};
      if (!Number.isInteger(start)) errors.push(`${where}.when.start: a whole year (negative for BCE)`);
      if (end !== undefined && (!Number.isInteger(end) || end < start)) errors.push(`${where}.when.end: a year not before start`);
      loc(`${where}.when.label`, a.when?.label, { required: false });
    }
    if (a.place !== undefined) {
      const { lat, lng } = a.place ?? {};
      if (typeof lat !== 'number' || Math.abs(lat) > 90 || typeof lng !== 'number' || Math.abs(lng) > 180) {
        errors.push(`${where}.place: lat -90…90 and lng -180…180`);
      }
      loc(`${where}.place.label`, a.place?.label, { required: false });
    }
    (a.connections ?? []).forEach((c, i) => {
      if (!CONNECTION_TYPES.has(c.type)) errors.push(`${where}.connections[${i}].type: one of ${[...CONNECTION_TYPES].join(', ')}`);
      if (c.articleId === a.id) errors.push(`${where}.connections[${i}]: links to itself`);
      else if (!articleIds.has(c.articleId)) warnings.push(`${where}.connections[${i}]: "${c.articleId}" is not in this package (fine if it is already in Firestore)`);
    });

    (a.keyFacts ?? []).forEach((f, i) => {
      loc(`${where}.keyFacts[${i}].label`, f.label);
      loc(`${where}.keyFacts[${i}].value`, f.value);
    });

    (a.glossary ?? []).forEach((g, i) => {
      loc(`${where}.glossary[${i}].term`, g.term);
      loc(`${where}.glossary[${i}].definition`, g.definition);
      for (const [lang, term] of Object.entries(g.term ?? {})) {
        const text = (a.sections ?? []).flatMap((s) => [s.body?.[lang], s.juniorBody?.[lang]]).filter(Boolean).join('\n');
        if (typeof term === 'string' && !containsWord(text, term)) {
          errors.push(`${where}.glossary[${i}]: "${term}" never appears in the ${lang} section text`);
        }
      }
    });

    for (const r of a.relatedIds ?? []) {
      if (r === a.id) errors.push(`${where}.relatedIds: relates to itself`);
      else if (!articleIds.has(r)) warnings.push(`${where}.relatedIds: "${r}" is not in this package (fine if it is already in Firestore)`);
    }
    (a.sources ?? []).forEach((s, i) => {
      if (typeof s.title !== 'string' || !s.title.trim()) errors.push(`${where}.sources[${i}].title: required`);
    });
    if (a.keywords !== undefined) {
      for (const [lang, words] of Object.entries(a.keywords)) {
        if (!langs.includes(lang)) errors.push(`${where}.keywords: language "${lang}" is not in manifest.languages`);
        if (!Array.isArray(words)) errors.push(`${where}.keywords.${lang}: must be a list`);
      }
    }
  }

  // Quizzes.
  const quizIds = new Set();
  for (const q of pkg.quizzes) {
    const where = q._file;
    if (!ID.test(q.id ?? '')) errors.push(`${where}: invalid id`);
    if (quizIds.has(q.id)) errors.push(`${where}: duplicate id "${q.id}"`);
    quizIds.add(q.id);
    if (q.categoryId && !catIds.has(q.categoryId) && !opts.allowExistingCategories) {
      errors.push(`${where}: unknown category "${q.categoryId}"`);
    }
    if (q.status !== undefined && !STATUSES.has(q.status)) errors.push(`${where}.status: draft, published or archived`);
    loc(`${where}.title`, q.title);
    loc(`${where}.description`, q.description, { required: false });
    if (!Array.isArray(q.questions) || !q.questions.length) errors.push(`${where}.questions: at least one question`);
    (q.questions ?? []).forEach((qq, i) => {
      const w = `${where}.questions[${i}]`;
      loc(`${w}.prompt`, qq.prompt);
      loc(`${w}.explanation`, qq.explanation, { required: false });
      if (!Array.isArray(qq.options) || qq.options.length < 2) errors.push(`${w}.options: at least two`);
      (qq.options ?? []).forEach((o, j) => loc(`${w}.options[${j}]`, o));
      if (!(Number.isInteger(qq.correctIndex) && qq.correctIndex >= 0 && qq.correctIndex < (qq.options ?? []).length)) {
        errors.push(`${w}.correctIndex: must point at one of the options`);
      }
      if (qq.articleId && !articleIds.has(qq.articleId)) {
        warnings.push(`${w}.articleId: "${qq.articleId}" is not in this package (fine if it is already in Firestore)`);
      }
    });
  }

  return { errors, warnings };
}

// ------------------------------------------------------- to Firestore
const en = (v) => (v && typeof v === 'object' ? v.en : undefined);
const tr = (v, lang) => (v && typeof v === 'object' ? v[lang] : undefined);
const prune = (o) => {
  if (Array.isArray(o)) return o.map(prune);
  if (o && typeof o === 'object') {
    return Object.fromEntries(Object.entries(o).filter(([, v]) => v !== undefined).map(([k, v]) => [k, prune(v)]));
  }
  return o;
};
const otherLangs = (pkg) => (pkg.manifest.languages ?? []).filter((l) => l !== 'en');

/** Stable per-file token so re-importing the same picture keeps its URL. */
export const imageToken = (bytes) => {
  const h = createHash('sha256').update(bytes).digest('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20, 32)}`;
};

export const storagePathFor = (pkg, rel) => `content/${pkg.manifest.packageId}/${rel.replace(/^\.?\/*/, '')}`;

/**
 * Builds every Firestore document for a package.
 * imageUrls: map from package-relative image path to its download URL.
 */
export function toFirestoreDocs(pkg, { imageUrls = {}, publish = false } = {}) {
  const { manifest: m } = pkg;
  const langs = otherLangs(pkg);
  const stamp = { packageId: m.packageId, sourceId: m.source.id };

  const source = prune({
    name: en(m.source.name),
    creditLine: en(m.source.creditLine),
    url: m.source.url,
    lastPackageId: m.packageId,
    i18n: Object.fromEntries(langs.map((l) => [l, prune({ name: tr(m.source.name, l), creditLine: tr(m.source.creditLine, l) })])),
  });

  const categories = pkg.categories.map((c) => ({
    id: c.id,
    data: prune({
      title: en(c.title), description: en(c.description) ?? '', icon: c.icon, accent: c.accent, order: c.order ?? 0,
      parentId: c.parentId,
      ...stamp,
      i18n: Object.fromEntries(langs.map((l) => [l, prune({ title: tr(c.title, l), description: tr(c.description, l) })])),
    }),
  }));

  const articles = pkg.articles.map((a) => {
    const status = publish ? 'published' : (a.status ?? 'draft');
    const hero = a.hero ? {
      imageUrl: imageUrls[a.hero.image] ?? null,
      altText: en(a.hero.altText),
      credit: en(a.hero.credit),
      labels: (a.hero.labels ?? []).map((l) => ({ text: en(l.text), x: l.x, y: l.y, detail: en(l.detail) })),
    } : undefined;
    const i18n = Object.fromEntries(langs.map((l) => [l, prune({
      title: tr(a.title, l),
      subtitle: tr(a.subtitle, l),
      summary: tr(a.summary, l),
      juniorSummary: tr(a.juniorSummary, l),
      creditLine: tr(m.source.creditLine, l),
      when: a.when?.label ? { label: tr(a.when.label, l) } : undefined,
      place: a.place?.label ? { label: tr(a.place.label, l) } : undefined,
      hero: a.hero ? {
        altText: tr(a.hero.altText, l),
        credit: tr(a.hero.credit, l),
        labels: (a.hero.labels ?? []).map((x) => ({ text: tr(x.text, l), detail: tr(x.detail, l) })),
      } : undefined,
      sections: (a.sections ?? []).map((s) => ({
        heading: tr(s.heading, l), body: tr(s.body, l), juniorBody: tr(s.juniorBody, l),
        blocks: s.blocks?.length ? s.blocks.map((b, j) => blockFor(b, l, j)) : undefined,
      })),
      keyFacts: (a.keyFacts ?? []).map((f) => ({ label: tr(f.label, l), value: tr(f.value, l) })),
      glossary: (a.glossary ?? []).map((g) => ({ term: tr(g.term, l), definition: tr(g.definition, l) })),
    })]));
    const allLangs = ['en', ...langs];
    return {
      id: a.id,
      status,
      data: prune({
        title: en(a.title),
        categoryId: a.categoryId,
        status,
        readingMinutes: a.readingMinutes ?? Math.max(1, Math.round((a.sections ?? []).length * 0.8)),
        summary: en(a.summary),
        juniorSummary: en(a.juniorSummary),
        contentType: a.contentType && a.contentType !== 'article' ? a.contentType : undefined,
        subtitle: en(a.subtitle),
        hero,
        sections: (a.sections ?? []).map((s) => ({
          heading: en(s.heading), body: en(s.body), juniorBody: en(s.juniorBody),
          blocks: s.blocks?.length ? s.blocks.map((b, j) => blockFor(b, 'en', j)) : undefined,
        })),
        keyFacts: (a.keyFacts ?? []).map((f) => ({ label: en(f.label), value: en(f.value) })),
        glossary: (a.glossary ?? []).map((g) => ({ term: en(g.term), definition: en(g.definition) })),
        relatedIds: a.relatedIds ?? [],
        sources: (a.sources ?? []).map((s) => ({ id: s.id, title: s.title, url: s.url })),
        when: a.when ? { start: a.when.start, end: a.when.end, label: en(a.when.label) } : undefined,
        // 4 decimals (about 10 m), as the portal stores them.
        place: a.place ? { lat: Math.round(a.place.lat * 1e4) / 1e4, lng: Math.round(a.place.lng * 1e4) / 1e4, label: en(a.place.label) } : undefined,
        connections: a.connections?.length
          ? a.connections.filter((c) => c.articleId !== a.id).map((c) => ({ type: c.type, articleId: c.articleId }))
          : undefined,
        connectionIds: a.connections?.length
          ? [...new Set(a.connections.filter((c) => c.articleId !== a.id).map((c) => c.articleId))]
          : undefined,
        searchTerms: searchTerms(
          allLangs.map((l) => tr(a.title, l)),
          allLangs.flatMap((l) => a.keywords?.[l] ?? []),
        ),
        creditLine: en(m.source.creditLine),
        ...stamp,
        i18n,
      }),
    };
  });

  const quizzes = pkg.quizzes.map((q) => {
    const status = publish ? 'published' : (q.status ?? 'draft');
    return {
      id: q.id,
      status,
      data: prune({
        title: en(q.title), description: en(q.description) ?? '', categoryId: q.categoryId ?? null,
        status, order: q.order ?? 0, ...stamp,
        questions: q.questions.map((qq) => ({
          prompt: en(qq.prompt), options: qq.options.map(en), correctIndex: qq.correctIndex,
          explanation: en(qq.explanation) ?? '', articleId: qq.articleId,
        })),
        i18n: Object.fromEntries(langs.map((l) => [l, prune({
          title: tr(q.title, l), description: tr(q.description, l),
          questions: q.questions.map((qq) => ({
            prompt: tr(qq.prompt, l),
            // Only a complete set of options is used, so answers never mix languages.
            options: qq.options.every((o) => tr(o, l)) ? qq.options.map((o) => tr(o, l)) : undefined,
            explanation: tr(qq.explanation, l),
          })),
        })])),
      }),
    };
  });

  // Picture rights for the media library (one entry per image file).
  const media = [];
  const seenImages = new Set();
  for (const a of pkg.articles) {
    const rel = a.hero?.image;
    if (!rel || seenImages.has(rel)) continue;
    seenImages.add(rel);
    const file = imagePath(pkg, rel);
    media.push({
      id: `${m.packageId}--${rel.replace(/[^A-Za-z0-9_-]+/g, '-').replace(/^-+|-+$/g, '')}`.slice(0, 150),
      data: prune({
        url: imageUrls[rel] ?? null,
        path: storagePathFor(pkg, rel),
        contentType: IMAGE_TYPES[extname(rel).toLowerCase()],
        bytes: file && existsSync(file) ? statSync(file).size : 0,
        title: (en(a.title) ?? rel).slice(0, 200),
        alt: (en(a.hero.altText) ?? '').slice(0, 500),
        credit: (en(a.hero.credit) ?? '').slice(0, 300),
        licence: a.hero.licence,
        sourceUrl: a.hero.sourceUrl ?? '',
        packageId: m.packageId,
      }),
    });
  }

  // Registry entry the admin portal lists (Sources & packages page).
  const pkgDoc = prune({
    packageId: m.packageId,
    version: m.version,
    sourceId: m.source.id,
    sourceName: en(m.source.name),
    languages: ['en', ...langs],
    counts: {
      categories: categories.length,
      articles: articles.length,
      quizzes: quizzes.length,
      images: imagesUsed(pkg).length,
    },
    published: publish,
  });

  return {
    source: { id: m.source.id, data: source },
    package: { id: m.packageId, data: pkgDoc },
    categories, articles, quizzes, media,
  };
}

/** Every distinct hero image path used by the package. */
export const imagesUsed = (pkg) => [...new Set(pkg.articles.map((a) => a.hero?.image).filter(Boolean))];
