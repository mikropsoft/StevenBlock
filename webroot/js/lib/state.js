import { call } from './bridge.js';
import { nowSec } from './format.js';
import { store } from './dom.js';

export const S = {
  status: null,
  lists: null,
  rules: { allow: [], block: [], temp: [] },
  rulesLoaded: false,
  advice: [],
  logs: null,
  op: null,
  job: false,
  sync: false,
  ready: false,
  gate: '',
  addonPick: null,
  seen: Number(store.get('sb-seq')) || 0
};

const listeners = {};

export function on(name, fn) {
  (listeners[name] = listeners[name] || []).push(fn);
  return () => {
    listeners[name] = listeners[name].filter((x) => x !== fn);
  };
}

export function emit(name, value) {
  (listeners[name] || []).slice().forEach((fn) => fn(value));
}

export async function api(command, args) {
  const reply = await call(command, args);
  if (!reply.ok && ['offline', 'unauthorized', 'no_token', 'framed'].indexOf(reply.code) >= 0) emit('gate', reply.code);
  return reply;
}

export function locked() {
  return S.job || S.sync;
}

export function isPaused(st) {
  return !!st && !st.enabled && Number(st.paused) > 0;
}

export function isReady(st) {
  return !!st && st.setup === 'ready';
}

const LOCKS = {
  status: () => !S.status,
  busy: () => locked() || !S.status,
  on: () => locked() || !S.status || !S.status.enabled,
  ready: () => locked() || !S.status || !S.status.enabled || !isReady(S.status)
};

export function lock(node, name) {
  node.setAttribute('data-lock', name);
  node.disabled = LOCKS[name]();
  return node;
}

export function hold(node, stop) {
  if (stop) node.setAttribute('data-stop', '');
  else node.removeAttribute('data-stop');
  const name = node.getAttribute('data-lock');
  node.disabled = !!stop || (name ? LOCKS[name]() : false);
  return node;
}

export function applyLocks() {
  document.querySelectorAll('[data-lock]').forEach((node) => {
    node.disabled = node.hasAttribute('data-stop') || LOCKS[node.getAttribute('data-lock')]();
  });
}

export function setSync(value) {
  S.sync = value;
  applyLocks();
}

export async function sync(command, args) {
  setSync(true);
  const reply = await api(command, args);
  setSync(false);
  return reply;
}

export function takeRules(data) {
  const r = data && data.rules ? data.rules : data;
  if (!r || !Array.isArray(r.allow)) return;
  S.rules = { allow: r.allow, block: r.block || [], temp: r.temp || [] };
  S.rulesLoaded = true;
  emit('rules');
}

let listsTimer = 0;
let endTimer = 0;

function planEnd(st) {
  clearTimeout(endTimer);
  const ends = [];
  if (isPaused(st)) ends.push(Number(st.paused));
  if (st.trial) ends.push(Number(st.trial.until));
  if (st.temp) ends.push(Number(st.tempNext));
  if (st.recording) ends.push(Number(st.recording.until));
  if (!ends.length) return;
  const left = Math.max(5, Math.min.apply(null, ends) - Number(st.now || nowSec()));
  endTimer = setTimeout(() => {
    if (!document.hidden && !S.gate) load('status', 'rules');
  }, Math.min(left * 1000 + 3000, 2147000000));
}

const TAKE = {
  status(data) {
    S.status = data;
    planEnd(data);
    applyLocks();
    emit('status');
    if (data.op) emit('op', data.op);
  },
  lists(data) {
    S.lists = data;
    if (S.addonPick) {
      const known = (data.addons || []).map((a) => a.id);
      const kept = S.addonPick.filter((id) => known.indexOf(id) >= 0);
      S.addonPick = sameSet(kept, enabledAddons()) ? null : kept;
    }
    emit('lists');
    clearTimeout(listsTimer);
    if (data.refreshing) listsTimer = setTimeout(() => load('lists'), 1500);
  },
  rules: takeRules,
  advice(data) {
    S.advice = data.items || [];
    emit('advice');
  },
  logs(data) {
    S.logs = data.logs || [];
    emit('logs');
  }
};

const waiting = {};
let running = null;

async function drain() {
  let last = { ok: true };
  let names = Object.keys(waiting);
  while (names.length) {
    names.forEach((name) => delete waiting[name]);
    const reply = await api('bundle', [names.join(',')]);
    last = reply;
    if (!reply.ok) break;
    names.forEach((name) => {
      const part = reply.data[name];
      if (part && part.ok) TAKE[name](part.data || {});
    });
    names = Object.keys(waiting);
  }
  running = null;
  return last;
}

export function load() {
  for (let i = 0; i < arguments.length; i++) waiting[arguments[i]] = true;
  if (!running) running = drain();
  return running;
}

export function loadAll() {
  return S.logs ? load('status', 'lists', 'rules', 'advice', 'logs') : load('status', 'lists', 'rules', 'advice');
}

export function pollListsSoon(ms) {
  clearTimeout(listsTimer);
  listsTimer = setTimeout(() => load('lists'), ms);
}

export function sameSet(a, b) {
  return a.length === b.length && a.every((x) => b.indexOf(x) >= 0);
}

export function findList(id) {
  return ((S.lists && S.lists.lists) || []).filter((l) => l.id === id)[0] || null;
}

export function findAddon(id) {
  return ((S.lists && S.lists.addons) || []).filter((a) => a.id === id)[0] || null;
}

export function listName(id) {
  const hit = findList(id) || findAddon(id);
  if (hit) return hit.name;
  if (S.status && S.status.list === id) return S.status.listName;
  return id || 'your list';
}

export function packName(id) {
  const hit = ((S.lists && S.lists.packs) || []).filter((p) => p.id === id)[0];
  return hit ? hit.name : id;
}

export function enabledAddons() {
  return ((S.lists && S.lists.addons) || []).filter((a) => a.enabled).map((a) => a.id);
}

export function staleDays(st) {
  if (!isReady(st) || !st.updated) return 0;
  return Math.floor((nowSec() - st.updated) / 86400);
}

export function isStale(st) {
  return isReady(st) && st.enabled && staleDays(st) >= (st.staleDays || 7);
}

export function stateOf(st) {
  if (!st) return { tone: 'wait', icon: '⏳', text: 'Loading' };
  if (st.setup === 'pending') return { tone: 'wait', icon: '⏳', text: 'Setup pending' };
  if (st.setup === 'failed') return { tone: 'hot', icon: '❌', text: 'Setup failed' };
  if (st.reboot) return { tone: 'warm', icon: '🟡', text: 'Reboot required' };
  if (isPaused(st)) return { tone: 'warm', icon: '⏸️', text: 'Paused' };
  if (!st.enabled) return { tone: 'hot', icon: '🔴', text: 'Turned off' };
  if (st.applied === 'overridden') return { tone: 'warm', icon: '⚠️', text: 'Overridden' };
  if (st.applied === 'inactive') return { tone: 'hot', icon: '🔴', text: 'Not active' };
  return { tone: 'on', icon: '🟢', text: 'Active' };
}

export function appliedText(applied) {
  if (applied === 'applied') return ['✅ Applied', 'on'];
  if (applied === 'pending') return ['🟡 Not applied yet — reboot required', 'warm'];
  if (applied === 'overridden') return ['⚠️ Overridden by another module', 'warm'];
  if (applied === 'inactive') return ['🔴 Not active — reboot to activate', 'hot'];
  return ['ℹ️ The system hosts file couldn’t be checked', ''];
}
