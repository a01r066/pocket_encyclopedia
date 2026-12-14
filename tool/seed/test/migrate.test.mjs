import { test } from 'node:test';
import assert from 'node:assert/strict';

import { checkMigrations, isFullyTranslated, migrations, pending, runMigrations } from '../migrations.mjs';

const REMOVE = Symbol('remove');

/** Just enough of the Admin SDK Firestore for the runner. */
function fakeDb(data) {
  const store = structuredClone(data);
  const ref = (col, id) => ({
    id,
    path: `${col}/${id}`,
    async get() {
      const d = store[col]?.[id];
      return { exists: !!d, data: () => (d ? structuredClone(d) : undefined) };
    },
    async set(value, { merge } = {}) {
      store[col] ??= {};
      store[col][id] = merge ? { ...(store[col][id] ?? {}), ...structuredClone(value) } : structuredClone(value);
    },
  });
  const apply = (r, patch) => {
    const [col, id] = r.path.split('/');
    const doc = store[col][id];
    for (const [k, v] of Object.entries(patch)) {
      if (v === REMOVE) delete doc[k];
      else doc[k] = v;
    }
  };
  return {
    store,
    commits: 0,
    collection(col) {
      return {
        doc: (id) => ref(col, id),
        async get() {
          const docs = Object.entries(store[col] ?? {}).map(([id, d]) => ({ id, ref: ref(col, id), data: () => structuredClone(d) }));
          return { docs, size: docs.length };
        },
      };
    },
    batch() {
      const ops = [];
      const db = this;
      return {
        update: (r, patch) => ops.push([r, patch]),
        async commit() {
          db.commits++;
          ops.forEach(([r, p]) => apply(r, p));
        },
      };
    },
  };
}

const vi = { title: 'Núi lửa', summary: 'Đá nóng', sections: [{ heading: 'Vì sao', body: 'Áp suất' }] };
const data = () => ({
  articles: {
    a: { title: 'A', summary: 'S', sections: [{ heading: 'H', body: 'B' }], publishedAt: 'P1', i18n: { vi } },
    b: { title: 'B', summary: 'S', sections: [{ heading: 'H', body: 'B' }], updatedAt: 'U', i18n: { vi: { title: 'B vi' } } },
    c: { title: 'C', summary: 'S', updatedAt: 'U', translation: { vi: 'complete', viOutdated: true } },
  },
  categories: {
    earth: { title: 'Earth' },
    forces: { title: 'Forces', parentId: 'earth' },
    deep: { title: 'Deep', parentId: 'forces' },
    lost: { title: 'Lost', parentId: 'nowhere' },
    blank: { title: 'Blank', parentId: '' },
  },
});

test('the list is numbered and complete', () => {
  assert.deepEqual(checkMigrations(), []);
  assert.deepEqual(checkMigrations([{ id: 2, name: 'x', collection: 'a', change() {} }]), ['migration 0: ids must be 1, 2, 3 … in order']);
  assert.deepEqual(pending([{ id: 1 }, { id: 3 }]).map((m) => m.id), [2]);
});

test('translation rule matches the app', () => {
  assert.equal(isFullyTranslated({ title: 'A', summary: 'S', sections: [{ heading: 'H', body: 'B' }], i18n: { vi } }), true);
  assert.equal(isFullyTranslated({ title: 'A', summary: 'S', sections: [{}, {}], i18n: { vi } }), false);
});

test('runs pending migrations once and records them', async () => {
  const db = fakeDb(data());
  const lines = [];
  const first = await runMigrations(db, { remove: REMOVE, now: 'NOW', log: (l) => lines.push(l) });
  assert.deepEqual(first, [{ id: 1, changed: 1 }, { id: 2, changed: 2 }, { id: 3, changed: 3 }]);
  const { articles, categories, config } = db.store;
  assert.equal(articles.a.updatedAt, 'P1');
  assert.deepEqual(articles.a.translation, { vi: 'complete', viOutdated: false });
  assert.deepEqual(articles.b.translation, { vi: 'partial', viOutdated: false });
  assert.deepEqual(articles.c.translation, { vi: 'complete', viOutdated: true }, 'existing status kept');
  assert.equal(categories.forces.parentId, 'earth');
  assert.equal('parentId' in categories.deep, false);
  assert.equal('parentId' in categories.lost, false);
  assert.equal('parentId' in categories.blank, false);
  assert.equal(config.schema.version, 3);
  assert.equal(config.schema.applied.length, 3);
  // Second run: nothing to do.
  const again = await runMigrations(db, { remove: REMOVE, now: 'LATER', log: (l) => lines.push(l) });
  assert.deepEqual(again, []);
  assert.match(lines.at(-1), /version 3; nothing to do/);
});

test('a dry run changes nothing', async () => {
  const db = fakeDb(data());
  const result = await runMigrations(db, { dryRun: true, remove: REMOVE, now: 'NOW', log: () => {} });
  assert.equal(result.length, migrations.length);
  assert.equal(db.commits, 0);
  assert.equal(db.store.config, undefined);
  assert.equal(db.store.articles.a.updatedAt, undefined);
});
