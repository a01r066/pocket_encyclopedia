import test from 'node:test';
import assert from 'node:assert/strict';
import { annualSaving, authErrorKey, isEmail, isPlaceholder, missingConfig, money, pickLanguage } from '../src/logic.js';
import { strings, t } from '../src/i18n.js';

test('money formats per locale', () => {
  assert.equal(money(29.99, 'USD', 'en'), '$29.99');
  assert.match(money(29.99, 'USD', 'vi'), /29,99/);
  assert.equal(money(5, 'NOPE', 'en'), '5.00 NOPE');
});

test('annual saving is whole percent, hidden below 5%', () => {
  assert.equal(annualSaving({ annual: 29.99, monthly: 3.99 }), 37);
  assert.equal(annualSaving({ annual: 46, monthly: 3.99 }), 0);
  assert.equal(annualSaving({ annual: 10, monthly: 0 }), 0);
});

test('email check', () => {
  assert.ok(isEmail(' parent@example.com '));
  assert.ok(!isEmail('parent@example'));
  assert.ok(!isEmail('no at.com'));
});

test('auth errors map to messages that exist in both languages', () => {
  const codes = ['auth/email-already-in-use', 'auth/invalid-email', 'auth/weak-password', 'auth/invalid-credential',
    'auth/wrong-password', 'auth/user-not-found', 'auth/too-many-requests', 'auth/network-request-failed', 'x'];
  for (const c of codes) {
    const key = authErrorKey(c);
    assert.ok(strings.en[key], key);
    assert.ok(strings.vi[key], key);
  }
  assert.equal(authErrorKey('auth/invalid-credential'), 'errSignIn');
  assert.equal(authErrorKey('anything'), 'errGeneric');
});

test('missing config lists placeholders', () => {
  assert.ok(isPlaceholder('REPLACE_ME_X'));
  assert.ok(isPlaceholder(''));
  assert.ok(!isPlaceholder('P-123'));
  const cfg = { firebase: { apiKey: 'k', appId: 'REPLACE_ME' }, paypal: { clientId: 'c', planAnnual: 'P-1' } };
  assert.deepEqual(missingConfig(cfg), ['firebase.appId', 'paypal.planMonthly']);
});

test('language choice', () => {
  assert.equal(pickLanguage('vi', ['en-US']), 'vi');
  assert.equal(pickLanguage(null, ['fr-FR', 'vi-VN']), 'vi');
  assert.equal(pickLanguage(null, ['fr-FR']), 'en');
});

test('both languages have the same keys and placeholders', () => {
  const ph = (s) => (typeof s === 'string' ? [...s.matchAll(/\{(\w+)\}/g)].map((m) => m[1]).sort().join() : `list:${s.length}`);
  assert.deepEqual(Object.keys(strings.vi).sort(), Object.keys(strings.en).sort());
  for (const k of Object.keys(strings.en)) assert.equal(ph(strings.vi[k]), ph(strings.en[k]), k);
  assert.equal(t('vi', 'stepOf', { n: 2, total: 5 }), 'Bước 2/5');
  assert.equal(t('en', 'nope'), 'nope');
});

test('shipped configs have the expected shape', async () => {
  const { readFileSync, readdirSync } = await import('node:fs');
  const dir = new URL('../config/', import.meta.url);
  for (const f of readdirSync(dir)) {
    const c = JSON.parse(readFileSync(new URL(f, dir), 'utf8'));
    assert.equal(`${c.firebase.projectId}.json`, f);
    for (const k of ['currency', 'annual', 'monthly', 'trialDays']) assert.ok(k in c.prices, `${f} ${k}`);
    for (const k of ['clientId', 'planAnnual', 'planMonthly']) assert.ok(k in c.paypal, `${f} ${k}`);
    const keys = JSON.stringify(c, (k, v) => (k === '_note' ? undefined : v)).toLowerCase();
    assert.ok(!keys.includes('secret'), `${f} must not hold secrets`);
  }
});
