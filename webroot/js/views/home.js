import { h, fill, icon, setText } from '../lib/dom.js';
import { S, api, lock, isPaused, isReady, isStale, staleDays, stateOf, appliedText, emit } from '../lib/state.js';
import { button, card, chip, emoji, linkRow, setLabel, skeleton, strength, checks, loading, note, toast } from '../lib/ui.js';
import { LEVEL_STEP, ago, clock, count, num, plural, size } from '../lib/format.js';
import { power, runUpdate, pauseSheet, resume, rebootFlow, resolveConflicts, trial, runAdvice, statusRows, showReport, repair } from '../lib/actions.js';

function banner(st) {
  let b = null;
  if (st.reboot) b = ['🔁', 'Reboot to apply your changes', 'Your current protection keeps working until then.', 'Reboot now', rebootFlow, 'warm', 'status'];
  else if (!isReady(st) && !S.job) {
    b = st.setup === 'failed'
      ? ['❌', 'The first download failed', 'StevenBlock keeps retrying while your device is on. You can also start it yourself.', 'Download now', runUpdate, 'hot', 'on']
      : ['⏳', 'Your first list isn’t downloaded yet', 'StevenBlock downloads it as soon as your device is online.', 'Download now', runUpdate, 'warm', 'on'];
  } else if (isPaused(st)) b = ['⏸️', 'Blocking is paused', 'It turns back on by itself at ' + clock(st.paused) + '.', 'Resume now', resume, 'warm', 'busy'];
  else if (st.enabled && isReady(st) && st.applied === 'overridden') {
    const mods = st.conflictModules || [];
    b = ['⚠️', 'Another module overrides the hosts file', mods.length ? mods.map((m) => m.name).join(', ') + ' ' + plural(mods.length, 'replaces', 'replace') + ' the same file, so nothing is blocked.' : 'Nothing is blocked until StevenBlock can use the file again.', mods.length ? 'Fix it' : 'Reboot now', mods.length ? resolveConflicts : rebootFlow, 'warm', mods.length ? 'busy' : 'status'];
  } else if (st.enabled && isReady(st) && st.applied === 'inactive') b = ['🔴', 'Android isn’t using the hosts file yet', st.mount === 'failed' ? 'Mounting it at startup failed. 📜 Logs show the reason.' : 'StevenBlock mounts it automatically at startup.', 'Reboot now', rebootFlow, 'hot', 'status'];
  if (!b) return null;
  return h('section', { class: 'banner is-' + b[5] }, emoji(b[0]), h('div', { class: 'banner-text' }, h('h2', { text: b[1] }), h('p', { text: b[2] })), button(b[3], { small: true, kind: 'primary', onclick: b[4], lock: b[6] }));
}

function noticeCard(o) {
  return h('section', { class: 'notice' + (o.tone ? ' is-' + o.tone : '') }, emoji(o.icon), h('div', { class: 'notice-main' }, o.title ? h('h2', { text: o.title }) : null, h('p', { text: o.text }), h('div', { class: 'button-row' }, o.actions)));
}

function notices(st, ctx) {
  const out = [];
  const manager = st.manager || 'KernelSU';
  if (st.ksu && !st.ksuNote) {
    out.push(noticeCard({
      tone: 'warm',
      icon: '⚠️',
      title: 'Make sure to disable Umount for Chrome.',
      text: manager + ' unmounts module files for apps by default, so Chrome can’t see StevenBlock’s hosts file and keeps showing ads. Open the ' + manager + ' app → Superuser → Chrome and turn off Umount modules. Do the same for every browser you use.',
      actions: [
        button('🛡️ Check my browsers', { small: true, onclick: () => ctx.go('tools/protection') }),
        button('👍 Got it', {
          small: true,
          kind: 'primary',
          onclick: async () => {
            const reply = await api('set', ['ksunote', '1']);
            if (reply.ok) S.status.ksuNote = true;
            else toast(reply.message, 'hot');
            emit('status');
          }
        })
      ]
    }));
  }
  if (st.trial) {
    out.push(noticeCard({
      icon: '🧪',
      title: 'Trying ' + st.trial.name,
      text: 'StevenBlock switches back to ' + st.trial.prevName + ' at ' + clock(st.trial.until) + ' unless you keep it.',
      actions: [button('Switch back', { small: true, lock: 'busy', onclick: () => trial('revert') }), button('📌 Keep it', { small: true, kind: 'primary', lock: 'busy', onclick: () => trial('keep') })]
    }));
  }
  if (st.recording) {
    out.push(noticeCard({ icon: '🎬', title: 'The Block Recorder is running', text: 'It stops by itself at ' + clock(st.recording.until) + '.', actions: [button('Open recorder', { small: true, kind: 'primary', onclick: () => ctx.go('tools/recorder') })] }));
  }
  if (st.profile) {
    out.push(noticeCard({ icon: '⏰', title: st.profile + ' is active', text: 'A schedule switched to this profile. Your usual setup comes back when it ends.', actions: [button('Schedules', { small: true, onclick: () => ctx.go('tools/profiles') })] }));
  }
  S.advice.forEach((a) => {
    out.push(noticeCard({
      tone: a.level === 'warn' ? 'warm' : '',
      icon: a.icon || '💡',
      text: a.text,
      actions: [
        button('Hide', {
          small: true,
          aria: 'Hide this suggestion',
          onclick: () => {
            S.advice = S.advice.filter((x) => x.id !== a.id);
            emit('advice');
            api('advice-dismiss', [a.id]);
          }
        }),
        a.cmd ? button(a.label, { small: true, kind: 'primary', lock: a.cmd === 'ui' ? null : 'busy', onclick: () => runAdvice(a, ctx.go) }) : null
      ]
    }));
  });
  return out;
}

const PARTS = [['Main list', 1], ['Add-ons', 2], ['Your rules', 3]];

function mix(st) {
  const main = Number(st.stats && st.stats.base) || 0;
  const addons = (st.addons || []).reduce((sum, a) => sum + (Number(a.added) || 0), 0);
  return [main, addons, Number(st.stats && st.stats.blocked) || 0];
}

function buildHero(ctx) {
  const state = h('span', { class: 'state' });
  const total = h('p', { class: 'hero-count' }, skeleton('is-number'));
  const label = h('p', { class: 'hero-label' }, skeleton('is-line'));
  const switcher = h('button', { class: 'power', type: 'button', 'aria-label': 'Turn blocking on or off', onclick: power }, icon('power'));
  lock(switcher, 'busy');
  const segmentNodes = PARTS.map((p) => h('span', { class: 'mix-part is-' + p[1] }));
  const values = PARTS.map(() => h('span', { class: 'mix-value' }));
  const legend = h('ul', { class: 'mix-legend' }, PARTS.map((p, i) => h('li', {}, h('i', { class: 'dot is-' + p[1] }), h('span', { text: p[0] }), values[i])));
  const chart = h('div', { class: 'mix', hidden: true }, h('div', { class: 'mix-bar', role: 'img' }, segmentNodes), legend);
  const listLine = h('button', { class: 'hero-list', type: 'button', onclick: () => ctx.go('lists') });
  const node = h('section', { class: 'hero wide' }, h('div', { class: 'hero-top' }, h('div', { class: 'hero-main' }, state, total, label), switcher), chart, listLine);

  const update = () => {
    const st = S.status;
    const info = stateOf(st);
    state.className = 'state is-' + info.tone;
    fill(state, h('i', { class: 'state-dot', 'aria-hidden': 'true' }), info.text);
    if (!st) return;
    node.className = 'hero wide is-' + info.tone;
    switcher.className = 'power' + (st.enabled && info.tone !== 'hot' ? ' is-on' : '');
    switcher.setAttribute('aria-label', isPaused(st) ? 'Resume blocking' : (st.enabled ? 'Turn blocking off' : 'Turn blocking on'));
    switcher.setAttribute('aria-pressed', st.enabled ? 'true' : 'false');
    let big = num(st.domains);
    let small = 'domains blocked system-wide';
    if (!isReady(st)) {
      big = '—';
      small = st.setup === 'failed' ? 'The first download failed' : 'Waiting for the first download';
    } else if (isPaused(st)) {
      big = 'Paused';
      small = 'Blocking turns back on at ' + clock(st.paused);
    } else if (!st.enabled) {
      big = 'Off';
      small = st.reboot ? 'Blocking turns off after the reboot' : 'Nothing is blocked right now';
    } else if (st.reboot) small = 'domains ready, reboot to apply';
    else if (st.applied === 'overridden') small = 'domains ready, but overridden';
    else if (st.applied === 'inactive') small = 'domains ready, reboot to activate';
    setText(total, big);
    setText(label, small);
    total.classList.toggle('is-muted', !st.enabled || !isReady(st));
    const parts = mix(st);
    const sum = parts[0] + parts[1] + parts[2];
    chart.hidden = !st.enabled || !isReady(st) || !sum;
    if (!chart.hidden) {
      parts.forEach((value, i) => {
        segmentNodes[i].hidden = !value;
        segmentNodes[i].style.flexGrow = String(Math.max(value / sum, 0.012));
        segmentNodes[i].title = PARTS[i][0] + ': ' + count(value, 'domain', 'domains');
        setText(values[i], num(value));
      });
      segmentNodes[0].parentNode.setAttribute('aria-label', PARTS.map((p, i) => p[0] + ' ' + num(parts[i])).join(', '));
    }
    fill(listLine, h('span', { class: 'hero-list-name', text: '📋 ' + st.listName }), strength(st.level, LEVEL_STEP[st.level] || 1, st.levelText), icon('next', 'row-next'));
  };
  return { node: node, update: update };
}

function tile(iconText, title, onclick) {
  const value = h('span', { class: 'stat-value' }, skeleton('is-line'));
  const desc = h('span', { class: 'stat-desc' });
  const node = h('button', { class: 'stat', type: 'button', onclick: onclick }, h('span', { class: 'stat-head' }, h('span', { 'aria-hidden': 'true', text: iconText }), h('span', { text: title })), value, desc);
  return { node: node, set: (a, b, tone) => { setText(value, a); setText(desc, b); node.className = 'stat' + (tone ? ' is-' + tone : ''); } };
}

function headline(st) {
  if (isPaused(st)) return ['Taking a break', 'Nothing is blocked until ' + clock(st.paused)];
  if (!st.enabled) return ['Not protected', st.reboot ? 'Blocking stops after the reboot' : 'Ads and trackers get through right now'];
  if (st.setup === 'pending') return ['Getting ready', 'Your first list is on its way'];
  if (st.setup === 'failed') return ['Not protected', 'Nothing is blocked until a list is downloaded'];
  if (st.reboot) return ['Almost there', 'One reboot and your changes are live'];
  if (st.applied === 'overridden') return ['Not protected', 'Another module gets in the way'];
  if (st.applied === 'inactive') return ['Not protected', 'Android doesn’t use the hosts file yet'];
  return ['You’re protected', 'Ads and trackers are blocked in every app'];
}

const CHECKED = { 0: 'Auto-update is off', 1: 'Checked daily', 3: 'Checked every 3 days', 7: 'Checked weekly' };

export const home = {
  title: 'StevenBlock',
  note: 'Connecting to the engine…',
  parts: ['status', 'rules', 'advice'],
  build(ctx) {
    const top = h('div', { class: 'wide slot' });
    const hero = buildHero(ctx);
    const update = button('Update lists', { icon: 'refresh', kind: 'primary', lock: 'on', onclick: runUpdate });
    const pause = button('Pause', { icon: 'pause', lock: 'busy', onclick: () => (isPaused(S.status) ? resume() : pauseSheet()) });
    const actions = h('div', { class: 'button-pair wide' }, update, pause);
    const fresh = tile('🕒', 'Last update', () => ctx.go('settings'));
    const rules = tile('🧩', 'Your rules', () => ctx.go('rules'));
    const addons = tile('➕', 'Add-ons', () => ctx.go('lists', 'addons'));
    const file = tile('🧾', 'Hosts file', () => ctx.go('home/status'));
    const tiles = h('div', { class: 'stats wide' }, fresh.node, addons.node, rules.node, file.node);
    const tips = h('div', { class: 'wide slot' });
    const extras = h('div', { class: 'chips' });
    const summary = card({ title: 'Right now', class: 'wide' }, extras, h('div', { class: 'rows' }, linkRow({ icon: '📊', title: 'All details', desc: 'Protection, lists, automation and device', onclick: () => ctx.go('home/status') }), linkRow({ icon: '🩺', title: 'Health check', desc: 'Test the hosts file, the mount and your connection', onclick: () => ctx.go('tools/health') })));

    const paint = () => {
      const st = S.status;
      hero.update();
      if (!st) return;
      ctx.title.apply(null, headline(st));
      fill(top, banner(st));
      fill(tips, notices(st, ctx));
      const paused = isPaused(st);
      setLabel(update, isReady(st) ? 'Update lists' : 'Download now');
      setLabel(pause, paused ? 'Resume' : 'Pause');
      const canPause = paused || (st.enabled && st.live && isReady(st) && st.applied === 'applied');
      pause.hidden = !canPause;
      fresh.set(isReady(st) ? ago(st.updated) : 'Not yet', isStale(st) ? staleDays(st) + ' days old' : CHECKED[st.autoupdate] || CHECKED[0], isStale(st) ? 'warm' : '');
      rules.set(num(st.allow + st.block + (Number(st.temp) || 0)), num(st.allow) + ' allow · ' + num(st.block) + ' block' + (st.temp ? ' · ' + num(st.temp) + ' timed' : ''));
      const list = st.addons || [];
      const added = list.reduce((sum, a) => sum + (Number(a.added) || 0), 0);
      addons.set(num(list.length) + ' on', list.length ? num(added) + ' extra domains' : 'Block more kinds of sites');
      file.set(size(st.hostsSize), appliedText(st.applied)[0].replace(/ — .*/, ''));
      fill(extras,
        chip(st.live ? '⚡ Live apply' : '🔁 Applies on reboot'),
        st.guard ? chip('🔏 Private DNS protected') : null,
        st.family ? chip('👨‍👩‍👧 Family Mode', 'on') : null,
        (st.packs || []).length ? chip('🩹 ' + count(st.packs.length, 'fix pack', 'fix packs')) : null,
        st.temp ? chip('⏳ ' + count(st.temp, 'timed rule', 'timed rules')) : null,
        chip('🧰 ' + (st.manager || 'Root manager')),
        st.adaway ? chip('⚠️ AdAway is installed', 'warm') : null);
    };
    ctx.on('status', paint);
    ctx.on('advice', paint);
    ctx.on('finished', paint);
    paint();
    return [top, hero.node, actions, tips, tiles, summary];
  }
};

export const status = {
  title: 'Details',
  note: 'What StevenBlock is doing on this device',
  parts: ['status', 'lists'],
  build(ctx) {
    const box = h('div', { class: 'stack wide' });
    const paint = () => {
      const st = S.status;
      if (!st) return;
      const mods = st.conflictModules || [];
      fill(box,
        mods.length ? noticeCard({ tone: 'warm', icon: '⚠️', text: 'These modules also replace /system/etc/hosts: ' + mods.map((m) => m.name).join(', ') + '. Turn them off so StevenBlock can work.', actions: [button('Turn ' + plural(mods.length, 'it', 'them') + ' off', { small: true, kind: 'primary', lock: 'busy', onclick: resolveConflicts })] }) : null,
        st.adaway ? note('⚠️ AdAway is installed. Don’t use its root or systemless mode together with StevenBlock.', 'warm') : null,
        st.applied === 'applied' && st.mount === 'self' ? note('🔗 Your root manager didn’t mount the hosts file, so StevenBlock mounted it directly. Blocking works normally.') : null,
        statusRows(st).map((group) => card({ title: group[0] }, h('dl', { class: 'pairs' }, group[1].map((row) => h('div', { class: 'pair' }, h('dt', { text: row[0] }), h('dd', { text: row[1] })))))));
    };
    ctx.on('status', paint);
    ctx.on('lists', paint);
    paint();
    return [box];
  }
};

export const health = {
  title: 'Health check',
  note: 'The hosts file, the mount, your lists and the network',
  build(ctx) {
    const box = h('div', { class: 'stack is-single wide' });
    const run = async () => {
      fill(box, loading('Checking the hosts file, the mount, your lists and the network…'));
      const reply = await api('diag');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        fill(box, note(reply.message, 'hot'));
        return;
      }
      const report = button('📋 Report', { onclick: () => showReport(report) });
      fill(box, checks(reply.data, plural), h('div', { class: 'button-pair' }, report, button('🛠️ Repair', { lock: 'busy', onclick: repair })), note('🛠️ Repair rebuilds the hosts file from your cached lists and rules. Nothing is downloaded.'));
    };
    ctx.refresh = run;
    ctx.on('finished', run);
    run();
    return [box];
  }
};

