#!/usr/bin/env node
// Import a content package into Firestore + Cloud Storage. See docs/content-package.md.
//
//   node import.mjs <package-dir> --project <id> [--dry-run] [--publish]
//                   [--allow-existing-categories] [--bucket <name>] [--allow-prod]
//   node import.mjs --remove-package <packageId> --project <id> [--bucket <name>] [--allow-prod]
//
// Auth: Application Default Credentials (gcloud auth application-default login).
// With FIRESTORE_EMULATOR_HOST / FIREBASE_STORAGE_EMULATOR_HOST set, talks to
// the emulators instead.

import { readFileSync } from 'node:fs';
import { extname } from 'node:path';
import {
  IMAGE_TYPES, imagePath, imageToken, imagesUsed, loadPackage, storagePathFor, toFirestoreDocs, validatePackage,
} from './lib.mjs';

const args = process.argv.slice(2);
const flag = (n) => args.includes(`--${n}`);
const option = (n) => {
  const i = args.indexOf(`--${n}`);
  return i >= 0 ? args[i + 1] : undefined;
};
const optionValues = new Set(['project', 'bucket', 'remove-package'].map((n) => option(n)));
const dir = args.find((a) => !a.startsWith('--') && !optionValues.has(a));

const projectId = option('project');
const removeId = option('remove-package');
if (!projectId || (!dir && !removeId)) {
  console.error('Usage: node import.mjs <package-dir> --project <id> [--dry-run] [--publish] ...\n' +
    '       node import.mjs --remove-package <packageId> --project <id>');
  process.exit(2);
}

const emulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
if (!emulator && !/(dev|demo|staging|test)/i.test(projectId) && !flag('allow-prod')) {
  console.error(`Refusing to write to "${projectId}" (looks like production). Pass --allow-prod to confirm.`);
  process.exit(1);
}
const bucketName = option('bucket') ?? `${projectId}.firebasestorage.app`;

const dryRun = flag('dry-run');
let pkg;
let docs;
if (!removeId) {
  pkg = loadPackage(dir);
  const { errors, warnings } = validatePackage(pkg, {
    allowExistingCategories: flag('allow-existing-categories'),
  });
  for (const w of warnings) console.warn(`! ${w}`);
  if (errors.length) {
    for (const e of errors) console.error(`x ${e}`);
    console.error(`\n${errors.length} error(s): nothing imported. Run validate.mjs for details.`);
    process.exit(1);
  }
  docs = toFirestoreDocs(pkg, { publish: flag('publish') });
  const counts = (xs) => `${xs.length} (${xs.filter((x) => x.status === 'published').length} published)`;
  console.log(`Package ${pkg.manifest.packageId} -> ${projectId}${emulator ? ' (emulator)' : ''}`);
  console.log(`  source:     ${docs.source.id}`);
  console.log(`  categories: ${docs.categories.length}`);
  console.log(`  articles:   ${counts(docs.articles)}`);
  console.log(`  quizzes:    ${counts(docs.quizzes)}`);
  console.log(`  images:     ${imagesUsed(pkg).length} -> gs://${bucketName}/content/${pkg.manifest.packageId}/`);
  if (dryRun) {
    console.log('Dry run: nothing written.');
    process.exit(0);
  }
}

const { initializeApp, applicationDefault } = await import('firebase-admin/app');
const { getFirestore, FieldValue } = await import('firebase-admin/firestore');
const { getStorage } = await import('firebase-admin/storage');
initializeApp(emulator ? { projectId, storageBucket: bucketName }
  : { projectId, storageBucket: bucketName, credential: applicationDefault() });
const db = getFirestore();
const bucket = getStorage().bucket(bucketName);

// ------------------------------------------------------------ remove
if (removeId) {
  let removed = 0;
  for (const col of ['articles', 'categories', 'quizzes', 'media']) {
    const snap = await db.collection(col).where('packageId', '==', removeId).get();
    for (let i = 0; i < snap.docs.length; i += 400) {
      const b = db.batch();
      snap.docs.slice(i, i + 400).forEach((d) => b.delete(d.ref));
      await b.commit();
    }
    removed += snap.size;
  }
  await db.collection('contentPackages').doc(removeId).delete();
  let files = 0;
  try {
    const [found] = await bucket.getFiles({ prefix: `content/${removeId}/` });
    await Promise.all(found.map((f) => f.delete()));
    files = found.length;
  } catch (e) {
    console.warn(`! Could not remove images from gs://${bucketName}: ${e.message}`);
  }
  console.log(`Removed ${removed} docs and ${files} images of package ${removeId}.`);
  console.log('The contentSources entry is kept, because other packages may share it.');
  process.exit(0);
}

// ------------------------------------------------------------ upload
function downloadUrl(path, token) {
  const host = process.env.FIREBASE_STORAGE_EMULATOR_HOST;
  const base = host ? `http://${host}` : 'https://firebasestorage.googleapis.com';
  return `${base}/v0/b/${bucketName}/o/${encodeURIComponent(path)}?alt=media&token=${token}`;
}

const imageUrls = {};
for (const rel of imagesUsed(pkg)) {
  const file = imagePath(pkg, rel);
  const bytes = readFileSync(file);
  const token = imageToken(bytes);
  const destination = storagePathFor(pkg, rel);
  await bucket.file(destination).save(bytes, {
    resumable: false,
    metadata: {
      contentType: IMAGE_TYPES[extname(file).toLowerCase()],
      cacheControl: 'public, max-age=31536000',
      metadata: { firebaseStorageDownloadTokens: token, packageId: pkg.manifest.packageId },
    },
  });
  imageUrls[rel] = downloadUrl(destination, token);
  console.log(`  uploaded ${rel}`);
}

// ------------------------------------------------------------ write
docs = toFirestoreDocs(pkg, { imageUrls, publish: flag('publish') });
// Shown in the admin portal as "last changed by".
const stamp = { updatedAt: FieldValue.serverTimestamp(), updatedBy: `import:${pkg.manifest.packageId}` };
const writes = [
  ['contentSources', docs.source.id, docs.source.data],
  ['contentPackages', docs.package.id, { ...docs.package.data, importedAt: FieldValue.serverTimestamp() }],
  ...docs.categories.map((c) => ['categories', c.id, c.data]),
  ...docs.articles.map((a) => ['articles', a.id, {
    ...a.data,
    publishedAt: a.status === 'published' ? FieldValue.serverTimestamp() : null,
    // An editor sets these after checking the imported text.
    reviewedAt: null,
    reviewedBy: null,
  }]),
  ...docs.quizzes.map((q) => ['quizzes', q.id, q.data]),
  ...docs.media.map((x) => ['media', x.id, x.data]),
];
for (let i = 0; i < writes.length; i += 400) {
  const b = db.batch();
  for (const [col, id, data] of writes.slice(i, i + 400)) b.set(db.collection(col).doc(id), { ...data, ...stamp });
  await b.commit();
}
console.log(`Imported ${writes.length} docs from ${pkg.manifest.packageId}.`);
if (!flag('publish') && docs.articles.some((a) => a.status !== 'published')) {
  console.log('Some articles are drafts: check them, then re-run with --publish.');
}
