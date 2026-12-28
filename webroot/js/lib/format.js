export const VERSION = 'v5.0';
export const VERSION_CODE = 5000;
export const RULE_MAX = 1000;

export const LEVEL = { green: '🟢', blue: '🔵', yellow: '🟡', orange: '🟠', red: '🔴' };
export const LEVEL_STEP = { green: 1, blue: 2, yellow: 3, orange: 4, red: 5 };
export const AUTO_CHOICES = [[0, 'Off'], [1, 'Daily'], [3, '3 days'], [7, 'Weekly']];
export const AUTO_TEXT = { 0: 'Off', 1: 'Daily', 3: 'Every 3 days', 7: 'Weekly' };
export const DAY_NAMES = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const RULE_ERROR = {
  empty: '✏️ Enter a domain first.',
  space: '🚫 Spaces aren’t allowed in a domain.',
  wildcard: '🚫 A wildcard only works at the start of an allow rule, like *.example.com.',
  wildblock: '🚫 Hosts files can’t block wildcards. Enter the exact domain to block.',
  port: '🚫 Ports and IPv6 addresses aren’t allowed. Enter just the domain, like example.com.',
  ip: '🚫 IP addresses aren’t allowed. Enter a domain name instead.',
  invalid: '🚫 That doesn’t look like a valid domain. Example: ads.example.com'
};

const number = new Intl.NumberFormat('en-US');
const dateFormat = new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
const dayFormat = new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric' });
const timeFormat = new Intl.DateTimeFormat('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false });
const stampFormat = new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' });

export function num(n) {
  return number.format(Number(n) || 0);
}

export function size(bytes) {
  const b = Math.max(0, Number(bytes) || 0);
  if (b < 1048576) return Math.max(b > 0 ? 1 : 0, Math.round(b / 1024)) + ' KB';
  return (b / 1048576).toFixed(1) + ' MB';
}

export function plural(n, one, many) {
  return Number(n) === 1 ? one : many;
}

export function count(n, one, many) {
  return num(n) + ' ' + plural(n, one, many);
}

export function nowSec() {
  return Date.now() / 1000;
}

export function date(sec) {
  return sec ? dateFormat.format(new Date(sec * 1000)) : 'Unknown';
}

export function stamp(sec) {
  return stampFormat.format(new Date(sec * 1000));
}

export function clock(sec) {
  return timeFormat.format(new Date(sec * 1000)).slice(0, 5);
}

export function iso(sec) {
  return new Date(sec * 1000).toISOString().replace('T', ' ').slice(0, 19);
}

export function ago(sec) {
  if (!sec) return 'Never';
  const d = Math.max(0, nowSec() - sec);
  if (d < 60) return 'Just now';
  if (d < 3600) return Math.floor(d / 60) + ' min ago';
  if (d < 86400) return Math.floor(d / 3600) + ' h ago';
  const days = Math.floor(d / 86400);
  return days === 1 ? 'Yesterday' : days + ' days ago';
}

export function logTime(sec) {
  const d = new Date(sec * 1000);
  if (d.toDateString() === new Date().toDateString()) return timeFormat.format(d);
  return dayFormat.format(d) + ' ' + timeFormat.format(d).slice(0, 5);
}

export function countdown(sec) {
  const s = Math.max(0, Math.round(sec));
  const rest = s % 60;
  return Math.floor(s / 60) + ':' + (rest < 10 ? '0' : '') + rest;
}

export function hhmm(value) {
  const s = String(value || '');
  return s.slice(0, 2) + ':' + s.slice(2, 4);
}

export function daysText(days) {
  const d = String(days);
  if (d === '1234567') return 'Every day';
  if (d === '12345') return 'Weekdays';
  if (d === '67') return 'Weekends';
  return d.split('').map((x) => DAY_NAMES[Number(x) - 1]).join(', ');
}

export function maskHost(host) {
  const s = String(host || '');
  const parts = s.split('.');
  return parts.length > 2 ? '*.' + parts.slice(-2).join('.') : s;
}

export function stripLead(message) {
  const s = String(message || '');
  const i = s.indexOf(' ');
  if (i > 0 && i < 8 && !/[A-Za-z0-9]/.test(s.slice(0, i))) return s.slice(i + 1);
  return s;
}

export function leadOf(message) {
  const s = String(message || '');
  const i = s.indexOf(' ');
  return i > 0 && i < 8 && !/[A-Za-z0-9]/.test(s.slice(0, i)) ? s.slice(0, i) : '';
}

export function extractDomain(raw, type) {
  let s = String(raw || '').trim();
  if (!s) return { err: RULE_ERROR.empty };
  if (/\s/.test(s)) return { err: RULE_ERROR.space };
  let wild = false;
  if (s.indexOf('*.') === 0) {
    if (type === 'block') return { err: RULE_ERROR.wildblock };
    wild = true;
    s = s.slice(2);
  }
  if (s.indexOf('*') >= 0) return { err: type === 'block' ? RULE_ERROR.wildblock : RULE_ERROR.wildcard };
  const scheme = /^[a-z][a-z0-9+.-]*:\/\//i.test(s);
  if (!scheme) {
    const hostPart = s.split(/[/?#]/)[0];
    if (hostPart.indexOf(':') >= 0 || hostPart.charAt(0) === '[') return { err: RULE_ERROR.port };
  }
  let host = '';
  try {
    host = new URL(scheme ? s : 'http://' + s).hostname;
  } catch (e) {
    return { err: RULE_ERROR.invalid };
  }
  host = host.toLowerCase().replace(/\.$/, '');
  if (!host) return { err: RULE_ERROR.empty };
  if (host.charAt(0) === '[' || host.indexOf(':') >= 0) return { err: RULE_ERROR.port };
  if (/^[0-9.]+$/.test(host)) return { err: RULE_ERROR.ip };
  if (host.length > 253) return { err: RULE_ERROR.invalid };
  const labels = host.split('.');
  if (labels.length < 2) return { err: RULE_ERROR.invalid };
  for (let i = 0; i < labels.length; i++) {
    const label = labels[i];
    if (label.length < 1 || label.length > 63) return { err: RULE_ERROR.invalid };
    if (i < labels.length - 1) {
      if (!/^[a-z0-9_]([a-z0-9_-]*[a-z0-9_])?$/.test(label)) return { err: RULE_ERROR.invalid };
    } else if (!/^[a-z]{2,}$/.test(label) && !/^xn--[a-z0-9]([a-z0-9-]*[a-z0-9])?$/.test(label)) {
      return { err: RULE_ERROR.invalid };
    }
  }
  return { domain: (wild ? '*.' : '') + host, wild: wild };
}

export function parseRules(text, fallback) {
  const out = { allow: [], block: [], skipped: 0 };
  const seen = {};
  String(text || '').split(/\r?\n/).forEach((raw) => {
    const hash = raw.indexOf('#');
    const line = (hash >= 0 ? raw.slice(0, hash) : raw).trim();
    if (!line) return;
    let type = fallback;
    let rest = line;
    const match = /^(allow|block)\s+(.*)$/i.exec(line);
    if (match) {
      type = match[1].toLowerCase();
      rest = match[2];
    } else if (/^(0\.0\.0\.0|127\.0\.0\.1)\s+/.test(line)) {
      type = 'block';
      rest = line.replace(/^\S+\s+/, '');
    } else if (line.charAt(0) === '+') {
      type = 'allow';
      rest = line.slice(1);
    } else if (line.charAt(0) === '-') {
      type = 'block';
      rest = line.slice(1);
    }
    rest.split(/[\s,;]+/).forEach((token) => {
      if (!token) return;
      const r = extractDomain(token, type);
      if (r.err || seen[r.domain]) {
        out.skipped++;
        return;
      }
      seen[r.domain] = true;
      out[type].push(r.domain);
    });
  });
  return out;
}

export function checkUrl(raw) {
  const s = String(raw || '').trim();
  if (!s) return { err: '✏️ Enter the address of a list first.' };
  if (!/^https:\/\//i.test(s)) return { err: '🚫 Enter a full HTTPS address, like https://example.com/hosts.txt' };
  if (s.length > 300) return { err: '🚫 That address is too long.' };
  if (/[^A-Za-z0-9._~:/?&=%+,@-]/.test(s)) return { err: '🚫 That address contains characters that aren’t allowed.' };
  return { url: 'https://' + s.slice(8) };
}

export function parseBackup(text) {
  const out = { ok: false, list: '', addons: null, sources: [], settings: {}, allow: [], block: [], skipped: 0, packs: null, family: null, profiles: [], schedules: [] };
  const seen = {};
  const read = (line) => {
    const parts = line.split(/\s+/);
    const key = parts[0].toLowerCase();
    if (key === 'stevenblock-backup') {
      out.ok = parts[1] === '1';
      return true;
    }
    if (key === 'list' && parts.length === 2 && /^[a-z0-9-]+$/.test(parts[1])) {
      out.list = parts[1];
      return true;
    }
    if (key === 'addons' || key === 'packs') {
      out[key] = parts.slice(1).filter((x) => /^[a-z0-9-]+$/.test(x));
      return true;
    }
    if (key === 'source' && /^c-[0-9a-f]{8}$/.test(parts[1] || '')) {
      const u = checkUrl(parts[2]);
      if (!u.url) return false;
      out.sources.push({ id: parts[1], url: u.url, name: parts.slice(3).join(' ') });
      return true;
    }
    if (key === 'set' && parts.length === 3) {
      const v = Number(parts[2]);
      if (['live', 'notify', 'wifionly', 'charging'].indexOf(parts[1]) >= 0 && (v === 0 || v === 1)) out.settings[parts[1]] = v;
      else if (parts[1] === 'autoupdate' && [0, 1, 3, 7].indexOf(v) >= 0) out.settings.autoupdate = v;
      else if (parts[1] === 'action' && ['webui', 'pause', 'update'].indexOf(parts[2]) >= 0) out.settings.action = parts[2];
      else return false;
      return true;
    }
    if (key === 'family' && (parts[1] === '0' || parts[1] === '1')) {
      out.family = { on: parts[1], yt: parts[2] === 'moderate' ? 'moderate' : 'strict', add: /^[a-z0-9,-]+$/.test(parts[3] || '') ? parts[3] : '' };
      return true;
    }
    if (key === 'profile' && parts.length >= 4 && /^p-[0-9a-f]{6}$/.test(parts[1]) && /^[a-z0-9-]+$/.test(parts[2])) {
      const rest = line.replace(/^\S+\s+\S+\s+\S+\s?/, '');
      const cut = rest.indexOf(' ');
      const addons = cut >= 0 ? rest.slice(0, cut) : '';
      const name = (cut >= 0 ? rest.slice(cut + 1) : rest).trim();
      if (!name) return false;
      out.profiles.push({ id: parts[1], list: parts[2], addons: addons !== '-' && /^[a-z0-9,-]*$/.test(addons) ? addons : '', name: name });
      return true;
    }
    if (key === 'schedule' && parts.length === 5 && /^[1-7]+$/.test(parts[2]) && /^\d{4}-\d{4}$/.test(parts[3]) && /^p-[0-9a-f]{6}$/.test(parts[4])) {
      out.schedules.push({ days: parts[2], range: parts[3], profile: parts[4] });
      return true;
    }
    if ((key === 'allow' || key === 'block') && parts.length === 2) {
      const r = extractDomain(parts[1], key);
      if (r.err || seen[r.domain]) return false;
      seen[r.domain] = true;
      out[key].push(r.domain);
      return true;
    }
    return false;
  };
  String(text || '').split(/\r?\n/).forEach((raw) => {
    const line = raw.trim();
    if (line && !read(line)) out.skipped++;
  });
  return out;
}
