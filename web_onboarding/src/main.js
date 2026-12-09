// Web onboarding: parent check → reader (optional) → plan → account → PayPal → done.
// The app never links here (store payment rules); Premium reaches the app
// through the account's entitlements/{uid} document after sign-in.

import { initializeApp } from 'firebase/app';
import {
  connectAuthEmulator,
  createUserWithEmailAndPassword,
  getAuth,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  signOut,
} from 'firebase/auth';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';
import { connectFirestoreEmulator, doc, getDoc, getFirestore } from 'firebase/firestore/lite';

import { annualSaving, authErrorKey, isEmail, MIN_PASSWORD, missingConfig, money, pickLanguage } from './logic.js';
import { t as translate } from './i18n.js';

const config = window.PE_CONFIG ?? {};
const missing = missingConfig(config);
const params = new URLSearchParams(location.search);

const state = {
  lang: pickLanguage(load('pe_lang', localStorage), navigator.languages),
  step: 'welcome',
  parentOk: false,
  // Kept in this tab only (sessionStorage) and never sent anywhere.
  age: load('pe_age', sessionStorage),
  loves: JSON.parse(load('pe_loves', sessionStorage) ?? '[]'),
  plan: load('pe_plan', sessionStorage) ?? 'annual',
  accountMode: 'new',
  email: '',
  user: null,
  premium: false,
  busy: false,
  error: '', // i18n key, so it follows a language switch
  result: null,
};

const STEPS = ['parent', 'child', 'plan', 'account', 'pay'];
const t = (key, vars) => translate(state.lang, key, vars);

// ---- Firebase ---------------------------------------------------------------

let auth = null;
let db = null;
let functions = null;
if (!missing.some((m) => m.startsWith('firebase.'))) {
  const app = initializeApp(config.firebase);
  auth = getAuth(app);
  db = getFirestore(app);
  functions = getFunctions(app);
  if (location.hostname === 'localhost' && params.has('emulators')) {
    connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
    connectFirestoreEmulator(db, '127.0.0.1', 8080);
    connectFunctionsEmulator(functions, '127.0.0.1', 5001);
  }
  onAuthStateChanged(auth, async (user) => {
    const changed = (user?.uid ?? null) !== (state.user?.uid ?? null);
    state.user = user;
    state.premium = user ? await hasPremium(user.uid) : false;
    if (state.step === 'account' && user) {
      state.step = 'pay';
      state.error = '';
    }
    // Re-render only where the account shows, so a click mid-flow isn't lost.
    if (changed && ['account', 'pay'].includes(state.step)) render();
  });
}

async function hasPremium(uid) {
  try {
    const snap = await getDoc(doc(db, 'entitlements', uid));
    const e = snap.data();
    const until = e?.expiresAt?.toMillis?.() ?? 0;
    return !!e?.active && until > Date.now();
  } catch {
    return false;
  }
}

// ---- Rendering --------------------------------------------------------------

const root = document.getElementById('app');

function render() {
  document.documentElement.lang = state.lang;
  document.title = t('pageTitle');
  document.getElementById('lang').textContent = t('language');
  renderFooter();
  const view = views[state.step]();
  root.replaceChildren(view);
  root.querySelector('[data-autofocus]')?.focus();
  if (state.step === 'pay') mountPaypal();
}

function go(step) {
  state.step = step;
  state.error = '';
  render();
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

const views = {
  welcome() {
    return el('section', { class: 'card hero' }, [
      el('h1', {}, t('heroTitle')),
      el('p', { class: 'lead' }, t('heroBody')),
      el('ul', { class: 'points' }, t('heroPoints').map((p) => el('li', {}, p))),
      el('div', { class: 'actions' }, [button(t('start'), () => go('parent'), { primary: true, autofocus: true })]),
    ]);
  },

  parent() {
    const box = el('input', { type: 'checkbox', id: 'parent', checked: state.parentOk });
    const next = button(t('next'), () => go('child'), { primary: true, disabled: !state.parentOk });
    box.addEventListener('change', () => {
      state.parentOk = box.checked;
      next.disabled = !box.checked;
    });
    return step('parent', [
      el('h2', {}, t('parentTitle')),
      el('p', {}, t('parentBody')),
      el('label', { class: 'check', for: 'parent' }, [box, el('span', {}, t('parentCheck'))]),
      nav(null, next),
    ]);
  },

  child() {
    const ages = t('ages');
    const interests = t('interests');
    const loves = new Set(state.loves);
    return step('child', [
      el('h2', {}, t('childTitle')),
      el('p', { class: 'muted' }, t('childBody')),
      el('h3', {}, t('childAge')),
      chips(ages.map((a, i) => ({
        label: a,
        selected: state.age === String(i),
        onTap: () => {
          state.age = state.age === String(i) ? null : String(i);
          save('pe_age', state.age, sessionStorage);
          render();
        },
      })), 'radio'),
      el('h3', {}, t('childLoves')),
      chips(interests.map((label, i) => ({
        label,
        selected: loves.has(i),
        onTap: () => {
          loves.has(i) ? loves.delete(i) : loves.add(i);
          state.loves = [...loves].sort();
          save('pe_loves', JSON.stringify(state.loves), sessionStorage);
          render();
        },
      }))),
      nav(() => go('parent'), button(state.age || state.loves.length ? t('next') : t('skip'), () => go('plan'), { primary: true })),
    ]);
  },

  plan() {
    const p = config.prices ?? {};
    const fmt = (n) => money(n, p.currency ?? 'USD', state.lang);
    const saving = annualSaving(p);
    const option = (id, title, price, extras) =>
      el('label', { class: `plan ${state.plan === id ? 'selected' : ''}` }, [
        el('input', {
          type: 'radio',
          name: 'plan',
          value: id,
          checked: state.plan === id,
          onchange: () => {
            state.plan = id;
            save('pe_plan', id, sessionStorage);
            render();
          },
        }),
        el('span', { class: 'plan-body' }, [
          el('span', { class: 'plan-title' }, [title, ...extras]),
          el('span', { class: 'plan-price' }, price),
        ]),
      ]);
    return step('plan', [
      el('h2', {}, t('planTitle')),
      suggestion(),
      el('div', { class: 'plans', role: 'radiogroup' }, [
        option('annual', t('annual'), p.trialDays ? t('trialThen', { days: p.trialDays, price: fmt(p.annual) }) : t('perYear', { price: fmt(p.annual) }), [
          saving ? el('span', { class: 'badge' }, t('save', { p: saving })) : null,
          p.trialDays ? el('span', { class: 'badge alt' }, t('trial', { days: p.trialDays })) : null,
        ]),
        option('monthly', t('monthly'), t('perMonth', { price: fmt(p.monthly) }), []),
      ]),
      el('p', { class: 'fine' }, t('renewTerms')),
      nav(() => go('child'), button(t('next'), () => go(state.user ? 'pay' : 'account'), { primary: true })),
    ]);
  },

  account() {
    if (!auth) return step('account', [notConfigured()]);
    const signingIn = state.accountMode === 'existing';
    const email = el('input', { type: 'email', id: 'email', autocomplete: 'email', required: true, value: state.email });
    email.addEventListener('input', () => (state.email = email.value));
    const password = el('input', {
      type: 'password',
      id: 'password',
      autocomplete: signingIn ? 'current-password' : 'new-password',
      minlength: String(MIN_PASSWORD),
      required: true,
    });
    (state.email ? password : email).setAttribute('data-autofocus', '');
    const submit = button(signingIn ? t('signIn') : t('createAccount'), null, { primary: true, type: 'submit', disabled: state.busy });
    const form = el('form', { novalidate: true }, [
      field(t('email'), email),
      field(t('password'), password),
      state.error ? el('p', { class: 'error', role: 'alert' }, t(state.error)) : null,
      nav(() => go('plan'), submit),
    ]);
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      if (!isEmail(email.value)) return fail('errEmail');
      if (password.value.length < MIN_PASSWORD) return fail('errPassword');
      state.busy = true;
      submit.disabled = true;
      try {
        const run = signingIn ? signInWithEmailAndPassword : createUserWithEmailAndPassword;
        await run(auth, email.value.trim(), password.value);
        state.busy = false;
        // onAuthStateChanged moves on to the payment step.
      } catch (err) {
        state.busy = false;
        fail(authErrorKey(err?.code));
      }
    });
    return step('account', [
      el('h2', {}, signingIn ? t('signInTitle') : t('accountTitle')),
      el('p', { class: 'muted' }, t('accountBody')),
      el('div', { class: 'segmented' }, [
        button(t('newAccount'), () => switchMode('new'), { pressed: !signingIn }),
        button(t('haveAccount'), () => switchMode('existing'), { pressed: signingIn }),
      ]),
      form,
    ]);
  },

  pay() {
    if (!state.user) return views.account();
    const p = config.prices ?? {};
    const fmt = (n) => money(n, p.currency ?? 'USD', state.lang);
    const annual = state.plan === 'annual';
    const planName = annual ? t('annual') : t('monthly');
    const price = annual ? t('perYear', { price: fmt(p.annual) }) : t('perMonth', { price: fmt(p.monthly) });
    const summary = annual && p.trialDays
      ? t('paySummaryTrial', { plan: planName, days: p.trialDays, price })
      : t('paySummary', { plan: planName, price });
    const paypalReady = !missing.some((m) => m.startsWith('paypal.'));
    return step('pay', [
      el('h2', {}, t('payTitle')),
      signedInRow(),
      state.premium
        ? el('div', { class: 'notice ok' }, [
            el('p', {}, t('alreadyPremium')),
            button(t('next'), () => finish({ active: true, trial: false }), { primary: true }),
          ])
        : el('div', {}, [
            el('p', { class: 'summary' }, summary),
            el('p', { class: 'muted' }, t('payBody')),
            paypalReady ? el('div', { id: 'paypal', class: 'paypal' }, el('p', { class: 'muted' }, t('payLoading'))) : notConfigured(),
            state.busy ? el('p', { class: 'muted', role: 'status' }, t('payChecking')) : null,
            state.error ? el('p', { class: 'error', role: 'alert' }, t(state.error)) : null,
            el('p', { class: 'fine' }, t('renewTerms')),
          ]),
      nav(() => go('plan'), null),
    ]);
  },

  done() {
    const p = config.prices ?? {};
    const links = config.links ?? {};
    const stores = [
      links.appStore ? el('a', { class: 'store', href: links.appStore, rel: 'noopener' }, t('appStore')) : null,
      links.googlePlay ? el('a', { class: 'store', href: links.googlePlay, rel: 'noopener' }, t('googlePlay')) : null,
    ].filter(Boolean);
    return el('section', { class: 'card done' }, [
      el('div', { class: 'tick', 'aria-hidden': 'true' }, '✓'),
      el('h2', {}, t('doneTitle')),
      el('p', { class: 'lead' }, t('doneBody', { email: state.user?.email ?? '' })),
      state.result?.trial && p.trialDays ? el('p', {}, t('doneTrial', { days: p.trialDays })) : null,
      state.premium && !state.result?.subscriptionId ? null : el('p', { class: 'muted' }, t('doneManage')),
      el('h3', {}, t('getApp')),
      stores.length ? el('div', { class: 'stores' }, stores) : el('p', { class: 'muted' }, t('searchStores')),
    ]);
  },
};

// ---- PayPal -----------------------------------------------------------------

let paypalScript = null;

function loadPaypal() {
  if (window.paypal) return Promise.resolve(window.paypal);
  if (paypalScript) return paypalScript;
  const q = new URLSearchParams({
    'client-id': config.paypal.clientId,
    vault: 'true',
    intent: 'subscription',
    components: 'buttons',
    locale: state.lang === 'vi' ? 'vi_VN' : 'en_US',
  });
  paypalScript = new Promise((resolve, reject) => {
    const s = document.createElement('script');
    s.src = `https://www.paypal.com/sdk/js?${q}`;
    s.dataset.sdkIntegrationSource = 'button-factory';
    s.onload = () => resolve(window.paypal);
    s.onerror = () => {
      paypalScript = null;
      reject(new Error('paypal sdk'));
    };
    document.head.appendChild(s);
  });
  return paypalScript;
}

async function mountPaypal() {
  const host = document.getElementById('paypal');
  if (!host || state.busy) return;
  let paypal;
  try {
    paypal = await loadPaypal();
  } catch {
    host.replaceChildren(el('p', { class: 'error' }, t('errNetwork')));
    return;
  }
  if (!document.body.contains(host)) return;
  host.replaceChildren();
  const planId = state.plan === 'annual' ? config.paypal.planAnnual : config.paypal.planMonthly;
  const uid = state.user.uid;
  paypal
    .Buttons({
      style: { layout: 'vertical', shape: 'pill', label: 'subscribe' },
      createSubscription: (_data, actions) =>
        actions.subscription.create({
          plan_id: planId,
          custom_id: uid,
          application_context: { shipping_preference: 'NO_SHIPPING', brand_name: 'Pocket Encyclopedia' },
        }),
      onApprove: (data) => confirmSubscription(data.subscriptionID),
      onError: () => {
        state.error = 'errPayment';
        render();
      },
    })
    .render(host)
    .catch(() => host.replaceChildren(el('p', { class: 'error' }, t('errGeneric'))));
}

/** Asks the backend to check the subscription with PayPal; retries while PayPal activates it. */
async function confirmSubscription(subscriptionId) {
  state.busy = true;
  state.error = '';
  render();
  const verify = httpsCallable(functions, 'verifyPaypalSubscription');
  for (let attempt = 0; attempt < 4; attempt++) {
    try {
      const { data } = await verify({ subscriptionId });
      if (data.linkedToAnotherAccount) {
        state.busy = false;
        state.error = 'errOtherAccount';
        return render();
      }
      if (data.active) {
        state.busy = false;
        return finish({ ...data, subscriptionId });
      }
    } catch (err) {
      if (err?.code === 'functions/permission-denied') {
        state.busy = false;
        state.error = 'errOtherAccount';
        return render();
      }
    }
    await new Promise((r) => setTimeout(r, 2500 * (attempt + 1)));
  }
  // The webhook will still turn Premium on when PayPal activates the subscription.
  state.busy = false;
  state.error = 'errVerify';
  render();
}

function finish(result) {
  state.result = result;
  state.premium = true;
  sessionStorage.removeItem('pe_age');
  sessionStorage.removeItem('pe_loves');
  go('done');
}

// ---- Pieces -----------------------------------------------------------------

function step(name, children) {
  const n = STEPS.indexOf(name) + 1;
  return el('section', { class: 'card' }, [
    el('div', { class: 'progress', 'aria-hidden': 'true' }, STEPS.map((_, i) => el('span', { class: i < n ? 'on' : '' }))),
    el('p', { class: 'step' }, t('stepOf', { n, total: STEPS.length })),
    ...children,
  ]);
}

function suggestion() {
  if (state.age == null) return null;
  const age = t('ages')[Number(state.age)];
  const names = state.loves.map((i) => t('interests')[i]).filter(Boolean).slice(0, 2).map((s) => s.toLowerCase());
  const loves = names.join(state.lang === 'vi' ? ' và ' : ' and ');
  return el('p', { class: 'tip' }, loves ? t('planFor', { age, loves }) : t('planForAge', { age }));
}

function signedInRow() {
  return el('div', { class: 'who' }, [
    el('span', {}, t('signedInAs', { email: state.user.email ?? '' })),
    button(t('signOut'), async () => {
      await signOut(auth);
      state.premium = false;
      go('account');
    }, { link: true }),
  ]);
}

function notConfigured() {
  return el('div', { class: 'notice' }, [
    el('p', {}, t('notConfigured')),
    config.environment === 'dev' && missing.length ? el('p', { class: 'fine' }, t('notConfiguredDev', { list: missing.join(', ') })) : null,
  ]);
}

function switchMode(mode) {
  state.accountMode = mode;
  state.error = '';
  render();
}

function fail(key) {
  state.error = key;
  render();
}

function nav(onBack, next) {
  return el('div', { class: 'actions' }, [onBack ? button(t('back'), onBack) : el('span'), next]);
}

function field(label, input) {
  return el('div', { class: 'field' }, [el('label', { for: input.id }, label), input]);
}

function chips(items, role = 'group') {
  return el('div', { class: 'chips', role }, items.map((c) =>
    el('button', {
      type: 'button',
      class: `chip ${c.selected ? 'on' : ''}`,
      'aria-pressed': String(c.selected),
      onclick: c.onTap,
    }, c.label)));
}

function button(label, onClick, { primary, disabled, type = 'button', pressed, link, autofocus } = {}) {
  const cls = [link ? 'link' : 'btn', primary ? 'primary' : '', pressed === true ? 'on' : ''].join(' ').trim();
  const b = el('button', { type, class: cls, disabled: !!disabled }, label);
  if (pressed !== undefined) b.setAttribute('aria-pressed', String(pressed));
  if (autofocus) b.setAttribute('data-autofocus', '');
  if (onClick) b.addEventListener('click', onClick);
  return b;
}

function el(tag, attrs = {}, children = []) {
  const node = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (v === false || v == null) continue;
    if (k.startsWith('on')) node.addEventListener(k.slice(2), v);
    else if (k === 'checked' || k === 'disabled') node[k] = !!v;
    else node.setAttribute(k, v === true ? '' : v);
  }
  for (const c of [].concat(children)) {
    if (c == null || c === false) continue;
    node.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
  return node;
}

function renderFooter() {
  const links = config.links ?? {};
  const out = [];
  if (links.privacy) out.push(el('a', { href: links.privacy, rel: 'noopener' }, t('privacy')));
  if (links.terms) out.push(el('a', { href: links.terms, rel: 'noopener' }, t('terms')));
  document.getElementById('legal').replaceChildren(...out);
}

function load(key, storage) {
  try {
    return storage.getItem(key);
  } catch {
    return null;
  }
}

function save(key, value, storage) {
  try {
    value == null ? storage.removeItem(key) : storage.setItem(key, value);
  } catch {
    // Private mode: the choice just isn't kept.
  }
}

document.getElementById('lang').addEventListener('click', () => {
  state.lang = state.lang === 'en' ? 'vi' : 'en';
  save('pe_lang', state.lang, localStorage);
  paypalScript = null;
  delete window.paypal;
  document.querySelectorAll('script[src^="https://www.paypal.com/sdk/js"]').forEach((s) => s.remove());
  render();
});

if (params.get('step') && views[params.get('step')] && config.environment === 'dev') state.step = params.get('step');
render();
