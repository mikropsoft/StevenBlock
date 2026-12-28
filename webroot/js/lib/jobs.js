import { h, svg, setText, store } from './dom.js';
import { S, api, on, emit, load, loadAll, locked, applyLocks, sync, takeRules, listName } from './state.js';
import { Sheet, note, text, toast, chip, setLabel } from './ui.js';
import { num, size, nowSec, stripLead } from './format.js';
import { rebootFlow, runUpdate, installHeld, startApply, turnOn } from './actions.js';

const STEPS = [['download', 'Download'], ['verify', 'Verify'], ['optimize', 'Optimize'], ['install', 'Install']];
const ORDER = { prepare: -1, check: -1, download: 0, verify: 1, optimize: 2, install: 3, netcheck: 3, finish: 4 };
const PHASE = {
  prepare: '⏳ Preparing…',
  check: '🔎 Checking for updates…',
  download: '⬇️ Downloading…',
  verify: '🔍 Verifying the download…',
  optimize: '🧹 Cleaning and optimizing…',
  install: '📦 Installing the hosts file…',
  finish: '✨ Finishing up…',
  netcheck: '🧯 Checking that Android still gets online…'
};
const VERB = { check: '🔎 Checking', download: '⬇️ Downloading', verify: '🔍 Verifying', optimize: '🧹 Optimizing' };
const ICONS = { update: '🔄', auto: '🔄', addons: '🧩', trial: '🧪', revert: '↩️', profile: '⏰', history: '🕘', restore: '📥', family: '👨‍👩‍👧' };
const RING = 326.7;

export const Jobs = { watching: false };

let speed = { at: 0, bytes: 0, value: 0 };
let view = null;
let timer = 0;
let polling = false;

const mini = {
  text: h('span', { class: 'mini-text' }),
  fill: h('span', { class: 'mini-fill' })
};
mini.node = h('button', { class: 'mini', type: 'button', hidden: true, 'aria-label': 'Show progress', onclick: reopen }, mini.text, h('span', { class: 'mini-track' }, mini.fill));
document.body.appendChild(mini.node);

export function jobTitle(op) {
  const name = listName(op.list);
  const titles = {
    update: 'Updating your lists',
    auto: 'Updating your lists',
    enable: 'Turning blocking back on',
    addons: 'Applying add-ons',
    setup: 'Downloading ' + name,
    trial: 'Trying ' + name,
    revert: 'Switching back to ' + name,
    profile: 'Applying a profile',
    history: 'Restoring an earlier setup',
    restore: 'Restoring your backup',
    family: 'Family Mode'
  };
  return titles[op.kind] || 'Installing ' + name;
}

export function jobIcon(op) {
  return ICONS[op.kind] || '⬇️';
}

function phaseLine(op) {
  if (op.cancelling) return '✖️ Cancelling…';
  const verb = VERB[op.phase];
  if (!verb || !op.sourceName) return PHASE[op.phase] || PHASE.prepare;
  return verb + ' ' + op.sourceName + (op.items > 1 && op.item > 0 ? ' (' + op.item + ' of ' + op.items + ')' : '') + '…';
}

function figures(op) {
  const total = Number(op.total) || 0;
  const bytes = Number(op.bytes) || 0;
  const step = ORDER[op.phase] === undefined ? -1 : ORDER[op.phase];
  return { step: step, total: total, bytes: bytes, ratio: op.phase === 'download' && total > 0 ? Math.min(1, bytes / total) : -1 };
}

function measure(op) {
  const now = performance.now();
  if (op.phase !== 'download' || !speed.at || op.bytes < speed.bytes) {
    speed = { at: op.phase === 'download' ? now : 0, bytes: op.phase === 'download' ? Number(op.bytes) || 0 : 0, value: op.phase === 'download' ? 0 : speed.value };
    return speed.value;
  }
  if (now - speed.at >= 400) {
    const rate = (op.bytes - speed.bytes) / ((now - speed.at) / 1000);
    speed = { at: now, bytes: Number(op.bytes) || 0, value: speed.value ? speed.value * 0.6 + rate * 0.4 : rate };
  }
  return speed.value;
}

function build() {
  view = {
    arc: svg('circle', { class: 'ring-value', cx: 60, cy: 60, r: 52 }),
    percent: h('span', { class: 'ring-text' }),
    phase: h('p', { class: 'job-phase', role: 'status' }),
    left: h('span'),
    right: h('span'),
    steps: STEPS.map((s) => h('li', { text: s[1] }))
  };
  view.ring = h('div', { class: 'ring' }, svg('svg', { viewBox: '0 0 120 120', 'aria-hidden': 'true' }, [svg('circle', { class: 'ring-track', cx: 60, cy: 60, r: 52 }), view.arc]), view.percent);
  view.node = h('div', { class: 'job' }, view.ring, view.phase, h('p', { class: 'job-meta' }, view.left, view.right), h('ol', { class: 'job-steps' }, view.steps));
}

function paint(op) {
  const f = figures(op);
  const rate = measure(op);
  paintMini(op, f);
  if (!view || Sheet.view() !== 'progress') return;
  view.steps.forEach((node, i) => {
    node.className = i < f.step ? 'done' : (i === f.step ? 'now' : '');
  });
  setText(view.phase, phaseLine(op));
  view.ring.classList.toggle('is-open', f.ratio < 0);
  view.arc.style.strokeDashoffset = f.ratio < 0 ? '' : String(RING * (1 - f.ratio));
  setText(view.percent, f.ratio < 0 ? jobIcon(op) : Math.floor(f.ratio * 100) + '%');
  let left = op.phase === 'check' ? 'Comparing with the source' : 'Getting ready';
  let right = '';
  if (op.phase === 'download') {
    left = f.total > 0 ? size(f.bytes) + ' of ' + size(f.total) : size(f.bytes) + ' downloaded';
    right = rate > 0 ? size(rate) + '/s' : '';
  } else if (f.step > 0) {
    left = f.total > 0 ? 'Downloaded ' + size(f.total) : 'Download complete';
  }
  setText(view.left, left);
  setText(view.right, right);
  const cancel = document.getElementById('job-cancel');
  if (cancel) {
    cancel.disabled = !op.cancellable || !!op.cancelling;
    setLabel(cancel, op.cancelling ? 'Cancelling…' : '✖️ Cancel');
  }
}

function paintMini(op, f) {
  if (mini.node.hidden) return;
  let line = phaseLine(op).replace('…', '');
  if (!op.sourceName) line += ' · ' + listName(op.list);
  if (f.ratio >= 0) line += ' · ' + Math.floor(f.ratio * 100) + '%';
  setText(mini.text, line);
  const part = f.ratio >= 0 ? f.ratio : Math.max(0.05, (f.step + 1) / 5);
  mini.fill.style.transform = 'scaleX(' + part.toFixed(3) + ')';
}

function showMini(visible) {
  mini.node.hidden = !visible;
  document.documentElement.classList.toggle('has-mini', visible);
}

function openProgress(op) {
  if (Sheet.view() !== 'progress') {
    build();
    Sheet.show({
      icon: '',
      title: jobTitle(op),
      body: [view.node],
      view: 'progress',
      ondismiss: hide,
      actions: [
        { label: '✖️ Cancel', id: 'job-cancel', disabled: true, run: cancel },
        { label: 'Hide', icon: 'down', run: () => { Sheet.close(); hide(); } }
      ]
    });
    const node = document.getElementById('job-cancel');
    if (node) node.removeAttribute('data-stop');
  }
  showMini(false);
  paint(op);
}

function hide() {
  Jobs.watching = false;
  if (S.op && S.op.running) {
    showMini(true);
    paint(S.op);
  }
}

function reopen() {
  if (!S.op || !S.op.running) return;
  Jobs.watching = true;
  openProgress(S.op);
}

async function cancel() {
  const node = document.getElementById('job-cancel');
  if (node) node.disabled = true;
  const reply = await api('cancel');
  if (!reply.ok) {
    toast(reply.message, 'warm');
    return;
  }
  if (S.op && S.op.running) {
    S.op.cancelling = true;
    paint(S.op);
  }
}

function schedule(ms) {
  clearTimeout(timer);
  timer = setTimeout(poll, ms);
}

async function poll() {
  if (polling) return;
  polling = true;
  const start = performance.now();
  const reply = await api('progress');
  const cost = performance.now() - start;
  polling = false;
  if (reply.ok) handle(reply.data);
  if (S.gate) return;
  if (S.op && S.op.running) schedule(document.hidden ? 3000 : Math.min(2000, Math.max(450, cost * 3)));
}

export function handle(op) {
  if (!op || typeof op !== 'object') return;
  const before = S.job;
  if (op.running && S.op && S.op.running && S.op.cancelling && S.op.seq === op.seq) op.cancelling = true;
  S.op = op;
  if (op.running) {
    S.job = true;
    if (!before && !Jobs.watching && !Sheet.isOpen() && op.kind !== 'auto') Jobs.watching = true;
    if (Jobs.watching) openProgress(op);
    else {
      showMini(true);
      paint(op);
    }
    if (!before) applyLocks();
    if (!before || !timer) schedule(450);
    return;
  }
  S.job = false;
  clearTimeout(timer);
  timer = 0;
  speed = { at: 0, bytes: 0, value: 0 };
  showMini(false);
  applyLocks();
  const fresh = op.seq && op.seq > S.seen && op.state && op.state !== 'idle';
  if (!fresh) {
    if (Sheet.view() === 'progress' && before) Sheet.close();
    Jobs.watching = false;
    return;
  }
  S.seen = op.seq;
  store.set('sb-seq', String(op.seq));
  if (!before && !(op.ended && nowSec() - op.ended < 600)) return;
  S.addonPick = null;
  if (Jobs.watching || Sheet.view() === 'progress') result(op);
  else if (op.kind !== 'auto' || op.code !== 'up_to_date') toast(op.message, op.state === 'success' ? 'on' : (op.state === 'cancelled' ? '' : 'hot'));
  Jobs.watching = false;
  emit('finished', op);
  loadAll();
}

function changes(op, held) {
  const parts = [];
  if (Number(op.added)) parts.push('➕ ' + num(op.added) + ' new');
  if (Number(op.removed)) parts.push('➖ ' + num(op.removed) + ' removed');
  const samples = String(op.diff || '').split(' ').filter((x) => x.length > 1);
  if (!parts.length && !samples.length) return null;
  return h('div', { class: 'changes' }, h('p', { text: '📊 ' + (parts.length ? parts.join(' · ') : (held ? 'Examples from the held version' : 'What changed')) }),
    samples.length ? h('div', { class: 'chips' }, samples.map((x) => {
      const node = chip((x.charAt(0) === '+' ? '+ ' : '− ') + x.slice(1));
      node.setAttribute('data-copy', x.slice(1));
      return node;
    })) : null);
}

function success(op) {
  const titles = { update: 'Lists updated', auto: 'Lists updated', addons: 'Add-ons applied', trial: 'Trial started', revert: 'Back to your list', profile: 'Profile applied', history: 'Setup restored', restore: 'Backup restored', family: 'Family Mode' };
  const own = ['trial', 'revert', 'profile', 'history', 'restore', 'family'].indexOf(op.kind) >= 0;
  const out = { icon: own ? jobIcon(op) : '✅', title: titles[op.kind] || 'Ready to go', body: [text(stripLead(op.message))], actions: null };
  if (op.code === 'up_to_date') out.title = 'Already up to date';
  if (op.code === 'unchanged') out.title = 'Nothing to change';
  if (op.code === 'held' || op.held) {
    out.body.push(changes(op, true));
    out.body.push(note('🛡️ A sudden jump in size usually means a list was broken or replaced on its way to you. Install it only if you expect the change.', 'warm'));
    out.actions = [{ label: '⏰ Later', run: Sheet.close }, { label: '⬇️ Install anyway', kind: 'warm', run: installHeld }];
    if (op.code === 'held') {
      out.icon = '⚠️';
      out.title = 'Update held back';
    }
    return out;
  }
  out.body.push(changes(op, false));
  if (op.reboot) {
    out.body.push(note('💡 No rush. Your current protection keeps working until you reboot.', 'warm'));
    out.actions = [{ label: '⏰ Later', run: Sheet.close }, { label: '🔁 Reboot now', kind: 'warm', run: rebootFlow }];
  } else if (op.live) {
    out.body.push(note('⚡ Applied live. Apps that were already open may need a restart to notice.'));
  }
  return out;
}

function failure(op) {
  const titles = { apply: 'Couldn’t switch lists', update: 'Update failed', auto: 'Update failed', enable: 'Couldn’t enable blocking', setup: 'Download failed', addons: 'Couldn’t apply add-ons', trial: 'Couldn’t start the trial', revert: 'Couldn’t switch back', profile: 'Couldn’t apply the profile', history: 'Couldn’t restore that setup', restore: 'Couldn’t restore the backup', family: 'Couldn’t change Family Mode' };
  const guard = op.code === 'netguard';
  const out = { icon: guard ? '🧯' : '❌', title: guard ? 'Rolled back' : (titles[op.kind] || 'Something went wrong'), body: [text(stripLead(op.message))], actions: null };
  if (!/nothing was changed|restored|intact|rolled back/i.test(op.message || '')) out.body.push(note('🛟 Nothing was lost. Your previous hosts file is still in place.'));
  const again = { apply: () => startApply(op.list), update: runUpdate, setup: runUpdate, enable: turnOn }[op.kind];
  if (again) out.actions = [{ label: 'Close', run: Sheet.close }, { label: '🔁 Try again', kind: 'primary', run: again }];
  return out;
}

function result(op) {
  let view = { icon: '✖️', title: 'Cancelled', body: [text(stripLead(op.message))], actions: null };
  if (op.state === 'success') view = success(op);
  else if (op.state !== 'cancelled') view = failure(op);
  Sheet.show({ icon: view.icon, title: view.title, body: view.body, view: 'result', actions: view.actions || [{ label: '👌 Got it', kind: 'primary', run: Sheet.close }] });
}

export function refused(reply, title) {
  Jobs.watching = false;
  if (S.gate) return;
  const busy = reply.code === 'busy';
  Sheet.show({
    icon: busy ? '⏳' : (reply.code === 'already_active' ? '⚠️' : '❌'),
    title: busy ? 'Please wait' : (reply.code === 'already_active' ? 'Already active' : (title || 'Something went wrong')),
    body: [text(stripLead(reply.message))],
    view: 'result',
    actions: [{ label: '👌 Got it', kind: 'primary', run: Sheet.close }]
  });
}

export async function startJob(op, command, args, title) {
  if (locked()) return null;
  Jobs.watching = true;
  speed = { at: 0, bytes: 0, value: 0 };
  openProgress(Object.assign({ running: true, phase: 'prepare', bytes: 0, total: 0, cancellable: false }, op));
  const reply = await sync(command, args);
  if (!reply.ok) {
    refused(reply, title);
    load('status');
    return reply;
  }
  if (reply.code === 'started') {
    handle(reply.data.op);
    return reply;
  }
  Jobs.watching = false;
  Sheet.close();
  toast(reply.message, 'on');
  loadAll();
  return reply;
}

export function settle(reply, action) {
  if (reply.data && reply.data.rules) takeRules(reply.data);
  if (reply.ok && reply.code === 'started') {
    Jobs.watching = true;
    handle(reply.data.op);
    return;
  }
  if (!reply.ok && reply.code === 'busy') {
    refused(reply);
    return;
  }
  toast(reply.message, reply.ok ? 'on' : 'hot', reply.ok ? action : null);
  loadAll();
}

on('op', handle);

document.addEventListener('visibilitychange', () => {
  if (!document.hidden && S.job) schedule(0);
});
