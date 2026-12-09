import { HttpsError } from 'firebase-functions/https';
import { ROLES } from './roles.js';
import { audit } from './audit.js';

const isoOrNull = (s) => {
  const d = s ? new Date(s) : null;
  return d && !Number.isNaN(d.getTime()) ? d.toISOString() : null;
};

const toRow = (u, bookmarks) => ({
  uid: u.uid,
  email: u.email ?? null,
  displayName: u.displayName ?? null,
  disabled: u.disabled,
  role: ROLES.includes(u.customClaims?.role) ? u.customClaims.role : null,
  // Auth gives RFC 1123 strings ("Thu, 03 Dec 2026 …"); ISO 8601 parses everywhere.
  createdAt: isoOrNull(u.metadata.creationTime),
  lastSignInAt: isoOrNull(u.metadata.lastSignInTime),
  providers: u.providerData.map((p) => p.providerId),
  bookmarks,
});

/**
 * One page of accounts with their role and bookmark count, staff first.
 * Bookmark counts use count() aggregations, so no bookmark is read.
 */
export async function listUsers(auth, db, { pageToken, pageSize = 100 } = {}) {
  const size = Math.min(Math.max(Number(pageSize) || 100, 1), 1000);
  const page = await auth.listUsers(size, pageToken || undefined);
  const rows = await Promise.all(page.users.map(async (u) => {
    const agg = await db.collection('users').doc(u.uid).collection('bookmarks').count().get();
    return toRow(u, agg.data().count);
  }));
  rows.sort((a, b) => (b.role ? 1 : 0) - (a.role ? 1 : 0) || String(a.email).localeCompare(String(b.email)));
  return { users: rows, nextPageToken: page.pageToken ?? null };
}

/**
 * Sets or clears a user's staff role. Other custom claims are kept. The user
 * sees the change after their ID token refreshes (the portal forces this).
 */
export async function setUserRole(auth, db, { actorUid, uid, role }) {
  if (role !== null && !ROLES.includes(role)) {
    throw new HttpsError('invalid-argument', `role must be one of ${ROLES.join(', ')} or null.`);
  }
  if (uid === actorUid) {
    throw new HttpsError('failed-precondition', 'You cannot change your own role. Ask another admin.');
  }
  let user;
  try {
    user = await auth.getUser(uid);
  } catch {
    throw new HttpsError('not-found', 'No such user.');
  }
  const claims = { ...(user.customClaims ?? {}) };
  const before = claims.role ?? null;
  if (role) claims.role = role; else delete claims.role;
  await auth.setCustomUserClaims(uid, Object.keys(claims).length ? claims : null);
  await audit(db, { action: 'setUserRole', by: actorUid, target: uid, email: user.email ?? null, from: before, to: role });
  return toRow({ ...user, customClaims: claims }, null);
}
