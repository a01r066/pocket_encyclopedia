import { FieldValue } from 'firebase-admin/firestore';

/** Appends to `adminAudit` (admins can read it; nobody writes it from the client). */
export const audit = (db, entry) =>
  db.collection('adminAudit').add({ ...entry, at: FieldValue.serverTimestamp() });
