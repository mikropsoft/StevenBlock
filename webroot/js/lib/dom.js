const PATHS = {
  shield: 'M12 3l7.5 2.8v5.6c0 4.6-3 8-7.5 9.6-4.5-1.6-7.5-5-7.5-9.6V5.8zM8.3 12h7.4',
  home: 'M4 11.2 12 4.5l8 6.7V19a1 1 0 0 1-1 1h-4.5v-5.5h-5V20H5a1 1 0 0 1-1-1z',
  lists: 'M9.5 6.5H20M9.5 12H20M9.5 17.5H20M4.7 6.5h.01M4.7 12h.01M4.7 17.5h.01',
  rules: 'M4 7.8l2.2 2.2L10.2 6M13.5 8H20M5 14.6l4.4 4.4M9.4 14.6 5 19M13.5 16.8H20',
  tools: 'M4 9.5h16V18a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 18zM9 9.5V7a1.5 1.5 0 0 1 1.5-1.5h3A1.5 1.5 0 0 1 15 7v2.5M4 13.7h16M12 12.4v2.6',
  settings: 'M4 7.2h8.6M17.4 7.2H20M4 16.8h2.6M11.4 16.8H20M15 9.6a2.4 2.4 0 1 0 0-4.8 2.4 2.4 0 0 0 0 4.8zM9 19.2a2.4 2.4 0 1 0 0-4.8 2.4 2.4 0 0 0 0 4.8z',
  back: 'M14.5 5.5 8 12l6.5 6.5',
  next: 'M9.5 5.5 16 12l-6.5 6.5',
  down: 'M5.5 9.5 12 16l6.5-6.5',
  refresh: 'M20 12a8 8 0 1 1-2.6-5.9L20 8.5M20 4v4.5h-4.5',
  sun: 'M12 15.8a3.8 3.8 0 1 0 0-7.6 3.8 3.8 0 0 0 0 7.6zM12 3v1.8M12 19.2V21M3 12h1.8M19.2 12H21M5.6 5.6l1.3 1.3M17.1 17.1l1.3 1.3M18.4 5.6l-1.3 1.3M6.9 17.1l-1.3 1.3',
  moon: 'M19.5 14.3A7.8 7.8 0 1 1 9.7 4.5a6.2 6.2 0 0 0 9.8 9.8z',
  power: 'M12 3.4v8.2M6.6 6.8a7.7 7.7 0 1 0 10.8 0',
  pause: 'M9 6.2v11.6M15 6.2v11.6',
  play: 'M8 5.6v12.8L18.4 12z',
  plus: 'M12 5v14M5 12h14',
  close: 'M6.3 6.3l11.4 11.4M17.7 6.3 6.3 17.7',
  check: 'M5 12.6l4.4 4.4L19 7.4',
  trash: 'M4.5 7h15M9.5 7V4.8h5V7M6.5 7l.8 12.2h9.4L17.5 7M10.3 10.8v5M13.7 10.8v5',
  search: 'M10.8 17a6.2 6.2 0 1 0 0-12.4 6.2 6.2 0 0 0 0 12.4zM15.3 15.3 20 20'
};

const SVG = 'http://www.w3.org/2000/svg';

export function svg(tag, attrs, children) {
  const node = document.createElementNS(SVG, tag);
  Object.keys(attrs || {}).forEach((key) => node.setAttribute(key, attrs[key]));
  (children || []).forEach((child) => node.appendChild(child));
  return node;
}

export function icon(name, cls) {
  return svg('svg', { class: 'icon' + (cls ? ' ' + cls : ''), viewBox: '0 0 24 24', 'aria-hidden': 'true', focusable: 'false' }, [svg('path', { d: PATHS[name] || PATHS.shield })]);
}

function append(node, child) {
  if (child === null || child === undefined || child === false) return;
  if (Array.isArray(child)) child.forEach((x) => append(node, x));
  else node.appendChild(typeof child === 'object' ? child : document.createTextNode(String(child)));
}

export function h(tag, props) {
  const node = document.createElement(tag);
  Object.keys(props || {}).forEach((key) => {
    const value = props[key];
    if (value === null || value === undefined || value === false) return;
    if (key === 'class') node.className = value;
    else if (key === 'text') node.textContent = value;
    else if (key.slice(0, 2) === 'on') node.addEventListener(key.slice(2), value);
    else node.setAttribute(key, value === true ? '' : value);
  });
  for (let i = 2; i < arguments.length; i++) append(node, arguments[i]);
  return node;
}

export function fill(node) {
  while (node.firstChild) node.removeChild(node.firstChild);
  for (let i = 1; i < arguments.length; i++) append(node, arguments[i]);
  return node;
}

export function setText(node, text) {
  if (node.textContent !== text) node.textContent = text;
}

export function calm() {
  return !!window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
}

export function focus(node) {
  if (!node || typeof node.focus !== 'function') return;
  try {
    node.focus({ preventScroll: true });
  } catch (e) {
    node.focus();
  }
}

export const store = {
  get(key) {
    try {
      return window.localStorage.getItem(key);
    } catch (e) {
      return null;
    }
  },
  set(key, value) {
    try {
      window.localStorage.setItem(key, value);
    } catch (e) {
      return false;
    }
    return true;
  }
};
