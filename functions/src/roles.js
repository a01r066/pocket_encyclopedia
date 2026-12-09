// Staff roles live in the `role` custom claim. Firestore and Storage rules
// read the same claim (firebase/firestore.rules).
import { HttpsError } from 'firebase-functions/https';

export const ROLES = ['editor', 'admin'];

/** Throws unless the caller of a callable function is signed in as an admin. */
export function requireAdmin(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  if (request.auth.token?.role !== 'admin') {
    throw new HttpsError('permission-denied', 'Only admins can do this.');
  }
  return request.auth.uid;
}

/** A string argument from the request, trimmed; throws if missing. */
export function requireString(data, name, { max = 200 } = {}) {
  const v = typeof data?.[name] === 'string' ? data[name].trim() : '';
  if (!v || v.length > max) throw new HttpsError('invalid-argument', `${name} is required.`);
  return v;
}
