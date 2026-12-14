// Account deletion from the app (App Store guideline 5.1.1(v), Google Play
// account deletion policy). Removes everything stored for the account and
// the sign-in itself. Store and PayPal subscriptions are billed by the store
// or PayPal and must be cancelled there; the app says so before deleting.

/** Deletes every document under users/{uid}, the account's entitlement and
 * its purchase links, then the Firebase Auth user. Idempotent. */
export async function deleteAccount(auth, db, uid) {
  const userRef = db.collection('users').doc(uid);
  // recursiveDelete handles every subcollection (bookmarks, history, …).
  await db.recursiveDelete(userRef);
  await db.collection('entitlements').doc(uid).delete();
  const links = await db.collection('purchaseLinks').where('uid', '==', uid).get();
  for (let i = 0; i < links.docs.length; i += 400) {
    const batch = db.batch();
    links.docs.slice(i, i + 400).forEach((d) => batch.delete(d.ref));
    await batch.commit();
  }
  try {
    await auth.deleteUser(uid);
  } catch (e) {
    if (e?.code !== 'auth/user-not-found') throw e;
  }
  return { deleted: true, purchaseLinks: links.size };
}
