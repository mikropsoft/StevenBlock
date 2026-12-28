import { h, fill, setText } from '../lib/dom.js';
import { S, api, load, locked, listName, isReady, sync, findList, findAddon, takeRules, hold, applyLocks } from '../lib/state.js';
import { button, card, checks, chip, empty, facts, field, hint, iconButton, linkRow, loading, note, segments, switchRow, confirm, text, textSheet, toast } from '../lib/ui.js';
import { DAY_NAMES, clock, count, countdown, daysText, hhmm, iso, logTime, num, plural, size, stamp, stripLead } from '../lib/format.js';
import { startJob, settle } from '../lib/jobs.js';
import { UNDO, undoLast, repair, showBackup, sendBackup, restoreSheet, openLink } from '../lib/actions.js';

export const tools = {
  title: 'Tools',
  note: 'Find a problem, automate, or go back in time',
  parts: ['status'],
  build(ctx) {
    const family = linkRow({ icon: '👨‍👩‍👧', title: 'Family Mode', desc: 'SafeSearch and YouTube Restricted Mode for every app', value: '', onclick: () => ctx.go('tools/family') });
    const profile = linkRow({ icon: '⏰', title: 'Profiles & Schedules', desc: 'Switch lists with a tap or by the clock', value: '', onclick: () => ctx.go('tools/profiles') });
    const recorder = linkRow({ icon: '🎬', title: 'Block Recorder', desc: 'See live which app reaches which blocked domain', value: '', onclick: () => ctx.go('tools/recorder') });
    const paint = () => {
      const st = S.status;
      setText(family.querySelector('.row-value'), st && st.family ? 'On' : 'Off');
      setText(profile.querySelector('.row-value'), (st && st.profile) || '');
      setText(recorder.querySelector('.row-value'), st && st.recording ? 'Recording' : '');
    };
    ctx.on('status', paint);
    paint();
    return [
      card({ title: 'Something doesn’t work?' }, h('div', { class: 'rows' },
        recorder,
        linkRow({ icon: '🛡️', title: 'Protection Test', desc: 'Check that Android and your browsers really block', onclick: () => ctx.go('tools/protection') }),
        linkRow({ icon: '🩺', title: 'Health check', desc: 'Test the hosts file, the mount and the network', onclick: () => ctx.go('tools/health') }),
        linkRow({ icon: '⚡', title: 'Speed Test', desc: 'Measure what the hosts file costs per lookup', onclick: () => ctx.go('tools/speed') }))),
      card({ title: 'Automation' }, h('div', { class: 'rows' }, family, profile)),
      card({ title: 'Safety net' }, h('div', { class: 'rows' },
        linkRow({ icon: '🕘', title: 'History & Undo', desc: 'Go back to an earlier setup', onclick: () => ctx.go('tools/history') }),
        linkRow({ icon: '💾', title: 'Backup & Restore', desc: 'Move your whole setup as text', onclick: () => ctx.go('tools/backup') }),
        linkRow({ icon: '🛠️', title: 'Repair', desc: 'Rebuild the hosts file from the cached lists', lock: 'busy', onclick: repair }))),
      card({ title: 'Behind the scenes' }, h('div', { class: 'rows' }, linkRow({ icon: '📜', title: 'Logs', desc: 'What StevenBlock did and when', onclick: () => ctx.go('tools/logs') })))
    ];
  }
};

export const protection = {
  title: 'Protection Test',
  note: 'Android’s resolver, your browsers and their secure DNS',
  build(ctx) {
    const box = h('div', { class: 'stack is-single wide' });
    const run = async () => {
      fill(box, loading('Checking Android’s resolver, your browsers and their secure DNS settings…'));
      const reply = await api('ptest');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'hot'));
        return;
      }
      fill(box, checks(reply.data, plural), note('💡 Open the browsers you use before the test. StevenBlock can only look inside apps that are running.'), h('div', { class: 'button-pair' }, button('🔁 Test again', { onclick: run })));
      load('advice');
    };
    ctx.refresh = run;
    run();
    return [box];
  }
};

export const bench = {
  title: 'Speed Test',
  note: 'What the hosts file costs on every lookup',
  build(ctx) {
    const box = h('div', { class: 'stack is-single wide' });
    const run = async () => {
      fill(box, loading('Looking up domains near the start and the end of your hosts file…'));
      const reply = await api('bench');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'warm'));
        return;
      }
      const d = reply.data;
      const top = Math.max(Number(d.front) || 0, Number(d.back) || 0, 1);
      const line = (label, value) => {
        const fillNode = h('i');
        fillNode.style.width = Math.max(2, (Number(value) || 0) / top * 100) + '%';
        return h('div', { class: 'measure' }, h('span', { text: label }), h('strong', { text: value + ' ms' }), h('span', { class: 'measure-track' }, fillNode));
      };
      const tone = d.verdict === 'slow' ? 'warm' : 'on';
      const names = { fast: '⚡ Fast', fine: '👍 Fine', slow: '🐢 Slow' };
      fill(box,
        h('div', { class: 'verdict is-' + tone }, h('strong', { text: names[d.verdict] || names.fine }), h('span', { text: stripLead(reply.message) })),
        card({ title: 'Time per lookup' }, line('Near the start of the file', d.front), line('Near the end of the file', d.back), facts([['Cost of the file', d.delta + ' ms'], ['File size', size(d.size)], ['Domains', num(d.domains)]])),
        note('ℹ️ Android reads the hosts file from top to bottom on every lookup. The difference between the start and the end shows what a big list costs on this ROM.'),
        h('div', { class: 'button-pair' }, button('🔁 Test again', { onclick: run })));
      load('advice');
    };
    ctx.refresh = run;
    run();
    return [box];
  }
};

const APP_NAMES = { '': '❔ Unknown app', root: '🛠️ Root process', android: '🤖 Android system', isolated: '🧩 Isolated process' };
const allowed = {};

export const recorder = {
  title: 'Block Recorder',
  note: 'Which app reaches which blocked domain',
  parts: ['rules'],
  build(ctx) {
    const box = h('div', { class: 'stack is-single wide' }, loading('Loading…'));
    let timer = 0;
    let last = null;

    const allow = async (domain, minutes) => {
      if (locked()) return;
      const reply = await sync('rule-add', minutes ? ['allow', domain, minutes] : ['allow', domain]);
      if (reply.ok) {
        allowed[domain] = minutes ? '✅ Allowed until ' + clock(reply.data.until) : '✅ Allowed';
        takeRules(reply.data);
        load('status');
      }
      toast(reply.message, reply.ok ? 'on' : 'hot', reply.ok ? UNDO : null);
      poll();
    };

    const source = (d) => {
      if (d.src === 'rule') return 'your Block rule';
      if (d.src === 'temp') return 'your timed Block rule';
      return d.src ? listName(d.src) : 'your lists';
    };

    const row = (d) => {
      const list = findList(d.src) || findAddon(d.src);
      const mine = d.src === 'rule' || d.src === 'temp';
      return h('div', { class: 'row is-column' },
        h('span', { class: 'row-line' }, h('span', { class: 'row-domain', 'data-copy': d.d, text: d.d }), h('span', { class: 'row-value', text: num(d.n) + '×' })),
        h('span', { class: 'row-meta' }, h('span', { text: 'By ' + source(d) }), Number(d.port) === 80 ? h('span', { text: 'HTTP' }) : null),
        mine ? null : (allowed[d.d] ? chip(allowed[d.d], 'on') : h('div', { class: 'button-row' },
          button('✅ Allow', { small: true, kind: 'allow', lock: 'busy', aria: 'Allow ' + d.d, onclick: () => allow(d.d, 0) }),
          button('⏳ 15 min', { small: true, lock: 'busy', aria: 'Allow ' + d.d + ' for 15 minutes', onclick: () => allow(d.d, 15) }),
          list && list.report ? button('🚩 Report', { small: true, aria: 'Report ' + d.d + ' as a false positive', onclick: () => openLink('report', d.src, d.d) }) : null)));
    };

    const start = async (minutes) => {
      Object.keys(allowed).forEach((k) => delete allowed[k]);
      const reply = await api('record', ['start', minutes]);
      toast(reply.message, reply.ok ? '' : 'hot');
      load('status');
      poll();
    };

    const command = async (name) => {
      const reply = await api('record', [name]);
      if (!reply.ok || name === 'clear') toast(reply.message, reply.ok ? '' : 'hot');
      load('status');
      poll();
    };

    const paint = (d) => {
      last = d;
      const apps = (d.apps || []).slice().sort((a, b) => b.total - a.total);
      const head = d.recording
        ? card({ class: 'recorder is-live' }, h('div', { class: 'recorder-top' }, h('span', { class: 'live-dot', 'aria-hidden': 'true' }), h('strong', { text: 'Recording' }), h('span', { class: 'row-value', text: countdown(Number(d.until) - Number(d.now)) + ' left' })), text('Open the app or website that misbehaves now. Every blocked domain it tries to reach shows up here.'), h('div', { class: 'button-row' }, button('⏹️ Stop', { kind: 'primary', onclick: () => command('stop') })))
        : card({ class: 'recorder' }, text(apps.length ? '✅ Recording finished. This is what StevenBlock blocked, grouped by app.' : 'Start recording, then open the app or website that doesn’t work. StevenBlock lists every blocked domain it tries to reach.'), h('div', { class: 'button-row' }, [[2, '🎬 2 min'], [5, '🎬 5 min'], [10, '🎬 10 min']].map((c) => button(c[1], { kind: c[0] === 2 ? 'primary' : '', onclick: () => start(c[0]) })), apps.length ? button('🧹 Clear', { onclick: () => command('clear') }) : null));
      fill(box, head,
        apps.map((a) => card({ title: APP_NAMES[a.pkg] !== undefined ? APP_NAMES[a.pkg] : '📱 ' + a.pkg, note: count(a.total, 'blocked attempt', 'blocked attempts') }, h('div', { class: 'rows' }, a.domains.slice().sort((x, y) => y.n - x.n).map(row)))),
        !apps.length && d.recording ? empty('👀 Nothing was blocked yet.') : null,
        note('ℹ️ Chrome and other Chromium browsers drop blocked requests before they leave the browser, so websites in them don’t show up here. Apps, Firefox and its forks do.'));
      applyLocks();
    };

    const poll = async () => {
      clearTimeout(timer);
      if (!ctx.alive()) return;
      const reply = await api('feed');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'hot'));
        return;
      }
      paint(reply.data);
      clearTimeout(timer);
      if (reply.data.recording) timer = setTimeout(poll, document.hidden ? 5000 : 2000);
    };

    ctx.refresh = poll;
    ctx.leave(() => clearTimeout(timer));
    ctx.on('lists', () => { if (last) paint(last); });
    poll();
    return [box];
  }
};

export const family = {
  title: 'Family Mode',
  note: 'Safer results in every app on this device',
  parts: ['status'],
  build(ctx) {
    let level = S.status && S.status.familyYt === 'moderate' ? 'moderate' : 'strict';
    const main = switchRow({
      icon: '👨‍👩‍👧',
      title: 'Family Mode',
      desc: 'SafeSearch on Google, Bing and DuckDuckGo, YouTube Restricted Mode, and the Adult content, Gambling and Encrypted DNS bypass add-ons.',
      checked: !!(S.status && S.status.family),
      lock: 'busy',
      onchange: async () => {
        const st = S.status;
        if (!st.enabled || !isReady(st)) {
          toast('🔴 Turn blocking on first.', 'warm');
          return;
        }
        await startJob({ kind: 'family', list: st.list }, 'family', [st.family ? '0' : '1', level], 'Couldn’t change Family Mode');
      }
    });
    const picker = segments([['strict', '🔒 Strict'], ['moderate', '🙂 Moderate']], level, async (value, back) => {
      const before = level;
      level = value;
      if (!S.status || !S.status.family) return;
      if (locked()) {
        level = before;
        back();
        return;
      }
      const reply = await sync('family', ['1', value]);
      if (!reply.ok) {
        level = before;
        back();
      }
      settle(reply, reply.code === 'unchanged' ? null : UNDO);
    }, 'YouTube Restricted Mode');
    const paint = () => {
      const st = S.status;
      if (!st) return;
      main.control.setAttribute('aria-checked', st.family ? 'true' : 'false');
      if (st.family && !locked()) {
        level = st.familyYt === 'moderate' ? 'moderate' : 'strict';
        picker.set(level);
      }
    };
    ctx.on('status', paint);
    paint();
    return [
      card({ class: 'is-list' }, main),
      card({ title: '▶️ YouTube Restricted Mode', note: 'Strict hides most mature videos and comments. Moderate hides fewer.' }, picker),
      h('div', { class: 'stack is-single wide' },
        note('🔍 Search engines show only safe results, even inside apps, and public DNS-over-HTTPS services are blocked so browsers can’t get around it.'),
        note('🧩 Turning Family Mode off removes only the add-ons that Family Mode turned on.'),
        note('🔒 Anyone who can open your root manager can still turn it off.', 'warm'))
    ];
  }
};

export const profiles = {
  title: 'Profiles & Schedules',
  note: 'Switch between setups, by hand or by the clock',
  parts: ['lists'],
  build(ctx) {
    const box = h('div', { class: 'stack wide' }, loading('Loading…'));
    const picked = {};

    const run = async (command, args, reload) => {
      const reply = await api(command, args);
      toast(reply.message, reply.ok ? 'on' : 'hot');
      if (reload || reply.ok) {
        read();
        load('status');
      }
      return reply.ok;
    };

    const remove = async (p) => {
      const ok = await confirm({ icon: '🗑️', title: 'Delete ' + p.name + '?', body: [text('The profile and its schedules are removed. Your current lists stay as they are.')], ok: 'Delete', kind: 'hot' });
      if (ok) run('profile-del', [p.id], true);
    };

    const profileCard = (d) => {
      const list = d.profiles || [];
      const name = field({ type: 'text', maxlength: '24', placeholder: 'Work, Night or Kids' }, 'Save your current lists as');
      const save = button('💾 Save', { onclick: async () => {
        const value = name.input.value.trim();
        if (!value) {
          name.input.focus();
          return;
        }
        hold(save, true);
        await run('profile-save', [value]);
        hold(save, false);
      } });
      if (list.length >= (d.max || 8)) hold(save, true);
      name.input.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); save.click(); } });
      return card({ title: '⏰ Profiles', note: 'A profile is a main list with its add-ons.' },
        list.length ? h('div', { class: 'rows' }, list.map((p) => h('div', { class: 'row' },
          h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: p.name }), h('span', { class: 'row-desc', text: p.listName + (p.addons.length ? ' + ' + count(p.addons.length, 'add-on', 'add-ons') : '') })),
          button('Apply', { small: true, kind: 'primary', lock: 'on', aria: 'Apply ' + p.name, onclick: () => startJob({ kind: 'profile', list: p.list }, 'profile-apply', [p.id], 'Couldn’t apply the profile') }),
          iconButton('trash', 'Delete ' + p.name, () => remove(p), { plain: true })))) : empty('🌱 No profiles yet. Save your current lists as the first one.'),
        h('div', { class: 'inline-form' }, name, save));
    };

    const scheduleCard = (d) => {
      const list = d.schedules || [];
      const names = {};
      (d.profiles || []).forEach((p) => { names[p.id] = p.name; });
      const body = [list.length ? h('div', { class: 'rows' }, list.map((s) => h('div', { class: 'row' + (d.active === s.id ? ' is-active' : '') },
        h('span', { class: 'row-text' }, h('span', { class: 'row-line' }, h('span', { class: 'row-title', text: names[s.profile] || 'Deleted profile' }), d.active === s.id ? chip('Active now', 'on') : null), h('span', { class: 'row-desc', text: daysText(s.days) + ' · ' + hhmm(s.start) + '–' + hhmm(s.end) })),
        iconButton('trash', 'Delete this schedule', () => run('schedule-del', [s.id], true), { plain: true })))) : empty('🌱 No schedules yet.')];
      if ((d.profiles || []).length) {
        const days = h('div', { class: 'days', role: 'group', 'aria-label': 'Days' }, DAY_NAMES.map((n, i) => h('button', { type: 'button', text: n, 'aria-pressed': picked[i + 1] ? 'true' : 'false', onclick: (e) => {
          picked[i + 1] = !picked[i + 1];
          e.currentTarget.setAttribute('aria-pressed', picked[i + 1] ? 'true' : 'false');
        } })));
        const from = field({ type: 'time', value: '09:00' }, 'Starts');
        const to = field({ type: 'time', value: '18:00' }, 'Ends');
        const which = h('select', { class: 'input' }, d.profiles.map((p) => h('option', { value: p.id, text: p.name })));
        const line = hint('An end time earlier than the start runs overnight.');
        const add = button('➕ Add schedule', { kind: 'primary', onclick: async () => {
          const chosen = Object.keys(picked).filter((k) => picked[k]).sort().join('');
          if (!chosen || !from.input.value || !to.input.value || from.input.value === to.input.value) {
            line.set('✏️ Pick at least one day and two different times.', 'hot');
            return;
          }
          hold(add, true);
          const ok = await run('schedule-add', [chosen, from.input.value.replace(':', '') + '-' + to.input.value.replace(':', ''), which.value]);
          hold(add, false);
          if (ok) Object.keys(picked).forEach((k) => delete picked[k]);
        } });
        if (list.length >= (d.schedMax || 8)) hold(add, true);
        body.push(h('div', { class: 'form' }, days, h('div', { class: 'fields' }, from, to), h('label', { class: 'field' }, h('span', { class: 'field-label', text: 'Profile' }), which), line, add));
      }
      return card({ title: '🗓️ Schedules', note: 'StevenBlock switches to the profile when a schedule starts and back to your usual setup when it ends.' }, body);
    };

    const read = async () => {
      const reply = await api('profiles');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'hot'));
        return;
      }
      fill(box, profileCard(reply.data), scheduleCard(reply.data));
    };
    ctx.refresh = read;
    ctx.on('finished', read);
    read();
    return [box];
  }
};

export const history = {
  title: 'History & Undo',
  note: 'Your setup is saved before every change',
  parts: ['lists'],
  build(ctx) {
    const box = h('div', { class: 'stack is-single wide' }, loading('Loading…'));
    let last = null;
    const restore = async (item, latest) => {
      if (latest) {
        await undoLast();
        read();
        return;
      }
      const ok = await confirm({ icon: '🕘', title: 'Go back to this setup?', body: [text('Your lists, add-ons, fix packs, Family Mode and rules return to how they were before “' + (item.note || 'this change') + '”. Your current setup is saved to History first.')], ok: '↩️ Restore' });
      if (!ok || locked()) return;
      settle(await sync('history-restore', [item.id]));
      read();
    };
    const read = async () => {
      const reply = await api('history');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'hot'));
        return;
      }
      last = reply.data;
      paint();
    };
    const paint = () => {
      if (!last) return;
      const items = last.items || [];
      fill(box, items.length ? card({ class: 'is-list' }, items.map((item, i) => {
        const n = item.allow + item.block + item.temp;
        const setup = listName(item.list) + (item.addons ? ' + ' + count(item.addons, 'add-on', 'add-ons') : '') + ' · ' + count(n, 'rule', 'rules') + (item.family ? ' · 👨‍👩‍👧' : '');
        return h('div', { class: 'row is-top' }, h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: item.note || 'Change' }), h('span', { class: 'row-desc', text: 'Before: ' + setup }), h('span', { class: 'row-meta' }, h('span', { text: stamp(item.time) }))), button(i === 0 ? '↩️ Undo' : 'Restore', { small: true, kind: i === 0 ? 'primary' : '', lock: 'busy', onclick: () => restore(item, i === 0) }));
      })) : empty('🌱 Nothing here yet. Your history starts with your next change.'),
      note('🕘 StevenBlock keeps the last ' + (last.max || 30) + ' setups.'));
    };
    ctx.refresh = read;
    ctx.on('finished', read);
    ctx.on('lists', paint);
    read();
    return [box];
  }
};

export const backup = {
  title: 'Backup & Restore',
  note: 'Your whole setup as plain text',
  parts: ['lists', 'rules'],
  build() {
    const share = button('🔗 Share', { onclick: () => sendBackup('share', share) });
    const save = button('💾 Save to Downloads', { onclick: () => sendBackup('save', save) });
    return [
      card({ title: '📤 Back up', note: 'Main list, add-ons, fix packs, Family Mode, your own lists, profiles, schedules, rules and settings.' }, h('div', { class: 'button-row' }, button('📋 Show and copy', { kind: 'primary', onclick: showBackup }), share, save)),
      card({ title: '📥 Restore', note: 'Paste a backup from this or another device. You see what it contains before anything changes.' }, h('div', { class: 'button-row' }, button('Paste a backup', { kind: 'primary', lock: 'busy', onclick: restoreSheet })))
    ];
  }
};

const LOG_LEVELS = { ERROR: ['❌', 'hot'], WARN: ['⚠️', 'warm'], INFO: ['ℹ️', ''] };
const logView = { level: 'all' };

export const logs = {
  title: 'Logs',
  note: 'What StevenBlock did and when',
  parts: ['logs'],
  build(ctx) {
    const box = h('div', { class: 'logs', tabindex: '0', role: 'log', 'aria-label': 'Log entries' });
    let signature = '';
    const visible = () => (S.logs || []).filter((l) => logView.level === 'all' || l.l === 'ERROR' || (logView.level === 'warn' && l.l === 'WARN'));
    const paint = () => {
      if (!S.logs) {
        fill(box, loading('Loading…'));
        return;
      }
      const list = visible();
      const last = list[list.length - 1];
      const next = logView.level + '|' + list.length + '|' + (last ? last.t + last.m : '');
      if (next === signature) return;
      const stick = !signature || signature.split('|')[0] !== logView.level || box.scrollHeight - box.scrollTop - box.clientHeight < 48;
      signature = next;
      if (!list.length) {
        fill(box, empty({ all: '📭 No log entries yet.', warn: '✅ No warnings or errors.', error: '✅ No errors.' }[logView.level]));
        return;
      }
      fill(box, list.map((l) => {
        const kind = LOG_LEVELS[l.l] || LOG_LEVELS.INFO;
        return h('div', { class: 'log' + (kind[1] ? ' is-' + kind[1] : '') }, h('span', { class: 'log-icon', title: l.l, text: kind[0] }), h('span', { class: 'log-text', 'data-copy': l.m }, h('span', { text: l.m }), h('time', { text: logTime(l.t) })));
      }));
      if (stick) box.scrollTop = box.scrollHeight;
    };
    const tabs = segments([['all', 'All'], ['warn', '⚠️ Warnings'], ['error', '❌ Errors']], logView.level, (v) => { logView.level = v; paint(); }, 'Log level');
    const copyLogs = () => {
      const list = visible();
      if (!list.length) {
        toast('📭 There is nothing to copy.');
        return;
      }
      textSheet({ icon: '📜', title: 'Copy logs', text: list.map((l) => iso(l.t) + ' ' + l.l + ' ' + l.m).join('\n'), hint: count(list.length, 'log entry', 'log entries') + '.' });
    };
    const clearLogs = async () => {
      const ok = await confirm({ icon: '🧹', title: 'Clear all logs?', body: [text('This removes every log entry. It doesn’t change your lists, rules or hosts file.')], ok: 'Clear logs', kind: 'hot' });
      if (!ok) return;
      const reply = await api('logs-clear');
      toast(reply.message, reply.ok ? 'on' : 'hot');
      load('logs');
    };
    ctx.on('logs', paint);
    const timer = setInterval(() => { if (!document.hidden && !S.gate) load('logs'); }, 10000);
    ctx.leave(() => {
      clearInterval(timer);
      S.logs = null;
    });
    paint();
    return [card({ class: 'wide' }, tabs, box, h('div', { class: 'button-row' }, button('📋 Copy', { small: true, onclick: copyLogs }), button('🧹 Clear', { small: true, onclick: clearLogs })))];
  }
};

