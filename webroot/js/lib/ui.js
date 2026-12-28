import { h, fill, icon, focus, svg } from './dom.js';
import { applyLocks, lock } from './state.js';

export function button(label, options) {
  const o = options || {};
  const node = h('button', { class: 'btn' + (o.kind ? ' is-' + o.kind : '') + (o.small ? ' is-small' : ''), type: 'button', id: o.id || null, 'aria-label': o.aria || null, onclick: o.onclick },
    o.icon ? icon(o.icon) : null, h('span', { class: 'btn-text', text: label }));
  if (o.lock) lock(node, o.lock);
  if (o.disabled) {
    node.setAttribute('data-stop', '');
    node.disabled = true;
  }
  return node;
}

export function setLabel(node, text) {
  const label = node.querySelector('.btn-text');
  if (label && label.textContent !== text) label.textContent = text;
}

export function iconButton(name, label, onclick, options) {
  const o = options || {};
  const node = h('button', { class: 'round' + (o.plain ? ' is-plain' : ''), type: 'button', 'aria-label': label, title: label, onclick: onclick }, icon(name));
  if (o.lock) lock(node, o.lock);
  return node;
}

export function card(options) {
  const o = options || {};
  const node = h('section', { class: 'card' + (o.class ? ' ' + o.class : ''), id: o.id || null });
  if (o.title) node.appendChild(h('div', { class: 'card-head' }, h('div', { class: 'card-titles' }, h('h2', { class: 'card-title', text: o.title }), o.note ? h('p', { class: 'card-note', text: o.note }) : null), o.side || null));
  for (let i = 1; i < arguments.length; i++) {
    const child = arguments[i];
    if (Array.isArray(child)) child.forEach((x) => { if (x) node.appendChild(x); });
    else if (child) node.appendChild(child);
  }
  return node;
}

export function emoji(text) {
  return h('span', { class: 'tile-icon', 'aria-hidden': 'true', text: text });
}

export function chip(text, tone) {
  return h('span', { class: 'chip' + (tone ? ' is-' + tone : ''), text: text });
}

export function note(text, tone) {
  return h('p', { class: 'note' + (tone ? ' is-' + tone : ''), text: text });
}

export function text(value, cls) {
  return h('p', { class: cls || 'body', text: value });
}

export function empty(value) {
  return h('p', { class: 'empty', text: value });
}

export function skeleton(cls) {
  return h('span', { class: 'skeleton ' + (cls || ''), 'aria-hidden': 'true' });
}

export function linkRow(o) {
  const node = h('button', { class: 'row is-link', type: 'button', onclick: o.onclick },
    o.icon ? emoji(o.icon) : null,
    h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: o.title }), o.desc ? h('span', { class: 'row-desc', text: o.desc }) : null),
    o.value !== undefined ? h('span', { class: 'row-value', text: o.value }) : null,
    icon('next', 'row-next'));
  if (o.lock) lock(node, o.lock);
  return node;
}

export function toggle(label, checked, onchange, lockName) {
  const node = h('button', { class: 'switch', type: 'button', role: 'switch', 'aria-checked': checked ? 'true' : 'false', 'aria-label': label });
  node.addEventListener('click', () => onchange(node.getAttribute('aria-checked') !== 'true', node));
  if (lockName) lock(node, lockName);
  return node;
}

export function setToggle(node, checked) {
  node.setAttribute('aria-checked', checked ? 'true' : 'false');
}

export function switchRow(o) {
  const control = toggle(o.title, o.checked, o.onchange, o.lock);
  const node = h('div', { class: 'row' + (o.sub ? ' is-sub' : '') },
    o.icon ? emoji(o.icon) : null,
    h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: o.title }), h('span', { class: 'row-desc', text: o.desc })),
    control);
  node.control = control;
  return node;
}

export function segments(items, current, onpick, label) {
  const node = h('div', { class: 'segments', role: 'radiogroup', 'aria-label': label });
  const paint = (value) => {
    Array.from(node.children).forEach((b) => {
      const active = b.getAttribute('data-value') === String(value);
      b.setAttribute('aria-checked', active ? 'true' : 'false');
      b.tabIndex = active ? 0 : -1;
    });
  };
  items.forEach((item) => {
    node.appendChild(h('button', {
      type: 'button',
      role: 'radio',
      'data-value': String(item[0]),
      text: item[1],
      onclick: () => {
        const before = node.value;
        if (before === item[0]) return;
        node.value = item[0];
        paint(item[0]);
        onpick(item[0], () => {
          node.value = before;
          paint(before);
        });
      }
    }));
  });
  node.addEventListener('keydown', (e) => {
    const step = e.key === 'ArrowRight' || e.key === 'ArrowDown' ? 1 : (e.key === 'ArrowLeft' || e.key === 'ArrowUp' ? -1 : 0);
    if (!step) return;
    e.preventDefault();
    const all = Array.from(node.children);
    const next = all[(all.indexOf(document.activeElement) + step + all.length) % all.length];
    focus(next);
    next.click();
  });
  node.value = current;
  node.set = (value) => {
    node.value = value;
    paint(value);
  };
  paint(current);
  return node;
}

export function field(props, label) {
  const input = h('input', Object.assign({ class: 'input', autocomplete: 'off' }, props));
  const node = h('label', { class: 'field' }, label ? h('span', { class: 'field-label', text: label }) : null, input);
  node.input = input;
  return node;
}

export function domainProps(placeholder, label) {
  return { type: 'text', inputmode: 'url', autocapitalize: 'off', autocorrect: 'off', spellcheck: 'false', enterkeyhint: 'search', maxlength: '300', placeholder: placeholder, 'aria-label': label };
}

export function area(props) {
  return h('textarea', Object.assign({ class: 'area', spellcheck: 'false', autocapitalize: 'off', autocorrect: 'off', autocomplete: 'off' }, props));
}

export function hint(value) {
  const node = h('p', { class: 'hint', text: value });
  node.set = (message, tone) => {
    node.textContent = message;
    node.className = 'hint' + (tone ? ' is-' + tone : '');
  };
  return node;
}

export function facts(items) {
  return h('dl', { class: 'facts' }, items.map((item) => h('div', { class: 'fact' }, h('dt', { text: item[0] }), h('dd', { text: item[1] }))));
}

export function strength(level, step, label) {
  return h('span', { class: 'strength is-' + level, title: label }, [1, 2, 3, 4, 5].map((i) => h('i', { class: i <= step ? 'on' : null })), h('span', { text: label }));
}

const SUM = { ok: '✅', warn: '⚠️', err: '❌', info: 'ℹ️' };

export function checkIcon(level) {
  return SUM[level] || SUM.info;
}

export function checks(data, plural) {
  const sum = data.summary || { ok: 0, warn: 0, err: 0 };
  let tone = 'on';
  let line = '✅ Everything looks healthy';
  if (sum.err) {
    tone = 'hot';
    line = '❌ ' + sum.err + ' ' + plural(sum.err, 'problem needs', 'problems need') + ' attention';
  } else if (sum.warn) {
    tone = 'warm';
    line = '⚠️ ' + sum.warn + ' ' + plural(sum.warn, 'thing is', 'things are') + ' worth a look';
  }
  return [
    h('div', { class: 'verdict is-' + tone }, h('strong', { text: line }), h('span', { text: sum.ok + ' ' + plural(sum.ok, 'check', 'checks') + ' passed' })),
    card({ class: 'is-list' }, (data.checks || []).map((c) => h('div', { class: 'row is-top' }, emoji(checkIcon(c.level)), h('span', { class: 'row-text' }, h('span', { class: 'row-title', text: c.title }), h('span', { class: 'row-desc', text: c.detail })))))
  ];
}

export function spinner() {
  return svg('svg', { class: 'spinner', viewBox: '0 0 24 24', 'aria-hidden': 'true' }, [svg('circle', { cx: 12, cy: 12, r: 9 }), svg('path', { d: 'M12 3a9 9 0 0 1 9 9' })]);
}

export function loading(value) {
  return h('div', { class: 'loading', role: 'status' }, spinner(), h('p', { text: value }));
}

export function toast(message, tone, action) {
  if (!message) return;
  const box = document.getElementById('toasts');
  const node = h('div', { class: 'toast' + (tone ? ' is-' + tone : '') }, h('span', { class: 'toast-text', text: message }));
  let timer = 0;
  const drop = () => {
    clearTimeout(timer);
    if (!node.parentNode || node.classList.contains('is-out')) return;
    node.classList.add('is-out');
    setTimeout(() => node.remove(), 240);
  };
  if (action) node.appendChild(h('button', { class: 'toast-action', type: 'button', text: action.label, onclick: () => { drop(); action.run(); } }));
  node.addEventListener('click', drop);
  while (box.firstChild) box.removeChild(box.firstChild);
  box.appendChild(node);
  timer = setTimeout(drop, action ? 7000 : (tone === 'hot' ? 6000 : 4000));
}

export const Sheet = (() => {
  const root = h('div', { class: 'layer', hidden: true });
  const scrim = h('div', { class: 'scrim' });
  const badge = h('div', { class: 'sheet-icon', 'aria-hidden': 'true' });
  const title = h('h2', { class: 'sheet-title', id: 'sheet-title' });
  const body = h('div', { class: 'sheet-body' });
  const actions = h('div', { class: 'sheet-actions' });
  const panel = h('div', { class: 'sheet', role: 'dialog', 'aria-modal': 'true', 'aria-labelledby': 'sheet-title', tabindex: '-1' }, h('div', { class: 'sheet-scroll' }, h('div', { class: 'sheet-head' }, badge, title), body), actions);
  root.appendChild(scrim);
  root.appendChild(panel);
  document.body.appendChild(root);

  let open = false;
  let view = '';
  let fixed = false;
  let ondismiss = null;
  let onreplace = null;
  let previous = null;
  let timer = 0;
  let guard = false;
  let skip = false;

  function release() {
    if (guard && !open) {
      guard = false;
      skip = true;
      window.history.back();
    }
  }

  function show(o) {
    clearTimeout(timer);
    const replaced = onreplace;
    onreplace = null;
    if (open && replaced) replaced();
    fill(badge, o.icon || '');
    badge.hidden = !o.icon;
    title.textContent = o.title || '';
    fill(body, o.body || []);
    fill(actions, (o.actions || []).map((a) => button(a.label, { kind: a.kind, id: a.id, icon: a.icon, disabled: a.disabled, onclick: a.run || close })));
    actions.hidden = !(o.actions && o.actions.length);
    fixed = !!o.fixed;
    ondismiss = o.ondismiss || null;
    onreplace = o.onreplace || null;
    view = o.view || '';
    panel.firstChild.scrollTop = 0;
    applyLocks();
    if (open) return;
    open = true;
    previous = document.activeElement;
    root.hidden = false;
    void root.offsetWidth;
    root.classList.add('is-open');
    document.documentElement.classList.add('has-sheet');
    if (!guard) {
      guard = true;
      window.history.pushState(Object.assign({}, window.history.state, { guard: true }), '');
    }
    focus(panel);
  }

  function close() {
    if (!open) return;
    open = false;
    view = '';
    ondismiss = null;
    onreplace = null;
    root.classList.remove('is-open');
    document.documentElement.classList.remove('has-sheet');
    timer = setTimeout(() => {
      root.hidden = true;
      fill(body);
      release();
    }, 240);
    focus(previous);
  }

  function dismiss() {
    if (!open || fixed) return false;
    const fn = ondismiss;
    close();
    if (fn) fn();
    return true;
  }

  function popped() {
    if (skip) {
      skip = false;
      return true;
    }
    if (!guard) return false;
    guard = false;
    if (open && !dismiss()) {
      guard = true;
      window.history.pushState(Object.assign({}, window.history.state, { guard: true }), '');
    }
    return true;
  }

  function claim() {
    if (!guard) return false;
    guard = false;
    return true;
  }

  scrim.addEventListener('click', dismiss);
  document.addEventListener('keydown', (e) => {
    if (!open) return;
    if (e.key === 'Escape') {
      e.preventDefault();
      dismiss();
      return;
    }
    if (e.key !== 'Tab') return;
    const nodes = Array.from(panel.querySelectorAll('button, input, textarea, select')).filter((n) => !n.disabled && n.tabIndex >= 0 && n.offsetParent);
    const active = document.activeElement;
    if (!nodes.length) {
      e.preventDefault();
      return;
    }
    if (e.shiftKey && (active === nodes[0] || !panel.contains(active) || active === panel)) {
      e.preventDefault();
      nodes[nodes.length - 1].focus();
    } else if (!e.shiftKey && (active === nodes[nodes.length - 1] || !panel.contains(active))) {
      e.preventDefault();
      nodes[0].focus();
    }
  });

  return { show: show, close: close, popped: popped, claim: claim, isOpen: () => open, view: () => (open ? view : '') };
})();

export function confirm(o) {
  return new Promise((resolve) => {
    let done = false;
    const finish = (value) => {
      if (done) return;
      done = true;
      Sheet.close();
      resolve(value);
    };
    Sheet.show({
      icon: o.icon,
      title: o.title,
      body: o.body,
      view: 'confirm',
      ondismiss: () => finish(false),
      onreplace: () => {
        done = true;
        resolve(false);
      },
      actions: [
        { label: o.cancel || 'Not now', run: () => finish(false) },
        { label: o.ok, kind: o.kind || 'primary', icon: o.okIcon, run: () => finish(true) }
      ]
    });
  });
}

function legacyCopy(value) {
  const node = h('textarea', { class: 'offscreen', readonly: true, 'aria-hidden': 'true' });
  node.value = value;
  document.body.appendChild(node);
  let ok = false;
  try {
    node.focus();
    node.select();
    node.setSelectionRange(0, value.length);
    ok = document.execCommand('copy');
  } catch (e) {
    ok = false;
  }
  node.remove();
  return ok;
}

export async function copy(value) {
  if (navigator.clipboard && window.isSecureContext) {
    try {
      await navigator.clipboard.writeText(value);
      return true;
    } catch (e) {
      return legacyCopy(value);
    }
  }
  return legacyCopy(value);
}

export function textSheet(o) {
  const box = area({ readonly: true, 'aria-label': o.title });
  box.value = o.text;
  const line = hint(o.hint || '');
  Sheet.show({
    icon: o.icon,
    title: o.title,
    body: [box, line],
    view: 'text',
    actions: [
      { label: 'Done', run: Sheet.close },
      {
        label: '📋 Copy',
        kind: 'primary',
        run: async () => {
          if (await copy(o.text)) {
            line.set('✅ Copied to the clipboard.', 'on');
            return;
          }
          box.focus();
          box.select();
          line.set('✏️ Copying isn’t available here. The text is selected, so you can copy it by hand.');
        }
      }
    ]
  });
}
