import { h, fill, icon, setText } from './lib/dom.js';
import { S, on, load, loadAll, applyLocks } from './lib/state.js';
import { call, problem } from './lib/bridge.js';
import { Sheet, button, copy, iconButton, toast } from './lib/ui.js';
import './lib/jobs.js';
import { home, status, health } from './views/home.js';
import { lists } from './views/lists.js';
import { rules } from './views/rules.js';
import { tools, protection, bench, recorder, family, profiles, history, backup, logs } from './views/tools.js';
import { settings, applyTheme, currentTheme, pickTheme } from './views/settings.js';

const TABS = [['home', 'Home'], ['lists', 'Lists'], ['rules', 'Rules'], ['tools', 'Tools'], ['settings', 'Settings']];
const ROUTES = {
  home: home,
  'home/status': status,
  lists: lists,
  rules: rules,
  tools: tools,
  'tools/protection': protection,
  'tools/health': health,
  'tools/speed': bench,
  'tools/recorder': recorder,
  'tools/family': family,
  'tools/profiles': profiles,
  'tools/history': history,
  'tools/backup': backup,
  'tools/logs': logs,
  settings: settings
};
const GATES = {
  no_token: ['🔑', 'Secure session required', 'Open StevenBlock from your root manager: tap the Action ▶️ button on the StevenBlock module card. It starts the local WebUI with a one-time secure link.'],
  unauthorized: ['🔑', 'Session expired', 'This WebUI session isn’t valid anymore. Tap the Action ▶️ button on StevenBlock in your root manager to open a fresh one.'],
  offline: ['🔌', 'The WebUI server stopped', 'The local server stops by itself after 10 minutes without activity. Tap the Action ▶️ button on StevenBlock in your root manager to start it again.'],
  framed: ['🚫', 'Blocked for your safety', 'StevenBlock never runs inside another page. Open it from the Action ▶️ button on the StevenBlock module card.'],
  bridge: ['❌', 'Couldn’t reach StevenBlock', 'The module didn’t answer. Make sure StevenBlock is installed and enabled. If you just installed it, reboot first.']
};

const root = document.documentElement;
const app = document.getElementById('app');
const scroll = {};
let current = { path: '', close: () => null, refresh: null };

const themeButton = iconButton('sun', 'Switch theme', () => {
  pickTheme(root.getAttribute('data-theme') === 'light' ? 'dark' : 'light');
  paintTheme();
  if (current.path === 'settings') render(true);
});
const refreshButton = iconButton('refresh', 'Refresh', refresh);
const backButton = iconButton('back', 'Back', goBack);
const brand = h('div', { class: 'brand' }, h('span', { class: 'mark' }, icon('shield')), h('span', { text: 'StevenBlock' }));
const topbar = h('header', { class: 'topbar' }, backButton, brand, h('span', { class: 'space' }), refreshButton, themeButton);
const main = h('main', { class: 'page', id: 'page', tabindex: '-1' });
const links = TABS.map((t) => h('a', { href: '#/' + t[0], onclick: (e) => { e.preventDefault(); go(t[0]); } }, icon(t[0]), h('span', { text: t[1] })));
const dock = h('nav', { class: 'dock', 'aria-label': 'Main' }, links);
const shell = h('div', { class: 'shell' }, topbar, main, dock);

function paintTheme() {
  const light = root.getAttribute('data-theme') === 'light';
  fill(themeButton, icon(light ? 'moon' : 'sun'));
  themeButton.setAttribute('aria-label', light ? 'Switch to the dark theme' : 'Switch to the light theme');
  themeButton.title = themeButton.getAttribute('aria-label');
}

function pathNow() {
  const path = (window.location.hash || '').replace(/^#\/?/, '');
  return ROUTES[path] ? path : 'home';
}

function depth() {
  const state = window.history.state;
  return state && Number(state.depth) ? Number(state.depth) : 0;
}

function go(path, arg) {
  const claimed = Sheet.claim();
  Sheet.close();
  if (path === current.path && !arg) {
    if (claimed) window.history.replaceState({ depth: depth() }, '');
    window.scrollTo({ top: 0, behavior: 'auto' });
    return;
  }
  const tab = path.indexOf('/') < 0;
  const swap = claimed || (tab && current.path !== 'home');
  const state = { depth: swap ? Math.max(depth(), claimed ? 1 : 0) : depth() + 1 };
  scroll[current.path] = window.scrollY;
  scroll[path] = 0;
  if (swap) window.history.replaceState(state, '', '#/' + path);
  else window.history.pushState(state, '', '#/' + path);
  render(false, arg);
}

function goBack() {
  if (depth() > 0) {
    window.history.back();
    return;
  }
  const parent = current.path.split('/')[0] || 'home';
  window.history.replaceState({ depth: 0 }, '', '#/' + parent);
  render(false);
}

async function refresh() {
  if (refreshButton.classList.contains('is-busy')) return;
  refreshButton.classList.add('is-busy');
  try {
    await Promise.all([current.refresh ? current.refresh() : null, loadAll()]);
  } finally {
    refreshButton.classList.remove('is-busy');
  }
}

function render(keep, arg) {
  const path = pathNow();
  const route = ROUTES[path];
  const tab = path.split('/')[0];
  const index = TABS.map((t) => t[0]).indexOf(tab);
  current.close();
  const heading = h('h1', { text: route.title });
  const subtitle = h('p', { text: route.note });
  const offs = [];
  let alive = true;
  const ctx = {
    arg: arg || '',
    go: go,
    refresh: null,
    alive: () => alive,
    on: (name, fn) => {
      const off = on(name, fn);
      offs.push(off);
      return off;
    },
    leave: (fn) => offs.push(fn),
    title: (value, line) => {
      setText(heading, value);
      setText(subtitle, line);
    }
  };
  current = {
    path: path,
    refresh: null,
    close: () => {
      alive = false;
      offs.forEach((fn) => fn());
    }
  };
  const isTab = path === tab;
  root.setAttribute('data-tab', String(index));
  topbar.classList.toggle('is-detail', !isTab);
  backButton.hidden = isTab;
  brand.hidden = !isTab;
  links.forEach((a, i) => {
    if (i === index) a.setAttribute('aria-current', 'page');
    else a.removeAttribute('aria-current');
  });
  const nodes = route.build(ctx);
  current.refresh = ctx.refresh;
  const next = h('div', { class: 'page-in' + (keep ? ' is-still' : '') }, h('div', { class: 'page-head' }, heading, subtitle), h('div', { class: 'stack' }, nodes));
  fill(main, next);
  document.title = path === 'home' ? 'StevenBlock' : route.title + ' · StevenBlock';
  applyLocks();
  if (!keep) window.scrollTo(0, scroll[path] || 0);
  if (S.ready && !keep && route.parts) load.apply(null, route.parts);
}

function showGate(code) {
  if (S.gate === code) return;
  S.gate = code;
  Sheet.close();
  current.close();
  current = { path: '', close: () => null, refresh: null };
  const info = GATES[code] || GATES.bridge;
  const retry = button('🔁 Try again', { kind: 'primary', onclick: async () => {
    retry.disabled = true;
    const reply = await call('ping');
    retry.disabled = false;
    if (!reply.ok) {
      toast(reply.message, 'hot');
      if (reply.code !== 'bridge') showGate(reply.code);
      return;
    }
    S.gate = '';
    start();
  } });
  fill(app, h('main', { class: 'gate' }, h('span', { class: 'gate-icon', 'aria-hidden': 'true', text: info[0] }), h('h1', { text: info[1] }), h('p', { text: info[2] }), code === 'framed' ? null : retry));
}

function open() {
  if (shell.parentNode !== app) fill(app, shell);
  render(false);
}

async function start() {
  const stop = problem();
  if (stop) {
    showGate(stop);
    return;
  }
  open();
  const reply = await load('status', 'rules');
  if (S.gate) return;
  if (!reply.ok || !S.status) {
    showGate('bridge');
    return;
  }
  S.ready = true;
  load('lists', 'advice');
}

function guardSelection() {
  const text = (target) => {
    const node = target && target.nodeType === 3 ? target.parentElement : target;
    return node && node.closest ? node : null;
  };
  document.addEventListener('contextmenu', (e) => {
    const node = text(e.target);
    if (!node || node.closest('input, textarea')) return;
    e.preventDefault();
    const source = node.closest('[data-copy]');
    const value = source ? source.getAttribute('data-copy') : '';
    if (!value) return;
    copy(value).then((ok) => { if (ok) toast('📋 Copied: ' + (value.length > 48 ? value.slice(0, 47) + '…' : value), 'on'); });
  });
  document.addEventListener('dragstart', (e) => e.preventDefault());
}

function listen() {
  on('gate', showGate);
  window.addEventListener('popstate', () => {
    if (Sheet.popped()) return;
    if (S.gate) return;
    scroll[current.path] = window.scrollY;
    if (pathNow() !== current.path) render(false);
  });
  window.addEventListener('scroll', () => topbar.classList.toggle('is-raised', window.scrollY > 8), { passive: true });
  document.addEventListener('visibilitychange', () => {
    if (!document.hidden && S.ready && !S.gate) load('status', 'rules');
  });
  setInterval(() => {
    if (!document.hidden && S.ready && !S.gate && !S.job) load('status');
  }, 60000);
  if (window.matchMedia) {
    const query = window.matchMedia('(prefers-color-scheme: light)');
    const follow = () => {
      if (currentTheme() !== 'auto') return;
      applyTheme('auto');
      paintTheme();
    };
    if (query.addEventListener) query.addEventListener('change', follow);
    else query.addListener(follow);
  }
}

if ('scrollRestoration' in window.history) window.history.scrollRestoration = 'manual';
if (!window.history.state || window.history.state.guard) window.history.replaceState({ depth: 0 }, '');
applyTheme(currentTheme());
paintTheme();
guardSelection();
listen();
start();

