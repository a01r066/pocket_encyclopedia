// Pure helpers for the onboarding page (tested in test/logic.test.mjs).

/** Formats [amount] in [currency] for [locale] ("$29.99", "29,99 US$"). */
export function money(amount, currency, locale) {
  try {
    return new Intl.NumberFormat(locale, { style: 'currency', currency }).format(amount);
  } catch {
    return `${amount.toFixed(2)} ${currency}`;
  }
}

/** Whole-percent saving of the yearly plan over twelve monthly payments. */
export function annualSaving({ annual, monthly }) {
  if (!(monthly > 0) || !(annual > 0)) return 0;
  const p = Math.floor(100 * (1 - annual / (monthly * 12)));
  return p >= 5 ? p : 0;
}

export function isEmail(value) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(String(value).trim());
}

export const MIN_PASSWORD = 8;

/** Firebase Auth error code → message key in i18n.js. */
export function authErrorKey(code) {
  switch (code) {
    case 'auth/email-already-in-use':
      return 'errEmailInUse';
    case 'auth/invalid-email':
      return 'errEmail';
    case 'auth/weak-password':
      return 'errPassword';
    case 'auth/invalid-credential':
    case 'auth/wrong-password':
    case 'auth/user-not-found':
      return 'errSignIn';
    case 'auth/too-many-requests':
      return 'errTooMany';
    case 'auth/network-request-failed':
      return 'errNetwork';
    default:
      return 'errGeneric';
  }
}

/** True when a config value is still a placeholder. */
export function isPlaceholder(v) {
  return typeof v !== 'string' || v.trim() === '' || v.startsWith('REPLACE_ME');
}

/** What is still missing before payments can work. */
export function missingConfig(config) {
  const out = [];
  for (const [k, v] of Object.entries(config.firebase ?? {})) if (isPlaceholder(v)) out.push(`firebase.${k}`);
  for (const k of ['clientId', 'planAnnual', 'planMonthly']) {
    if (isPlaceholder(config.paypal?.[k])) out.push(`paypal.${k}`);
  }
  return out;
}

/** "en" or "vi" from a saved choice or the browser's languages. */
export function pickLanguage(saved, browserLanguages = []) {
  if (saved === 'en' || saved === 'vi') return saved;
  for (const l of browserLanguages) {
    const base = String(l).toLowerCase().split('-')[0];
    if (base === 'vi' || base === 'en') return base;
  }
  return 'en';
}
