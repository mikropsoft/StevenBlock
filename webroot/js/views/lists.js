import { h, fill, setText } from '../lib/dom.js';
import { S, isPaused, isReady, sameSet, enabledAddons, hold, applyLocks } from '../lib/state.js';
import { button, card, chip, emoji, empty, iconButton, note, segments, setToggle, skeleton, strength, toggle } from '../lib/ui.js';
import { LEVEL_STEP, count, date, num } from '../lib/format.js';
import { openList, pickedAddons, addonChanges, applyAddons, addCustom, removeCustom, togglePack, refreshDetails } from '../lib/actions.js';

const GROUPS = [['unified', '📋 Unified lists', 'One list for ads, trackers and malware'], ['hagezi', '🛡️ HaGeZi lists', 'From basic to maximum protection']];
const ADDON_GROUPS = [['content', '🎭 Content categories'], ['security', '🔐 Security'], ['tracker', '📱 Device and app trackers'], ['custom', '🔗 Your own lists']];

const listView = { tab: 'main' };


function listRow(l) {
  const name = h('span', { class: 'row-title', text: l.name });
  const tags = h('span', { class: 'row-tags' });
  const meta = h('span', { class: 'row-meta' });
  const mark = h('span', { class: 'radio', 'aria-hidden': 'true' });
  const node = h('button', { class: 'row is-link is-top', type: 'button', onclick: () => openList(l.id) }, mark, h('span', { class: 'row-text' }, h('span', { class: 'row-line' }, name, tags), h('span', { class: 'row-desc', text: l.desc }), meta));
  const update = (l) => {
    const st = S.status;
    const active = S.lists.active === l.id && (!st || isReady(st));
    node.classList.toggle('is-active', active);
    node.setAttribute('aria-current', active ? 'true' : 'false');
    fill(tags, strength(l.level, LEVEL_STEP[l.level] || 1, l.levelText));
    const known = l.count !== null && l.count !== undefined;
    let line = [];
    if (l.usable === false) line = [h('span', { class: 'is-warm', text: '🔒 Needs TLS 1.3' })];
    else if (l.warn === 'retired') line = [h('span', { class: 'is-warm', text: '📦 No longer maintained' })];
    else if (known) line = [h('span', { text: num(l.count) + ' entries' }), l.date ? h('span', { text: date(l.date) }) : null];
    else if (l.error && !l.busy) line = [h('span', { class: 'is-warm', text: '⚠️ Details unavailable' })];
    else line = [skeleton('is-line')];
    if (active) line.push(h('span', { class: 'is-on', text: 'Active' }));
    else if (l.cached) line.push(h('span', { class: 'is-on', text: '⚡ Cached' }));
    fill(meta, line);
  };
  update(l);
  return { node: node, update: update };
}

function mainPane(ctx) {
  const rows = {};
  const info = h('div', { class: 'slot wide' });
  const box = h('div', { class: 'stack wide' });
  let signature = '';
  const update = () => {
    const L = S.lists;
    const st = S.status;
    fill(info, st && !st.enabled ? note(isPaused(st) ? '⏸️ Blocking is paused. Resume it to switch or update lists.' : '🔴 The blocker is off. Turn it on to switch or update lists.', 'warm') : null);
    if (!L) {
      fill(box, GROUPS.map((g) => card({ title: g[1] }, h('div', { class: 'rows' }, [1, 2, 3].map(() => h('div', { class: 'row' }, h('span', { class: 'row-text' }, skeleton('is-line'), skeleton('is-long'))))))));
      return;
    }
    const next = L.lists.map((l) => l.id).join();
    if (next !== signature) {
      signature = next;
      L.lists.forEach((l) => { rows[l.id] = listRow(l); });
      fill(box, GROUPS.map((g) => {
        const items = L.lists.filter((l) => l.group === g[0]);
        return items.length ? card({ title: g[1], note: g[2] }, h('div', { class: 'rows' }, items.map((l) => rows[l.id].node))) : null;
      }));
      return;
    }
    L.lists.forEach((l) => rows[l.id].update(l));
  };
  ctx.on('lists', update);
  ctx.on('status', update);
  update();
  return [info, box];
}

function addonRow(a, ctx) {
  const tags = h('span', { class: 'row-tags' });
  const meta = h('span', { class: 'row-meta' });
  const control = toggle(a.name, false, () => pick(a.id), 'ready');
  const remove = a.custom ? iconButton('trash', 'Remove ' + a.name, () => removeCustom(a.id), { plain: true, lock: 'busy' }) : null;
  const node = h('div', { class: 'row is-top' }, emoji(a.icon || '🧩'), h('span', { class: 'row-text' }, h('span', { class: 'row-line' }, h('span', { class: 'row-title', text: a.name }), tags), h('span', { class: 'row-desc', text: a.desc }), meta), remove, control);
  const update = (a) => {
    const picked = pickedAddons().indexOf(a.id) >= 0;
    setToggle(control, picked);
    hold(control, a.family);
    control.title = a.family ? 'Family Mode keeps this add-on on' : '';
    node.classList.toggle('is-changed', picked !== !!a.enabled);
    fill(tags,
      a.family ? chip('👨‍👩‍👧 Family Mode', 'on') : null,
      a.suggested ? chip('✨ For your device', 'on') : null,
      a.warn === 'heavy' ? chip('🐘 Large', 'warm') : null,
      a.warn === 'breaks' ? chip('⚠️ Strict', 'warm') : null);
    const known = a.count !== null && a.count !== undefined ? a.count : a.installed;
    if (known !== null && known !== undefined) fill(meta, h('span', { text: count(known, 'entry', 'entries') }), a.enabled && a.added !== null && a.added !== undefined ? h('span', { class: 'is-on', text: num(a.added) + ' new' }) : null);
    else if (a.error && !a.busy) fill(meta, h('span', { class: 'is-warm', text: '⚠️ Details unavailable' }));
    else if (a.custom && !a.busy) fill(meta, h('span', { text: a.enabled ? 'Installed' : 'Size shown after the first download' }));
    else fill(meta, skeleton('is-line'));
  };
  const pick = (id) => {
    const next = pickedAddons().slice();
    const at = next.indexOf(id);
    if (at >= 0) next.splice(at, 1);
    else next.push(id);
    S.addonPick = sameSet(next, enabledAddons()) ? null : next;
    ctx.repaint();
  };
  update(a);
  return { node: node, update: update };
}

function addonPane(ctx) {
  const rows = {};
  const info = h('div', { class: 'slot wide' });
  const box = h('div', { class: 'stack wide' });
  const label = h('span', { class: 'action-text' });
  const reset = button('Reset', { small: true, onclick: () => { S.addonPick = null; ctx.repaint(); } });
  const apply = button('✅ Apply', { small: true, kind: 'primary', lock: 'ready', onclick: applyAddons });
  const strip = h('div', { class: 'action-bar', hidden: true }, label, reset, apply);
  const add = button('Add a list', { small: true, icon: 'plus', lock: 'busy', onclick: addCustom });
  let signature = null;
  const update = () => {
    const L = S.lists;
    const st = S.status;
    if (!L) {
      fill(box, card({ title: ADDON_GROUPS[0][1] }, h('div', { class: 'rows' }, [1, 2, 3].map(() => h('div', { class: 'row' }, h('span', { class: 'row-text' }, skeleton('is-line'), skeleton('is-long')))))));
      return;
    }
    let line = null;
    if (st && !st.enabled) line = isPaused(st) ? '⏸️ Blocking is paused. Resume it to change add-ons.' : '🔴 The blocker is off. Turn it on to change add-ons.';
    else if (st && !isReady(st)) line = '⏳ Download your main list first.';
    fill(info, line ? note(line, 'warm') : null);
    const next = L.addons.map((a) => a.id).join();
    if (next !== signature) {
      signature = next;
      L.addons.forEach((a) => { rows[a.id] = addonRow(a, ctx); });
      fill(box, ADDON_GROUPS.map((g) => {
        const items = L.addons.filter((a) => a.group === g[0]);
        if (!items.length && g[0] !== 'custom') return null;
        return card({ title: g[1], side: g[0] === 'custom' ? add : null }, items.length ? h('div', { class: 'rows' }, items.map((a) => rows[a.id].node)) : empty('🌱 Add any HTTPS hosts or domain list by its address.'));
      }));
    } else {
      L.addons.forEach((a) => rows[a.id].update(a));
    }
    hold(add, L.addons.filter((a) => a.custom).length >= (L.customMax || 8));
    const diff = addonChanges();
    const n = diff.on.length + diff.off.length;
    strip.hidden = !n;
    setText(label, '🧩 ' + count(n, 'change', 'changes'));
    applyLocks();
  };
  ctx.repaint = update;
  ctx.on('lists', update);
  ctx.on('status', update);
  update();
  return [info, box, strip];
}

function packPane(ctx) {
  const info = h('div', { class: 'slot wide' }, note('🩹 A fix pack lets the domains through that a kind of app needs. Turn one on when that app misbehaves.'));
  const box = h('div', { class: 'wide' });
  const update = () => {
    const packs = (S.lists && S.lists.packs) || null;
    if (!packs) {
      fill(box, card({}, skeleton('is-line'), skeleton('is-long')));
      return;
    }
    fill(box, card({ class: 'is-list' }, packs.length ? packs.map((p) => h('div', { class: 'row is-top' }, emoji(p.icon || '🩹'), h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: p.name }), h('span', { class: 'row-desc', text: p.desc }), h('span', { class: 'row-meta' }, h('span', { text: 'Lets ' + count(p.count, 'domain', 'domains') + ' through' }))), toggle(p.name, p.enabled, () => togglePack(p.id), 'ready'))) : empty('🌱 No fix packs are available right now.')));
  };
  ctx.on('lists', update);
  update();
  return [info, box];
}

const PANES = { main: mainPane, addons: addonPane, packs: packPane };

export const lists = {
  title: 'Lists',
  note: 'Choose what StevenBlock blocks',
  parts: ['lists', 'status'],
  build(ctx) {
    if (ctx.arg && PANES[ctx.arg]) listView.tab = ctx.arg;
    const pane = h('div', { class: 'stack wide' });
    let offs = [];
    const show = (tab) => {
      listView.tab = tab;
      offs.forEach((off) => off());
      offs = [];
      const scope = { go: ctx.go, repaint: () => null, on: (name, fn) => { offs.push(ctx.on(name, fn)); } };
      fill(pane, PANES[tab](scope));
    };
    const tabs = segments([['main', 'Main list'], ['addons', 'Add-ons'], ['packs', 'Fix packs']], listView.tab, show, 'List type');
    ctx.refresh = () => refreshDetails('');
    show(listView.tab);
    return [h('div', { class: 'wide' }, tabs), pane];
  }
};

