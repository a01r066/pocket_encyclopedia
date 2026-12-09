#!/usr/bin/env node
// Validate a content package without touching Firebase.
//   node validate.mjs <package-dir> [--allow-existing-categories]
// Exit code 1 when there are errors; warnings never fail.

import { loadPackage, validatePackage } from './lib.mjs';

const args = process.argv.slice(2);
const dir = args.find((a) => !a.startsWith('--'));
if (!dir) {
  console.error('Usage: node validate.mjs <package-dir> [--allow-existing-categories]');
  process.exit(2);
}

let pkg;
try {
  pkg = loadPackage(dir);
} catch (e) {
  console.error(`x ${e.message}`);
  process.exit(1);
}
const { errors, warnings } = validatePackage(pkg, {
  allowExistingCategories: args.includes('--allow-existing-categories'),
});
for (const w of warnings) console.warn(`! ${w}`);
for (const e of errors) console.error(`x ${e}`);
const summary = `${pkg.manifest.packageId}: ${pkg.categories.length} categories, ${pkg.articles.length} articles, ` +
  `${pkg.quizzes.length} quizzes, languages ${(pkg.manifest.languages ?? []).join('+')}`;
if (errors.length) {
  console.error(`\n${errors.length} error(s), ${warnings.length} warning(s) in ${summary}`);
  process.exit(1);
}
console.log(`OK ${summary}${warnings.length ? ` (${warnings.length} warning(s))` : ''}`);
