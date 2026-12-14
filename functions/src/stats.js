// First-party, aggregate-only usage counts (no user ids, no device ids).
// The app sends small batches of counters; we add them to one document per
// day: stats/daily/days/{yyyy-MM-dd}. Trending is computed from those.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

const ID = /^[a-z0-9][a-z0-9-]{0,99}$/;
const TERM = /^[\p{L}\p{N}]{2,24}$/u;
export const LIMITS = { articles: 50, perArticle: 50, searches: 200, terms: 10 };
export const ZERO_TERM_DAYS = 30;
export const DAY_DOC_DAYS = 400;

/** yyyy-MM-dd for [date] in UTC. */
export const dayKey = (date) => date.toISOString().slice(0, 10);

const count = (v, max) => (Number.isInteger(v) && v > 0 ? Math.min(v, max) : 0);

/**
 * Keeps only what we count: article views by id, number of searches, number
 * of searches that found nothing, and those searches' words (single
 * lower-case words, so no sentences or contact details are stored).
 */
export function sanitizeUsage(data) {
  const out = { views: {}, searches: 0, zeroResults: 0, zeroTerms: [], platform: 'other', language: 'en' };
  if (!data || typeof data !== 'object') return out;
  const views = data.views && typeof data.views === 'object' ? data.views : {};
  for (const [id, n] of Object.entries(views).slice(0, LIMITS.articles)) {
    if (ID.test(id) && count(n, LIMITS.perArticle)) out.views[id] = count(n, LIMITS.perArticle);
  }
  out.searches = count(data.searches, LIMITS.searches);
  out.zeroResults = Math.min(count(data.zeroResults, LIMITS.searches), out.searches);
  const terms = Array.isArray(data.zeroTerms) ? data.zeroTerms : [];
  out.zeroTerms = [...new Set(terms.filter((t) => typeof t === 'string').map((t) => t.toLowerCase()).filter((t) => TERM.test(t)))]
    .slice(0, LIMITS.terms);
  if (['android', 'ios', 'web'].includes(data.platform)) out.platform = data.platform;
  if (data.language === 'vi') out.language = 'vi';
  return out;
}

/** Field increments for one batch. */
export function usageUpdate(u) {
  const inc = (n) => FieldValue.increment(n);
  const update = { updatedAt: FieldValue.serverTimestamp() };
  let views = 0;
  for (const [id, n] of Object.entries(u.views)) {
    update[`views.${id}`] = inc(n);
    views += n;
  }
  if (views) update.totalViews = inc(views);
  if (u.searches) update.searches = inc(u.searches);
  if (u.zeroResults) update.zeroResults = inc(u.zeroResults);
  for (const t of u.zeroTerms) update[`zeroTerms.${t}`] = inc(1);
  update[`platforms.${u.platform}`] = inc(1);
  update[`languages.${u.language}`] = inc(1);
  return update;
}

export async function recordUsage(db, data, now = new Date()) {
  const u = sanitizeUsage(data);
  const empty = !Object.keys(u.views).length && !u.searches;
  if (empty) return { recorded: false };
  const ref = db.collection('stats').doc('daily').collection('days').doc(dayKey(now));
  // update() needs the doc; set+merge with dotted keys would create literal
  // field names, so create the day first.
  await ref.set({ day: dayKey(now) }, { merge: true });
  await ref.update(usageUpdate(u));
  return { recorded: true };
}

/** Article ids by views over [days], most viewed first. */
export function topArticles(dayDocs, limit = 10) {
  const totals = new Map();
  for (const d of dayDocs) {
    for (const [id, n] of Object.entries(d.views ?? {})) totals.set(id, (totals.get(id) ?? 0) + (Number(n) || 0));
  }
  return [...totals.entries()].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, limit).map(([id]) => id);
}

/**
 * Daily job: trending = most viewed published articles in the last 7 days.
 * Also forgets zero-result words after 30 days and day documents after
 * about 13 months.
 */
export async function computeTrending(db, now = new Date()) {
  const days = db.collection('stats').doc('daily').collection('days');
  const from = dayKey(new Date(now.getTime() - 6 * 86400000));
  const recent = await days.where('day', '>=', from).get();
  const candidates = topArticles(recent.docs.map((d) => d.data()), 30);
  const published = [];
  for (let i = 0; i < candidates.length; i += 30) {
    const chunk = candidates.slice(i, i + 30);
    const snap = await db.collection('articles').where('status', '==', 'published')
      .where('__name__', 'in', chunk.map((id) => db.collection('articles').doc(id))).get();
    const ok = new Set(snap.docs.map((d) => d.id));
    published.push(...chunk.filter((id) => ok.has(id)));
  }
  const articleIds = published.slice(0, 10);
  await db.collection('stats').doc('trending').set({ articleIds, updatedAt: FieldValue.serverTimestamp() });

  const forgetTerms = await days.where('day', '<', dayKey(new Date(now.getTime() - ZERO_TERM_DAYS * 86400000))).get();
  for (const d of forgetTerms.docs) {
    if (d.data().zeroTerms) await d.ref.update({ zeroTerms: FieldValue.delete() });
  }
  const old = await days.where('day', '<', dayKey(new Date(now.getTime() - DAY_DOC_DAYS * 86400000))).get();
  for (const d of old.docs) await d.ref.delete();
  return { articleIds };
}

/** Publishes scheduled articles whose time has come. */
/** Collections whose items can be scheduled from the portal. */
export const SCHEDULABLE = ['articles', 'quizzes', 'paths', 'collections', 'answers', 'fieldGuides'];

export async function publishScheduled(db, now = new Date()) {
  const published = [];
  for (const col of SCHEDULABLE) {
    const due = await db.collection(col)
      .where('status', '==', 'scheduled')
      .where('scheduledAt', '<=', Timestamp.fromDate(now))
      .get();
    for (const d of due.docs) {
      const data = d.data();
      await d.ref.update({
        status: 'published',
        publishedAt: data.publishedAt ?? data.scheduledAt,
        scheduledAt: FieldValue.delete(),
        reviewNote: FieldValue.delete(),
        updatedAt: FieldValue.serverTimestamp(),
        updatedBy: 'scheduler',
      });
      await db.collection('adminAudit').add({
        action: 'publishScheduled', by: 'scheduler', target: `${col}/${d.id}`, at: FieldValue.serverTimestamp(),
      });
      published.push(`${col}/${d.id}`);
    }
  }
  return { published };
}
