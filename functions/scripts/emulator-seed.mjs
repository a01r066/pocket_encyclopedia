// Local testing only: creates staff accounts in the Auth emulator.
//   firebase emulators:start --only auth,firestore,storage,functions --project demo-encyclopedia
//   cd functions && npm run emulator-seed
// Then sign in to the portal (flutter run -d chrome --dart-define=USE_EMULATORS=true)
// as admin@example.com or editor@example.com, password "password".
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

if (!process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
}
initializeApp({ projectId: 'demo-encyclopedia' });
const auth = getAuth();
const people = [
  ['admin@example.com', 'Ada Admin', 'admin'],
  ['editor@example.com', 'Ed Editor', 'editor'],
  ['reader@example.com', 'Rita Reader', null],
];
for (const [email, displayName, role] of people) {
  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch {
    user = await auth.createUser({ email, displayName, password: 'password' });
  }
  await auth.setCustomUserClaims(user.uid, role ? { role } : null);
  console.log(`${email} (${role ?? 'reader'})`);
}
console.log('Password for all: password');
