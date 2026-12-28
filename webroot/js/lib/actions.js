import { h } from './dom.js';
import { S, api, load, loadAll, locked, sync, takeRules, findList, findAddon, listName, enabledAddons, isPaused, isReady, hold, setSync, packName, appliedText } from './state.js';
import { Sheet, confirm, button, text, note, toast, facts, strength, field, domainProps, hint, area, segments, textSheet, checkIcon } from './ui.js';
import { startJob, settle, refused } from './jobs.js';
import { VERSION, VERSION_CODE, RULE_MAX, LEVEL, LEVEL_STEP, AUTO_TEXT, num, size, plural, count, date, stamp, ago, clock, iso, maskHost, checkUrl, extractDomain, parseRules, parseBackup } from './format.js';
import { mode } from './bridge.js';

export const UNDO = { label: '↩️ Undo', run: undoLast };

const ADDON_WARN = {
  dns: '🔐 Encrypted DNS bypass blocks public DNS-over-HTTPS servers, so browsers and apps fall back to the system resolver. Your Android Private DNS provider stays reachable automatically.',
  heavy: '🐘 Threat Intelligence is very large. On some ROMs a very large hosts file makes DNS lookups slower.',
  breaks: '👥 Social networks blocks the networks themselves. Their apps and websites stop working.'
};

export async function undoLast() {
  if (locked()) return;
  settle(await sync('undo'));
}

export function startApply(id) {
  return startJob({ kind: 'apply', list: id }, 'apply', [id], 'Couldn’t switch lists');
}

export function runUpdate() {
  const st = S.status;
  if (!st || !st.enabled || locked()) return null;
  const ready = isReady(st);
  return startJob({ kind: ready ? 'update' : 'setup', list: st.list, phase: ready ? 'check' : 'prepare' }, 'update', [], 'Couldn’t start the update');
}

export function installHeld() {
  const st = S.status;
  if (!st || !st.enabled || locked()) return null;
  return startJob({ kind: 'update', list: st.list, phase: 'check' }, 'update', ['force'], 'Couldn’t start the update');
}

function pickRow(title, items, onpick) {
  return h('div', { class: 'pick' }, h('p', { class: 'hint', text: title }), h('div', { class: 'button-row' }, items.map((item) => button(item[1], { small: true, onclick: () => onpick(item[0]) }))));
}

export function openList(id) {
  const l = findList(id);
  const st = S.status;
  if (!l || !st) return;
  const active = S.lists.active === id && isReady(st);
  const strict = l.level === 'orange' || l.level === 'red';
  const known = l.count !== null && l.count !== undefined;
  const body = [
    h('div', { class: 'center' }, strength(l.level, LEVEL_STEP[l.level] || 1, l.levelText)),
    text(l.desc),
    facts([['Entries', known ? num(l.count) : 'Unknown'], ['Download', l.size ? '~' + size(l.size) : 'Unknown'], ['Updated', l.date ? date(l.date) : 'Unknown']])
  ];
  const actions = [];
  if (l.usable === false) {
    body.push(note('🔒 This list needs TLS 1.3, which the downloader on this device can’t use.', 'warm'));
  } else if (active) {
    body.push(note('✅ This is your active list.', 'on'));
  } else {
    if (l.warn === 'retired') body.push(note('📦 This list isn’t maintained anymore. Pick another one if you can.', 'warm'));
    if (strict) body.push(note('⚠️ This is a strict list. Some sites or app features may stop working. You can always allow a domain in 🧩 Rules, or try the list for a while first.', 'warm'));
    if (!st.enabled) body.push(note(isPaused(st) ? '⏸️ Blocking is paused. Resume it to switch lists.' : '🔴 The blocker is off. Turn it on to switch lists.', 'warm'));
    else {
      body.push(note((st.live ? '⚡ It takes effect right away whenever your device allows it.' : '🔁 A reboot is needed to activate it.') + ' Your rules' + ((st.addons || []).length ? ' and add-ons' : '') + ' are kept.' + (l.cached ? ' This list is cached, so nothing is downloaded.' : '')));
      if (isReady(st)) {
        body.push(pickRow('🧪 Not sure? Try it, and StevenBlock switches back to ' + listName(st.list) + ' by itself.', [[30, '30 min'], [60, '1 hour'], [240, '4 hours']], (minutes) => {
          Sheet.close();
          startJob({ kind: 'trial', list: id }, 'try', [id, minutes], 'Couldn’t start the trial');
        }));
      }
    }
  }
  if (!active && l.usable !== false && st.enabled) {
    actions.push({ label: 'Not now', run: Sheet.close });
    actions.push({ label: '⬇️ Use this list', kind: 'primary', run: () => { if (!locked()) startApply(id); } });
  } else {
    actions.push({ label: '👌 Got it', kind: 'primary', run: Sheet.close });
  }
  Sheet.show({ icon: '📋', title: l.name, body: body, view: 'list', actions: actions });
}

export async function trial(what) {
  if (locked()) return;
  if (what === 'revert') {
    startJob({ kind: 'revert', list: S.status && S.status.trial ? S.status.trial.prev : '' }, 'try', ['revert'], 'Couldn’t switch back');
    return;
  }
  settle(await sync('try', ['keep']));
}

export function pickedAddons() {
  return S.addonPick || enabledAddons();
}

export function addonChanges() {
  const active = enabledAddons();
  const picked = pickedAddons();
  return { on: picked.filter((id) => active.indexOf(id) < 0), off: active.filter((id) => picked.indexOf(id) < 0) };
}

export async function applyAddons() {
  const diff = addonChanges();
  if (locked() || (!diff.on.length && !diff.off.length)) return;
  const items = [];
  const warnings = [];
  let extra = 0;
  diff.on.map(findAddon).filter(Boolean).forEach((a) => {
    items.push(h('li', { text: '➕ ' + (a.icon ? a.icon + ' ' : '') + a.name + (a.count ? ' · ~' + num(a.count) + ' entries' : '') }));
    extra += Number(a.count) || 0;
    if (ADDON_WARN[a.warn] && warnings.indexOf(ADDON_WARN[a.warn]) < 0) warnings.push(ADDON_WARN[a.warn]);
  });
  diff.off.map(findAddon).filter(Boolean).forEach((a) => items.push(h('li', { text: '➖ ' + (a.icon ? a.icon + ' ' : '') + a.name })));
  const body = [h('ul', { class: 'change-list' }, items)].concat(warnings.map((w) => note(w, 'warm')));
  if (extra) body.push(note('🧮 Up to ' + num(extra) + ' more entries. Domains your lists already block are only counted once.'));
  if (!await confirm({ icon: '🧩', title: 'Apply add-on changes?', body: body, ok: '✅ Apply' })) return;
  startJob({ kind: 'addons', list: S.status ? S.status.list : '' }, 'addons', [pickedAddons().join(',')], 'Couldn’t apply add-ons');
}

export function addCustom() {
  if (locked()) return;
  const url = field(domainProps('https://example.com/hosts.txt', 'List address'), 'Address');
  const name = field({ type: 'text', maxlength: '40', placeholder: 'Optional' }, 'Name');
  const line = hint('Hosts files, plain domain lists and simple ||domain^ lists are understood.');
  const submit = () => {
    const c = checkUrl(url.input.value);
    if (c.err) {
      line.set(c.err, 'hot');
      return;
    }
    startJob({ kind: 'addons', list: S.status ? S.status.list : '' }, 'source-add', [c.url, name.input.value.trim()], 'Couldn’t add the list');
  };
  url.input.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); name.input.focus(); } });
  name.input.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); submit(); } });
  Sheet.show({
    icon: '🔗',
    title: 'Add your own list',
    body: [url, name, line, note('🛡️ Whatever a list contains, StevenBlock only ever turns its entries into blocks. A list can’t redirect a domain somewhere else.')],
    view: 'custom',
    actions: [{ label: 'Not now', run: Sheet.close }, { label: '➕ Add list', kind: 'primary', run: submit }]
  });
}

export async function removeCustom(id) {
  const a = findAddon(id);
  if (!a || locked()) return;
  const ok = await confirm({ icon: '🗑️', title: 'Remove ' + a.name + '?', body: [text('The list is removed from StevenBlock' + (a.enabled ? ' and its entries stop being blocked.' : '.'))], ok: 'Remove', kind: 'hot' });
  if (!ok) return;
  S.addonPick = null;
  settle(await sync('source-del', [id]));
}

export async function togglePack(id) {
  if (locked()) return;
  const active = ((S.lists && S.lists.packs) || []).filter((p) => p.enabled).map((p) => p.id);
  const next = active.indexOf(id) >= 0 ? active.filter((x) => x !== id) : active.concat(id);
  const reply = await sync('packs', [next.join(',')]);
  settle(reply, reply.code === 'unchanged' ? null : UNDO);
}

export async function refreshDetails(id) {
  const reply = await api('meta-refresh', id ? [id] : []);
  if (!reply.ok) {
    toast(reply.message, 'hot');
    return;
  }
  if (!id) toast(reply.message);
  load('lists');
}

export async function pause(value) {
  if (locked()) return;
  const reply = await sync('pause', [value]);
  toast(reply.message, reply.ok ? 'warm' : 'hot');
  loadAll();
}

export async function resume() {
  if (locked()) return;
  settle(await sync('resume'));
}

export async function turnOn() {
  if (locked()) return;
  Sheet.close();
  settle(await sync('enable'));
}

export function customPause() {
  const minutes = field({ type: 'number', inputmode: 'numeric', min: '1', max: '1440', placeholder: 'Like 45' }, 'Minutes');
  const until = field({ type: 'time' }, 'Or until');
  const line = hint('Blocking turns back on by itself. A pause can last up to 24 hours.');
  minutes.input.addEventListener('input', () => { if (minutes.input.value) until.input.value = ''; });
  until.input.addEventListener('input', () => { if (until.input.value) minutes.input.value = ''; });
  Sheet.show({
    icon: '⏸️',
    title: 'Pause for a while',
    body: [h('div', { class: 'fields' }, minutes, until), line],
    view: 'pause',
    actions: [
      { label: 'Not now', run: Sheet.close },
      {
        label: '⏸️ Pause',
        kind: 'primary',
        run: () => {
          const n = Math.round(Number(minutes.input.value));
          const value = /^\d{2}:\d{2}$/.test(until.input.value) ? until.input.value : (n >= 1 && n <= 1440 ? String(n) : '');
          if (!value) {
            line.set('✏️ Enter 1 to 1,440 minutes, or pick a time.', 'hot');
            return;
          }
          Sheet.close();
          pause(value);
        }
      }
    ]
  });
}

export function pauseSheet() {
  Sheet.show({
    icon: '⏸️',
    title: 'Pause blocking?',
    body: [text('Nothing is blocked during the pause. Blocking turns back on by itself.'), h('div', { class: 'button-grid' }, [[5, '5 minutes'], [15, '15 minutes'], [60, '1 hour'], [0, 'Custom…']].map((c) => button(c[1], { onclick: () => {
      if (!c[0]) {
        customPause();
        return;
      }
      Sheet.close();
      pause(c[0]);
    } })))],
    view: 'pause',
    actions: [{ label: 'Not now', run: Sheet.close }]
  });
}

export async function power() {
  const st = S.status;
  if (!st || locked()) return;
  if (isPaused(st)) {
    resume();
    return;
  }
  if (!st.enabled) {
    turnOn();
    return;
  }
  const body = [text('Ads and trackers won’t be blocked ' + (st.live ? 'from now on' : 'after the next reboot') + '. Your lists and rules are kept, so you can turn it back on anytime.')];
  if (st.live && st.applied === 'applied' && isReady(st)) {
    body.push(pickRow('⏸️ Or pause it. Blocking turns back on by itself:', [[5, '5 min'], [15, '15 min'], [60, '1 hour'], [0, 'Custom']], (minutes) => {
      if (!minutes) {
        customPause();
        return;
      }
      Sheet.close();
      pause(minutes);
    }));
  }
  if (!await confirm({ icon: '🛡️', title: 'Turn StevenBlock off?', body: body, ok: 'Turn off', kind: 'hot', okIcon: 'power' })) return;
  const reply = await sync('disable');
  toast(reply.message, reply.ok ? 'warm' : 'hot');
  loadAll();
}

export async function resolveConflicts() {
  const mods = (S.status && S.status.conflictModules) || [];
  if (!mods.length || locked()) return;
  const names = mods.map((m) => m.name).join(', ');
  const them = plural(mods.length, 'it', 'them');
  const ok = await confirm({
    icon: '🧩',
    title: 'Turn off ' + names + '?',
    body: [text(names + ' also ' + plural(mods.length, 'replaces', 'replace') + ' /system/etc/hosts, so StevenBlock can’t block anything. Turn ' + them + ' off to let StevenBlock take over. You can turn ' + them + ' back on in your root manager.')],
    ok: 'Turn off',
    kind: 'warm'
  });
  if (!ok) return;
  setSync(true);
  let last = null;
  for (let i = 0; i < mods.length; i++) {
    last = await api('conflict-disable', [mods[i].id]);
    if (!last.ok) break;
  }
  setSync(false);
  toast(last.message, last.ok ? 'on' : 'hot');
  loadAll();
}

export async function rebootFlow() {
  const ok = await confirm({ icon: '🔁', title: 'Reboot now?', body: [text('Your device restarts to apply the new hosts file. Save your work in other apps first.')], ok: '🔁 Reboot', kind: 'warm' });
  if (!ok) return;
  const reply = await api('reboot');
  if (reply.ok) Sheet.show({ icon: '🔁', title: 'Rebooting…', body: [text('See you in a moment. Your new settings are active after the restart.')], fixed: true, view: 'reboot' });
  else refused(reply, 'Couldn’t reboot');
}

export async function repair() {
  if (locked()) return;
  const ok = await confirm({ icon: '🛠️', title: 'Repair StevenBlock?', body: [text('The hosts file is rebuilt from your cached lists and rules, checked again and mounted if needed. Nothing is downloaded.')], ok: '🛠️ Repair' });
  if (!ok) return;
  settle(await sync('repair'));
}

export async function openLink(id, list, domain) {
  const reply = await api('open', list ? [id, list, domain] : [id]);
  toast(reply.message, reply.ok ? '' : 'hot');
}

export async function setOption(key, value) {
  const reply = await api('set', [key, String(value)]);
  toast(reply.message, reply.ok ? 'on' : 'hot');
  load('status', 'advice');
  return reply.ok;
}

export async function addRule(type, value, minutes) {
  if (locked()) return { ok: false, message: '⏳ Another change is still being saved.' };
  const r = extractDomain(value, type);
  if (r.err) return { ok: false, message: r.err };
  const other = type === 'allow' ? 'block' : 'allow';
  const names = { allow: 'Allow', block: 'Block' };
  if (S.rules[type].indexOf(r.domain) >= 0) return { ok: false, message: '⚠️ ' + r.domain + ' is already in your ' + names[type] + ' rules.' };
  if (S.rules[other].indexOf(r.domain) >= 0) return { ok: false, message: '⚠️ ' + r.domain + ' is in your ' + names[other] + ' rules. Remove it there first.' };
  if (S.rules[type].length >= RULE_MAX && !minutes) return { ok: false, message: '📦 You’ve reached the limit of ' + num(RULE_MAX) + ' rules for this list. Remove some first.' };
  const reply = await sync('rule-add', minutes ? [type, r.domain, minutes] : [type, r.domain]);
  if (reply.ok) {
    takeRules(reply.data);
    toast(reply.message, 'on', UNDO);
    load('status', 'rules', 'advice');
  }
  return reply;
}

export async function removeRule(type, domain) {
  if (locked()) return false;
  const reply = await sync('rule-del', [type, domain]);
  if (reply.ok) takeRules(reply.data);
  toast(reply.message, reply.ok ? 'on' : 'hot', reply.ok ? UNDO : null);
  load('status', 'rules', 'advice');
  return reply.ok;
}

export function exportRules() {
  const n = S.rules.allow.length + S.rules.block.length;
  if (!n) {
    toast('🌱 You have no rules to export yet.');
    return;
  }
  textSheet({
    icon: '📤',
    title: 'Export rules',
    text: S.rules.allow.map((d) => 'allow ' + d).concat(S.rules.block.map((d) => 'block ' + d)).join('\n'),
    hint: count(n, 'rule', 'rules') + '. Keep this text somewhere safe and paste it into 📥 Import to bring them back.'
  });
}

async function sendImport(allow, block, mode) {
  const batches = [];
  let batch = { allow: [], block: [], size: 0 };
  const put = (type) => (domain) => {
    if (batch.size + domain.length + 1 > 40000) {
      batches.push(batch);
      batch = { allow: [], block: [], size: 0 };
    }
    batch[type].push(domain);
    batch.size += domain.length + 1;
  };
  allow.forEach(put('allow'));
  block.forEach(put('block'));
  batches.push(batch);
  let last = null;
  let added = 0;
  let skipped = 0;
  for (let i = 0; i < batches.length; i++) {
    last = await api('rules-import', [batches[i].allow.join(','), batches[i].block.join(','), i === 0 ? mode : 'merge']);
    const d = last.data;
    added += Number(d.added) || 0;
    skipped += (Number(d.invalid) || 0) + (Number(d.duplicate) || 0) + (Number(d.conflict) || 0) + (Number(d.limit) || 0);
    if (!last.ok && last.code !== 'import_nothing') return last;
  }
  if (batches.length === 1) return last;
  const done = added > 0 || mode === 'replace';
  return { ok: done, code: done ? 'rules_imported' : 'import_nothing', message: (done ? '📥 Imported ' + count(added, 'rule', 'rules') + '.' : 'ℹ️ Nothing new to import.') + (skipped ? ' ' + num(skipped) + ' skipped.' : ''), data: last.data };
}

export function importRules(fallbackType) {
  if (locked()) return;
  let merge = 'merge';
  let fallback = fallbackType;
  const box = area({ 'aria-label': 'Rules to import', placeholder: 'allow example.com\nallow *.cdn.example.com\nblock ads.example.net\n\nPlain domains, one per line, work too.' });
  const line = hint('Paste an exported list, or one domain per line.');
  const read = () => {
    const p = parseRules(box.value, fallback);
    if (!box.value.trim()) line.set('Paste an exported list, or one domain per line.');
    else line.set('✅ ' + num(p.allow.length) + ' allow · ⛔ ' + num(p.block.length) + ' block' + (p.skipped ? ' · 🚫 ' + num(p.skipped) + ' skipped' : ''), p.allow.length + p.block.length ? 'on' : 'hot');
    return p;
  };
  box.addEventListener('input', read);
  const submit = async () => {
    const p = read();
    const total = p.allow.length + p.block.length;
    if (!total) {
      line.set('✏️ There is nothing to import yet.', 'hot');
      return;
    }
    if (merge === 'replace') {
      const ok = await confirm({ icon: '♻️', title: 'Replace all rules?', body: [text('Your ' + count(S.rules.allow.length + S.rules.block.length, 'current rule is', 'current rules are') + ' removed and replaced by the ' + count(total, 'rule', 'rules') + ' you pasted.')], ok: '♻️ Replace', kind: 'hot' });
      if (!ok) return;
    } else {
      Sheet.close();
    }
    setSync(true);
    const reply = await sendImport(p.allow, p.block, merge);
    setSync(false);
    takeRules(reply.data);
    toast(reply.message, reply.ok ? 'on' : (reply.code === 'import_nothing' ? '' : 'hot'), reply.ok ? UNDO : null);
    load('status', 'rules', 'advice');
  };
  Sheet.show({
    icon: '📥',
    title: 'Import rules',
    body: [
      box,
      line,
      h('p', { class: 'field-label', text: 'Lines without allow or block count as' }),
      segments([['allow', '✅ Allow'], ['block', '⛔ Block']], fallback, (v) => { fallback = v; read(); }, 'Lines without a type'),
      h('p', { class: 'field-label', text: 'Your current rules' }),
      segments([['merge', '➕ Keep and add'], ['replace', '♻️ Replace all']], merge, (v) => { merge = v; }, 'Your current rules')
    ],
    view: 'import',
    actions: [{ label: 'Not now', run: Sheet.close }, { label: '📥 Import', kind: 'primary', run: submit }]
  });
}

export async function showBackup() {
  const reply = await api('backup');
  if (!reply.ok) {
    toast(reply.message, 'hot');
    return;
  }
  textSheet({ icon: '💾', title: 'Backup', text: reply.data.text || '', hint: 'Keep this text somewhere safe. Paste it into 📥 Restore to bring your setup back.' });
}

export async function sendBackup(where, node) {
  hold(node, true);
  const reply = await api('backup', [where]);
  hold(node, false);
  toast(reply.message, reply.ok ? 'on' : 'hot');
}

export function restoreSheet() {
  if (locked()) return;
  let merge = 'replace';
  const intro = 'Paste the text of a StevenBlock backup.';
  const box = area({ 'aria-label': 'Backup to restore', placeholder: 'stevenblock-backup 1\nlist stevenblack\naddons hz-doh\nallow example.com' });
  const line = hint(intro);
  const read = () => {
    const p = parseBackup(box.value);
    if (!box.value.trim()) line.set(intro);
    else if (!p.ok) line.set('🚫 This isn’t a StevenBlock backup.', 'hot');
    else {
      const parts = [];
      if (p.list) parts.push('📋 ' + listName(p.list));
      if (p.addons) parts.push('🧩 ' + count(p.addons.length, 'add-on', 'add-ons'));
      if (p.sources.length) parts.push('🔗 ' + count(p.sources.length, 'own list', 'own lists'));
      if (p.profiles.length) parts.push('⏰ ' + count(p.profiles.length, 'profile', 'profiles'));
      if (p.family && p.family.on === '1') parts.push('👨‍👩‍👧 Family Mode');
      parts.push('✅ ' + num(p.allow.length) + ' · ⛔ ' + num(p.block.length));
      if (p.skipped) parts.push('🚫 ' + num(p.skipped) + ' skipped');
      line.set(parts.join(' · '), 'on');
    }
    return p;
  };
  box.addEventListener('input', read);
  const submit = async () => {
    const p = read();
    if (!p.ok) {
      line.set(box.value.trim() ? '🚫 This isn’t a StevenBlock backup.' : '✏️ Paste a backup first.', 'hot');
      return;
    }
    if (p.list && S.status && !S.status.enabled) {
      line.set('🔴 Turn blocking on first. The backup includes your lists.', 'hot');
      return;
    }
    const ok = await confirm({ icon: '📥', title: 'Restore this backup?', body: [text('Your settings, your own lists and the main list with its add-ons are taken from the backup. ' + (merge === 'replace' ? 'Your current rules are replaced.' : 'The rules from the backup are added to your current ones.'))], ok: '📥 Restore' });
    if (ok) runRestore(p, merge);
  };
  Sheet.show({
    icon: '📥',
    title: 'Restore backup',
    body: [box, line, h('p', { class: 'field-label', text: 'Your current rules' }), segments([['replace', '♻️ Replace all'], ['merge', '➕ Keep and add']], merge, (v) => { merge = v; }, 'Your current rules')],
    view: 'restore',
    actions: [{ label: 'Not now', run: Sheet.close }, { label: '📥 Restore', kind: 'primary', run: submit }]
  });
}

async function runRestore(p, merge) {
  setSync(true);
  const problems = [];
  const step = async (command, args) => {
    const reply = await api(command, args);
    if (!reply.ok) problems.push(reply.message);
    return reply;
  };
  const keys = ['live', 'autoupdate', 'notify', 'wifionly', 'charging', 'action'].filter((k) => p.settings[k] !== undefined);
  for (let i = 0; i < keys.length; i++) await step('set', [keys[i], String(p.settings[keys[i]])]);
  const ids = {};
  const own = {};
  ((S.lists && S.lists.addons) || []).forEach((a) => { if (a.custom && a.url) own[a.url] = a.id; });
  for (let i = 0; i < p.sources.length; i++) {
    const s = p.sources[i];
    if (own[s.url]) {
      ids[s.id] = own[s.url];
      continue;
    }
    const reply = await step('source-add', [s.url, s.name, 'register']);
    if (reply.ok && reply.data.id) ids[s.id] = reply.data.id;
  }
  const mapped = (list) => list.map((id) => ids[id] || id).join(',');
  if (merge === 'replace' || p.allow.length || p.block.length) {
    const rules = await sendImport(p.allow, p.block, merge);
    takeRules(rules.data);
    if (!rules.ok && rules.code !== 'import_nothing') problems.push(rules.message);
  }
  if (p.packs) await step('packs', [p.packs.join(',')]);
  if (p.profiles.length) {
    const before = await api('profiles');
    const names = {};
    const times = {};
    ((before.ok && before.data.profiles) || []).forEach((x) => { names[x.name] = x.id; });
    ((before.ok && before.data.schedules) || []).forEach((x) => { times[x.days + x.start + x.end + x.profile] = true; });
    const pids = {};
    for (let i = 0; i < p.profiles.length; i++) {
      const x = p.profiles[i];
      if (names[x.name]) {
        pids[x.id] = names[x.name];
        continue;
      }
      const reply = await step('profile-put', [x.name, x.list, mapped(x.addons.split(',').filter(Boolean))]);
      if (reply.ok && reply.data.id) pids[x.id] = reply.data.id;
    }
    for (let i = 0; i < p.schedules.length; i++) {
      const x = p.schedules[i];
      const pid = pids[x.profile];
      if (pid && !times[x.days + x.range.replace('-', '') + pid]) await step('schedule-add', [x.days, x.range, pid]);
    }
  }
  setSync(false);
  if (problems.length) toast(problems[0], 'warm');
  if (p.list) {
    const family = p.family ? [p.family.on, p.family.yt, p.family.add].join(':') : '';
    startJob({ kind: 'restore', list: p.list }, 'restore', [p.list, mapped(p.addons || []), family], 'Couldn’t restore the backup');
    return;
  }
  if (!problems.length) toast('📥 Backup restored.', 'on');
  loadAll();
}

export function statusRows(st) {
  const addons = st.addons || [];
  const mounts = { manager: 'Root manager', self: 'StevenBlock (direct)', conflict: 'Another module', failed: '❌ Mount failed' };
  const kept = st.stats ? Number(st.stats.guarded) || 0 : 0;
  const ready = isReady(st);
  return [
    ['Protection', [
      ['🛡️ Blocker', st.enabled ? '🟢 On' : (isPaused(st) ? '⏸️ Paused until ' + clock(st.paused) : '🔴 Off')],
      ['🧪 Hosts file', appliedText(st.applied)[0]],
      ['🔗 Mounted by', mounts[st.mount] || '—'],
      ['🔁 Reboot pending', st.reboot ? '🟡 Yes' : 'No'],
      ['🔢 Domains blocked', ready ? (st.enabled ? num(st.domains) : '0') : '—'],
      ['🧾 File size', size(st.hostsSize)]
    ]],
    ['Lists and rules', [
      ['📋 Main list', st.listName || '—'],
      ['🎚️ Level', (LEVEL[st.level] || '') + ' ' + (st.levelText || '')],
      ['🧩 Add-ons', addons.length ? addons.map((a) => a.name).join(', ') : 'None'],
      ['🩹 Fix packs', (st.packs || []).length ? st.packs.map(packName).join(', ') : 'None'],
      ['✅ Allow rules', num(st.allow) + (st.stats && st.stats.allowed ? ' · unblocking ' + num(st.stats.allowed) : '')],
      ['⛔ Block rules', num(st.block)],
      ['⏳ Timed rules', st.temp ? num(st.temp) + ' · the next ends at ' + clock(st.tempNext) : 'None'],
      ['🧪 List trial', st.trial ? st.trial.name + ' until ' + clock(st.trial.until) : 'None'],
      ['👨‍👩‍👧 Family Mode', st.family ? 'On · YouTube ' + (st.familyYt === 'moderate' ? 'moderate' : 'strict') : 'Off']
    ]],
    ['Automation', [
      ['🕒 Last update', st.updated && ready ? stamp(st.updated) + ' · ' + ago(st.updated) : 'Never'],
      ['🔄 Auto-update', (AUTO_TEXT[st.autoupdate] || 'Off') + (st.autoupdate ? (st.sched ? ' · running' : ' · starts at boot') : '')],
      ['⏰ Schedule', st.profile ? st.profile + ' is active' : 'No profile active'],
      ['⏱️ Timer', st.timer ? 'Running' : 'Not needed'],
      ['⚡ Live apply', st.live ? 'On' : 'Off'],
      ['🔔 Notifications', st.notify ? 'On' : 'Off']
    ]],
    ['Device', [
      ['🔏 Private DNS', st.guard ? st.guard + ' (protected)' : 'No provider hostname set'],
      ['🛡️ Kept reachable', kept ? count(kept, 'essential domain', 'essential domains') + ' from your lists' : 'No essential domain is on your lists'],
      ['🧰 Root manager', (st.manager || 'Unknown') + (st.managerVersion ? ' ' + st.managerVersion : '')],
      ['📦 Module version', (st.version || VERSION) + ' (' + (st.versionCode || VERSION_CODE) + ')'],
      ['📚 List catalog', 'Revision ' + (st.catalog || 0)],
      ['🖥️ Interface', mode === 'ksu' ? 'Root manager WebUI' : 'Local server · 127.0.0.1:9090']
    ]]
  ];
}

export async function showReport(node) {
  hold(node, true);
  const reply = await api('bundle', ['status,logs']);
  const diag = await api('diag');
  hold(node, false);
  if (!reply.ok || !reply.data.status || !reply.data.status.ok) {
    toast(reply.message || '❌ StevenBlock didn’t respond. Please try again.', 'hot');
    return;
  }
  const st = reply.data.status.data;
  const out = ['StevenBlock ' + (st.version || VERSION) + ' (' + (st.versionCode || VERSION_CODE) + ') report'];
  statusRows(st).forEach((group) => {
    out.push('', group[0]);
    group[1].forEach((row) => out.push(row[0] + ': ' + row[1]));
  });
  if (st.conflicts && st.conflicts.length) out.push('Conflicting modules: ' + st.conflicts.join(', '));
  if (diag.ok) {
    out.push('', 'Health check');
    (diag.data.checks || []).forEach((c) => out.push(checkIcon(c.level) + ' ' + c.title + ': ' + c.detail));
  }
  const logs = ((reply.data.logs && reply.data.logs.ok && reply.data.logs.data.logs) || []).slice(-40);
  if (logs.length) {
    out.push('', 'Recent log');
    logs.forEach((l) => out.push(iso(l.t) + ' ' + l.l + ' ' + l.m));
  }
  const full = out.join('\n');
  textSheet({ icon: '📋', title: 'Report', text: st.guard ? full.split(st.guard).join(maskHost(st.guard)) : full, hint: 'Paste this into a bug report. Your Private DNS address is shortened. The log can include domains from your rules, so look it over before sharing.' });
}

export async function runAdvice(item, go) {
  if (item.cmd === 'ui') {
    go(item.arg === 'ptest' ? 'tools/protection' : (item.arg || 'lists'));
    return;
  }
  if (locked()) return;
  if (item.cmd === 'addons') {
    startJob({ kind: 'addons', list: S.status ? S.status.list : '' }, 'addons', [item.arg], 'Couldn’t apply add-ons');
    return;
  }
  const reply = await sync(item.cmd, item.cmd === 'set' ? item.arg.split(':') : [item.arg]);
  settle(reply, item.cmd === 'rules-prune' ? UNDO : null);
}
