// Versioned data migrations for Firestore (BACKLOG EP-004). Each one is
// numbered, runs once per project (recorded in config/schema) and is safe to
// run again: it only changes documents that still need it.
//
// To add one: append { id: <next number>, name, collection, change(doc) }
// below. change() gets a document's data and returns the fields to update
// (FieldValue.delete() is passed in as `remove`), or null to leave it.
// Never edit or renumber a migration that has run on dev or prod.

const filled = (v) => typeof v === 'string' && v.trim().length > 0;

/** The app's one-language rule (lib/core/firestore/localized_json.dart). */
export function isFullyTranslated(doc, lang = 'vi') {
  const o = doc?.i18n?.[lang];
  if (!o || !filled(o.title) || !filled(o.summary)) return false;
  const base = Array.isArray(doc.sections) ? doc.sections : [];
  const t = Array.isArray(o.sections) ? o.sections : [];
  if (t.length < base.length) return false;
  return base.every((_, i) => filled(t[i]?.heading) && filled(t[i]?.body));
}

function hasSomeTranslation(doc, lang = 'vi') {
  const o = doc?.i18n?.[lang];
  if (!o) return false;
  return [o.title, o.subtitle, o.summary, ...(o.sections ?? []).flatMap((s) => [s?.heading, s?.body])].some(filled);
}

export const migrations = [
  {
    id: 1,
    name: 'Articles get updatedAt (Recently updated, sitemap)',
    collection: 'articles',
    change(doc, { now }) {
      if (doc.updatedAt) return null;
      return { updatedAt: doc.publishedAt ?? now };
    },
  },
  {
    id: 2,
    name: 'Articles get translation status (portal Translations page)',
    collection: 'articles',
    change(doc) {
      if (doc.translation && typeof doc.translation.vi === 'string') return null;
      const vi = isFullyTranslated(doc) ? 'complete' : hasSomeTranslation(doc) ? 'partial' : 'missing';
      return { translation: { vi, viOutdated: false } };
    },
  },
  {
    id: 3,
    name: 'Subjects: empty parentId removed; sub-subjects only one level deep',
    collection: 'categories',
    change(doc, { remove, all }) {
      if (doc.parentId === undefined || doc.parentId === null) return null;
      if (doc.parentId === '' || doc.parentId === doc.id) return { parentId: remove };
      const parent = all.get(doc.parentId);
      // Unknown parent or a parent that is itself a sub-subject: move to the top.
      if (!parent || (parent.parentId && parent.parentId !== '')) return { parentId: remove };
      return null;
    },
  },
];

/** Migrations not yet applied, in order. */
export function pending(applied, list = migrations) {
  const done = new Set(applied.map((a) => a.id));
  return [...list].sort((a, b) => a.id - b.id).filter((m) => !done.has(m.id));
}

/** Checks the list itself: unique increasing ids, names, a change(). */
export function checkMigrations(list = migrations) {
  const out = [];
  list.forEach((m, i) => {
    if (!Number.isInteger(m.id) || m.id !== i + 1) out.push(`migration ${i}: ids must be 1, 2, 3 … in order`);
    if (!filled(m.name)) out.push(`migration ${m.id}: needs a name`);
    if (!filled(m.collection)) out.push(`migration ${m.id}: needs a collection`);
    if (typeof m.change !== 'function') out.push(`migration ${m.id}: needs change(doc)`);
  });
  return out;
}

/**
 * Runs pending migrations against [db] (Admin SDK Firestore). Writes in
 * batches of 400 and records each finished migration in config/schema.
 * With dryRun, only counts.
 */
export async function runMigrations(db, { dryRun = false, remove, now, log = console.log, list = migrations } = {}) {
  const problems = checkMigrations(list);
  if (problems.length) throw new Error(problems.join('\n'));
  const schemaRef = db.collection('config').doc('schema');
  const schema = (await schemaRef.get()).data() ?? {};
  const applied = Array.isArray(schema.applied) ? schema.applied : [];
  const todo = pending(applied, list);
  if (todo.length === 0) {
    log(`Schema is at version ${schema.version ?? 0}; nothing to do.`);
    return [];
  }
  const results = [];
  for (const m of todo) {
    const snap = await db.collection(m.collection).get();
    const all = new Map(snap.docs.map((d) => [d.id, { id: d.id, ...d.data() }]));
    const changes = [];
    for (const d of snap.docs) {
      const patch = m.change({ id: d.id, ...d.data() }, { remove, now, all });
      if (patch && Object.keys(patch).length) changes.push([d.ref, patch]);
    }
    log(`${dryRun ? '[dry run] ' : ''}#${m.id} ${m.name}: ${changes.length} of ${snap.size} ${m.collection} to change`);
    if (!dryRun) {
      for (let i = 0; i < changes.length; i += 400) {
        const batch = db.batch();
        for (const [ref, patch] of changes.slice(i, i + 400)) batch.update(ref, patch);
        await batch.commit();
      }
      applied.push({ id: m.id, name: m.name, changed: changes.length, at: now });
      await schemaRef.set({ version: m.id, applied }, { merge: true });
    }
    results.push({ id: m.id, changed: changes.length });
  }
  return results;
}
