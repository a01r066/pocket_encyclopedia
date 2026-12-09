// Grants or clears a staff role from your Mac (Application Default
// Credentials). Use it once to make the first admin; after that, admins
// manage roles in the portal's Users page.
//
//   npm run grant-role -- --project pocketencyclopedia-dev --email you@example.com --role admin
//   npm run grant-role -- --project pocketencyclopedia-dev --email someone@example.com --role none
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const arg = (name) => {
  const i = process.argv.indexOf(`--${name}`);
  return i > 0 ? process.argv[i + 1] : undefined;
};
const projectId = arg('project');
const email = arg('email');
const role = arg('role');
if (!projectId || !email || !['admin', 'editor', 'none'].includes(role)) {
  console.error('Usage: npm run grant-role -- --project <id> --email <email> --role admin|editor|none');
  process.exit(2);
}

initializeApp({ projectId });
const auth = getAuth();
let user;
try {
  user = await auth.getUserByEmail(email);
} catch {
  console.error(`No account for ${email} in ${projectId}. Sign up in the app or portal first.`);
  process.exit(1);
}
const claims = { ...(user.customClaims ?? {}) };
const before = claims.role ?? null;
if (role === 'none') delete claims.role; else claims.role = role;
await auth.setCustomUserClaims(user.uid, Object.keys(claims).length ? claims : null);
await getFirestore().collection('adminAudit').add({
  action: 'setUserRole', by: 'cli', target: user.uid, email, from: before,
  to: role === 'none' ? null : role, at: FieldValue.serverTimestamp(),
});
console.log(`${email} in ${projectId}: role ${before ?? 'none'} -> ${role}. They need to sign out and in again (or press "Check again").`);
