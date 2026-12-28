import { h, fill, setText, focus } from '../lib/dom.js';
import { S, api, applyLocks } from '../lib/state.js';
import { button, card, chip, domainProps, empty, field, hint, iconButton, segments, skeleton } from '../lib/ui.js';
import { clock, extractDomain, leadOf, num, plural, stripLead } from '../lib/format.js';
import { addRule, exportRules, importRules, openLink, removeRule } from '../lib/actions.js';

const PAGE = 60;
const ruleView = { tab: 'allow' };

export const rules = {
  title: 'Rules',
  note: 'Always allow or always block a domain',
  parts: ['rules', 'status'],
  build(ctx) {
    let minutes = 0;
    let found = null;
    let filter = '';
    let limit = PAGE;

    const input = field(domainProps('example.com', 'Domain or keyword'));
    const check = iconButton('search', 'Check this domain', () => lookup());
    const line = hint('');
    const allow = button('✅ Allow', { kind: 'allow', lock: 'busy', onclick: () => save('allow') });
    const block = button('⛔ Block', { kind: 'block', lock: 'busy', onclick: () => save('block') });
    const lasting = segments([[0, 'Forever'], [15, '15 min'], [60, '1 hour'], [1440, '1 day']], 0, (v) => { minutes = v; }, 'How long the rule lasts');
    const answer = h('div', { class: 'answer', hidden: true, role: 'status' });
    const editor = card({ class: 'wide' }, h('div', { class: 'search' }, input, check), line, lasting, h('div', { class: 'button-pair' }, allow, block), answer);

    const preview = () => {
      const value = input.input.value;
      const r = value.trim() ? extractDomain(value, 'allow') : {};
      if (r.domain && r.wild) line.set('→ ' + r.domain + ' allows ' + r.domain.slice(2) + ' and every subdomain');
      else if (r.domain && r.domain !== value.trim().toLowerCase()) line.set('→ ' + r.domain);
      else line.set('');
    };

    const hide = () => {
      found = null;
      answer.hidden = true;
      fill(answer);
    };

    const save = async (type, domain, mins) => {
      const reply = await addRule(type, domain === undefined ? input.input.value : domain, mins === undefined ? minutes : mins);
      if (!reply.ok) {
        line.set(reply.message, 'hot');
        return false;
      }
      line.set('');
      if (domain === undefined) {
        input.input.value = '';
        hide();
      }
      ruleView.tab = type;
      tabs.set(type);
      paint();
      return true;
    };

    const act = (label, kind, fn) => button(label, {
      small: true,
      kind: kind,
      lock: 'busy',
      onclick: async () => {
        if (await fn()) lookup(found ? found.query : '');
      }
    });

    const show = (reply) => {
      const d = reply.data;
      found = d;
      const tones = { blocked: 'block', allowed: 'allow', clear: 'allow', protected: 'allow', family: 'allow' };
      answer.className = 'answer' + (d.type === 'domain' && tones[d.status] ? ' is-' + tones[d.status] : '');
      answer.hidden = false;
      const message = h('p', { class: 'answer-text', 'data-copy': d.domain || d.query || '' }, h('span', { 'aria-hidden': 'true', text: leadOf(reply.message) + ' ' }), stripLead(reply.message));
      if (d.type === 'keyword') {
        fill(answer, message, d.matchCount > 0 ? h('p', { class: 'hint', text: 'Tap a domain to check it.' + (d.matchCount > d.matches.length ? ' Showing the first ' + d.matches.length + '.' : '') }) : null,
          d.matchCount > 0 ? h('div', { class: 'chips' }, d.matches.map((m) => h('button', { class: 'chip is-link', type: 'button', 'data-copy': m, text: m, onclick: () => { input.input.value = m; lookup(m); } }))) : null);
        return;
      }
      const acts = [];
      if (d.status === 'blocked' && d.rule === 'block') acts.push(act('Remove my block rule', '', () => removeRule('block', d.domain)));
      else if (d.status === 'blocked') {
        acts.push(act('✅ Allow it', 'allow', () => save('allow', d.domain, 0)));
        acts.push(act('⏳ Allow for 15 min', '', () => save('allow', d.domain, 15)));
        if (d.report) acts.push(button('🚩 Report a mistake', { small: true, onclick: () => openLink('report', d.report, d.domain) }));
      }
      if (d.status === 'allowed' && d.ref) acts.push(act('Remove my allow rule', '', () => removeRule('allow', d.ref)));
      if (d.status === 'clear') acts.push(act('⛔ Block it', 'block', () => save('block', d.domain, 0)));
      if (d.subCount > 0 && d.status !== 'allowed' && d.status !== 'disabled') acts.push(act('✅ Allow all subdomains', 'allow', () => save('allow', '*.' + d.domain, 0)));
      fill(answer, message,
        d.applied === 'pending' ? h('p', { class: 'hint', text: '🟡 This reflects your saved setup. It becomes active after a reboot.' }) : null,
        d.subCount > 0 ? h('p', { class: 'hint', text: '🧩 ' + num(d.subCount) + ' blocked ' + plural(d.subCount, 'subdomain', 'subdomains') + ', such as ' + d.subs.slice(0, 3).join(', ') + '.' }) : null,
        acts.length ? h('div', { class: 'button-row' }, acts) : null);
    };

    const lookup = async (value) => {
      const query = String(value === undefined ? input.input.value : value).trim();
      if (!query) {
        line.set('✏️ Enter a domain or a keyword first.', 'hot');
        focus(input.input);
        hide();
        return;
      }
      check.disabled = true;
      check.classList.add('is-busy');
      const reply = await api('lookup', [query]);
      check.disabled = false;
      check.classList.remove('is-busy');
      if (!ctx.alive()) return;
      if (!reply.ok) {
        hide();
        line.set(reply.message, 'hot');
        return;
      }
      line.set('');
      show(reply);
    };

    input.input.addEventListener('input', () => {
      preview();
      if (found) hide();
    });
    input.input.addEventListener('keydown', (e) => {
      if (e.key !== 'Enter') return;
      e.preventDefault();
      input.input.blur();
      lookup();
    });

    const tabs = segments([['allow', 'Allowed'], ['block', 'Blocked']], ruleView.tab, (v) => {
      ruleView.tab = v;
      limit = PAGE;
      paint();
    }, 'Rule type');
    const search = field(domainProps('Filter your rules', 'Filter your rules'));
    search.input.addEventListener('input', () => {
      filter = search.input.value.trim().toLowerCase();
      limit = PAGE;
      paint();
    });
    const list = h('ul', { class: 'rows' });
    const more = button('', { small: true, onclick: () => { limit += 200; paint(); } });
    const footer = h('div', { class: 'button-row is-center' }, more);
    const tools = h('div', { class: 'button-row' }, button('📥 Import', { small: true, lock: 'busy', onclick: () => importRules(ruleView.tab) }), button('📤 Export', { small: true, onclick: exportRules }));

    const paint = () => {
      const type = ruleView.tab;
      const timed = {};
      S.rules.temp.filter((t) => t.type === type).forEach((t) => { timed[t.domain] = t.until; });
      const own = S.rules[type];
      const all = own.concat(Object.keys(timed).filter((d) => own.indexOf(d) < 0));
      const sizes = ['allow', 'block'].map((t) => S.rules[t].length + S.rules.temp.filter((x) => x.type === t && S.rules[t].indexOf(x.domain) < 0).length);
      setText(tabs.children[0], '✅ Allowed · ' + num(sizes[0]));
      setText(tabs.children[1], '⛔ Blocked · ' + num(sizes[1]));
      search.hidden = all.length <= 8 && !filter;
      const hits = (filter ? all.filter((d) => d.indexOf(filter) >= 0) : all).slice().reverse();
      footer.hidden = hits.length <= limit;
      setText(more.querySelector('.btn-text'), 'Show more · ' + num(hits.length - limit) + ' left');
      if (!S.rulesLoaded) fill(list, h('li', { class: 'row' }, skeleton('is-long')));
      else if (!all.length) fill(list, h('li', {}, empty(type === 'allow' ? '🌱 No allow rules yet. Add a domain above to always let it through.' : '🌱 No block rules yet. Add a domain above to always block it.')));
      else if (!hits.length) fill(list, h('li', {}, empty('🔎 No rule matches “' + filter + '”.')));
      else {
        fill(list, hits.slice(0, limit).map((d) => h('li', { class: 'row is-rule' },
          h('span', { class: 'row-domain', 'data-copy': d, text: d }),
          timed[d] ? chip('⏳ until ' + clock(timed[d]), 'warm') : null,
          iconButton('trash', 'Remove ' + d, () => removeRule(type, d), { plain: true, lock: 'busy' }))));
      }
      applyLocks();
    };
    ctx.on('rules', paint);
    paint();
    return [editor, card({ class: 'wide' }, tabs, search, list, footer, tools, h('p', { class: 'hint', text: 'Rules win over every list. An allow rule can start with *. to include every subdomain.' }))];
  }
};

