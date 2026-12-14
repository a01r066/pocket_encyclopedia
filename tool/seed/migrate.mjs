#!/usr/bin/env node
// Applies data migrations (migrations.mjs) to a Firestore project with the
// Admin SDK. Each runs once; config/schema records what was applied.
//
//   cd tool/seed && npm install
//   node migrate.mjs --list                                   # show migrations
//   FIRESTORE_EMULATOR_HOST=localhost:8080 node migrate.mjs --project demo-encyclopedia
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate.mjs --project pocketencyclopedia-dev --dry-run
//   GOOGLE_APPLICATION_CREDENTIALS=key.json node migrate.mjs --project pocketencyclopedia-b7757 --allow-prod
//
// Run it on dev first, check the result, then on prod with --allow-prod.

import { checkMigrations, migrations, runMigrations } from './migrations.mjs';

const args = process.argv.slice(2);
const flag = (name) => args.includes(`--${name}`);
const option = (name) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : undefined;
};

const problems = checkMigrations();
if (problems.length) {
  console.error(problems.join('\n'));
  process.exit(1);
}

if (flag('list')) {
  for (const m of migrations) console.log(`#${m.id} ${m.collection}: ${m.name}`);
  process.exit(0);
}

const projectId = option('project');
if (!projectId) {
  console.error('Pass --project <id> (or --list).');
  process.exit(64);
}
const looksSafe = /(^demo-|-dev$|-dev-)/.test(projectId) || process.env.FIRESTORE_EMULATOR_HOST;
if (!looksSafe && !flag('allow-prod')) {
  console.error(`${projectId} looks like production. Run on dev first, then add --allow-prod.`);
  process.exit(1);
}

const { initializeApp } = await import('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } = await import('firebase-admin/firestore');
initializeApp({ projectId });
const results = await runMigrations(getFirestore(), {
  dryRun: flag('dry-run'),
  remove: FieldValue.delete(),
  now: Timestamp.now(),
});
console.log(results.length ? 'Done.' : '');
