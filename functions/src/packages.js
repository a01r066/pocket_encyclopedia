import { HttpsError } from 'firebase-functions/https';
import { audit } from './audit.js';

const PACKAGE_ID = /^[a-z0-9][a-z0-9.-]{0,79}$/;
const CONTENT = ['articles', 'categories', 'quizzes'];

/**
 * Deletes everything a content package imported: its articles, categories
 * and quizzes, its pictures under `content/<packageId>/`, and its
 * `contentPackages` entry. The `contentSources` credit is kept because other
 * packages may share it. Mirrors `import.mjs --remove-package`.
 */
export async function removePackage(db, bucket, { actorUid, packageId }) {
  if (!PACKAGE_ID.test(packageId ?? '')) throw new HttpsError('invalid-argument', 'Invalid package id.');
  const removed = {};
  for (const col of CONTENT) {
    const snap = await db.collection(col).where('packageId', '==', packageId).get();
    for (let i = 0; i < snap.docs.length; i += 400) {
      const batch = db.batch();
      snap.docs.slice(i, i + 400).forEach((d) => batch.delete(d.ref));
      await batch.commit();
    }
    removed[col] = snap.size;
  }
  let images = 0;
  if (bucket) {
    const [files] = await bucket.getFiles({ prefix: `content/${packageId}/` });
    await Promise.all(files.map((f) => f.delete()));
    images = files.length;
  }
  await db.collection('contentPackages').doc(packageId).delete();
  await audit(db, { action: 'removePackage', by: actorUid, target: packageId, removed: { ...removed, images } });
  return { ...removed, images };
}
