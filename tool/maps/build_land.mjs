#!/usr/bin/env node
// Builds assets/maps/land_110m.json, the world outline the app's Map page
// draws (offline, no map service). Source: Natural Earth 1:110m land
// (public domain) as packaged by world-atlas (ISC licence).
//
//   cd tool/maps && npm install && node build_land.mjs
//
// Output: {"source": ..., "rings": [[lng, lat, lng, lat, ...], ...]} with
// coordinates rounded to 0.01°.

import { readFile, writeFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { feature } from 'topojson-client';

const here = dirname(fileURLToPath(import.meta.url));
const require = createRequire(import.meta.url);
const topo = JSON.parse(await readFile(require.resolve('world-atlas/land-110m.json'), 'utf8'));
const land = feature(topo, topo.objects.land);

const round = (v) => Math.round(v * 100) / 100;
const rings = [];
for (const f of land.features ?? [land]) {
  const g = f.geometry;
  const polygons = g.type === 'Polygon' ? [g.coordinates] : g.coordinates;
  for (const polygon of polygons) {
    // Outer rings only: lakes are too small to matter at this scale.
    const outer = polygon[0];
    const flat = [];
    for (const [lng, lat] of outer) flat.push(round(lng), round(lat));
    if (flat.length >= 6) rings.push(flat);
  }
}

const out = {
  source: 'Natural Earth 1:110m land (public domain), via world-atlas 2 (ISC). Built by tool/maps/build_land.mjs.',
  rings,
};
const path = join(here, '..', '..', 'assets', 'maps', 'land_110m.json');
await writeFile(path, JSON.stringify(out) + '\n');
console.log(`${rings.length} rings, ${rings.reduce((n, r) => n + r.length / 2, 0)} points → ${path}`);
