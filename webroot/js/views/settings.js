import { h, icon, store, setText } from '../lib/dom.js';
import { S, api } from '../lib/state.js';
import { button, card, linkRow, segments, setToggle, switchRow } from '../lib/ui.js';
import { AUTO_CHOICES, VERSION, size } from '../lib/format.js';
import { openLink, setOption } from '../lib/actions.js';

export function currentTheme() {
  const saved = store.get('sb-theme');
  return saved === 'light' || saved === 'auto' ? saved : 'dark';
}

export function applyTheme(choice) {
  const light = choice === 'light' || (choice === 'auto' && !!window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches);
  document.documentElement.setAttribute('data-theme', light ? 'light' : 'dark');
  const meta = document.querySelector('meta[name="theme-color"]');
  if (meta) meta.setAttribute('content', light ? '#eaf2f3' : '#061014');
}

export function pickTheme(choice) {
  store.set('sb-theme', choice);
  applyTheme(choice);
}

export const settings = {
  title: 'Settings',
  note: 'How StevenBlock works on this device',
  parts: ['status'],
  build(ctx) {
    const st = S.status || {};
    const option = (key, field, o) => {
      const row = switchRow(Object.assign({
        checked: !!st[field],
        lock: 'status',
        onchange: async (next, node) => {
          node.disabled = true;
          setToggle(node, next);
          const ok = await setOption(key, next ? 1 : 0);
          node.disabled = false;
          if (!ok) setToggle(node, !next);
        }
      }, o));
      row.sync = () => { if (S.status && !row.control.disabled) setToggle(row.control, !!S.status[field]); };
      return row;
    };
    const rows = [
      option('live', 'live', { icon: '⚡', title: 'Live apply', desc: 'Changes work right away, without a reboot. Turn it off to swap the file and reboot instead.' }),
      option('notify', 'notify', { icon: '🔔', title: 'Notifications', desc: 'When an automatic update, a pause, a trial or a schedule ends, and when something needs your attention.' }),
      option('wifionly', 'wifiOnly', { icon: '📶', title: 'Only on Wi-Fi', desc: 'Wait for Wi-Fi or another unmetered network.' }),
      option('charging', 'chargingOnly', { icon: '🔌', title: 'Only while charging', desc: 'Wait until the device is plugged in.' })
    ];
    const auto = segments(AUTO_CHOICES, st.autoupdate || 0, async (value, back) => { if (!await setOption('autoupdate', value)) back(); }, 'Auto-update');
    const usage = h('p', { class: 'hint', text: '📊 Checking this month’s data use…' });
    api('settings').then((reply) => { if (ctx.alive()) setText(usage, reply.ok ? '📊 Downloaded this month: ' + size(reply.data.usage) : ''); });
    const action = segments([['webui', '🌐 WebUI'], ['pause', '⏸️ Pause'], ['update', '🔄 Update']], st.action || 'webui', async (value, back) => { if (!await setOption('action', value)) back(); }, 'Action button');
    const actionCard = card({ title: '▶️ Action button', note: 'Your root manager already has a WebUI button, so the Action button can pause blocking for 15 minutes or update your lists instead.' }, action);
    const version = h('p', { class: 'about-version' });
    const paint = () => {
      const now = S.status;
      actionCard.hidden = !now || !now.actionModes;
      setText(version, ((now && now.version) || VERSION) + (now && now.manager ? ' · ' + now.manager + (now.managerVersion ? ' ' + now.managerVersion : '') : ''));
      if (!now) return;
      rows.forEach((row) => row.sync());
      auto.set(now.autoupdate || 0);
      action.set(now.action || 'webui');
    };
    ctx.on('status', paint);
    paint();
    const link = (iconText, title, desc, id) => linkRow({ icon: iconText, title: title, desc: desc, onclick: () => openLink(id) });
    return [
      card({ title: 'Blocking' }, h('div', { class: 'rows' }, rows[0], rows[1])),
      card({ title: '🔄 Auto-update', note: 'Check your lists on a schedule and download only what changed.' }, auto, h('div', { class: 'rows' }, rows[2], rows[3]), usage),
      actionCard,
      card({ title: '🎨 Appearance' }, segments([['dark', '🌙 Dark'], ['light', '☀️ Light'], ['auto', '📱 System']], currentTheme(), pickTheme, 'Theme')),
      card({ title: 'Your setup' }, h('div', { class: 'rows' }, linkRow({ icon: '💾', title: 'Backup & Restore', desc: 'Move your whole setup as text', onclick: () => ctx.go('tools/backup') }), linkRow({ icon: '📜', title: 'Logs', desc: 'What StevenBlock did and when', onclick: () => ctx.go('tools/logs') }))),
      card({ class: 'about' },
        h('div', { class: 'about-top' }, h('span', { class: 'mark' }, icon('shield')), h('div', {}, h('p', { class: 'about-name', text: 'StevenBlock' }), version)),
        h('div', { class: 'rows' }, link('⭐', 'GitHub', 'Source code, releases and issues', 'repo'), link('💬', 'Telegram', 'News and help', 'telegram')),
        h('p', { class: 'hint', text: '💚 Built on the work of' }),
        h('div', { class: 'button-row' }, [['StevenBlack', 'stevenblack'], ['hBlock', 'hblock'], ['HaGeZi', 'hagezi'], ['Geist font', 'geist']].map((x) => button(x[0], { small: true, onclick: () => openLink(x[1]) }))),
        h('p', { class: 'hint', text: '🔒 Everything stays on this device. No telemetry, no accounts.' }))
    ];
  }
};
