const MODULE = '/data/adb/modules/stevenblock';
const TIMEOUT = 120000;

const FAIL = {
  bridge: '❌ StevenBlock didn’t respond. Please try again.',
  offline: '🔌 The local WebUI server isn’t running anymore.',
  unauthorized: '🔑 This session has expired.',
  no_token: '🔑 No secure session was found.',
  framed: '🚫 StevenBlock can’t run inside another page.'
};

const native = typeof window.ksu === 'object' && window.ksu && typeof window.ksu.exec === 'function' ? window.ksu : null;

export const mode = native ? 'ksu' : 'http';

let token = '';
let framed = false;
let serial = 0;

function session(value) {
  try {
    if (value === undefined) return window.sessionStorage.getItem('sb-token') || '';
    window.sessionStorage.setItem('sb-token', value);
  } catch (e) {
    return '';
  }
  return value;
}

if (!native) {
  try {
    framed = window.top !== window.self;
  } catch (e) {
    framed = true;
  }
  const match = /(?:^#|&)t=([0-9a-f]{32})(?:&|$)/.exec(window.location.hash || '');
  token = match ? match[1] : session();
  if (match) {
    session(token);
    window.history.replaceState(null, '', window.location.pathname);
  }
}

export function problem() {
  if (native) return '';
  if (framed) return 'framed';
  return token ? '' : 'no_token';
}

function forget(name) {
  try {
    delete window[name];
  } catch (e) {
    window[name] = undefined;
  }
}

function exec(command) {
  return new Promise((resolve, reject) => {
    const name = 'sbcb_' + Date.now().toString(36) + '_' + (serial++).toString(36);
    const timer = setTimeout(() => {
      forget(name);
      reject(new Error('timeout'));
    }, TIMEOUT);
    window[name] = (code, stdout) => {
      clearTimeout(timer);
      forget(name);
      resolve(stdout === null || stdout === undefined ? '' : String(stdout));
    };
    try {
      native.exec(command, '{}', name);
    } catch (e) {
      clearTimeout(timer);
      forget(name);
      reject(e);
    }
  });
}

function quote(value) {
  return "'" + value.replace(/'/g, "'\\''") + "'";
}

function parse(text) {
  const lines = String(text || '').trim().split('\n');
  for (let i = lines.length - 1; i >= 0; i--) {
    const line = lines[i].trim();
    if (line.charAt(0) !== '{') continue;
    try {
      const reply = JSON.parse(line);
      if (reply && typeof reply.ok === 'boolean') {
        if (!reply.data || typeof reply.data !== 'object') reply.data = {};
        return reply;
      }
    } catch (e) {
      continue;
    }
  }
  return null;
}

function fail(code) {
  return { ok: false, code: code, message: FAIL[code] || FAIL.bridge, data: {} };
}

export async function call(command, args) {
  const list = (args || []).map((x) => (x === null || x === undefined ? '' : String(x)));
  if (native) {
    try {
      const line = ['sh', quote(MODULE + '/sb.sh'), quote(command)].concat(list.map(quote)).join(' ');
      return parse(await exec(line)) || fail('bridge');
    } catch (e) {
      return fail('bridge');
    }
  }
  const stop = problem();
  if (stop) return fail(stop);
  const form = new URLSearchParams();
  form.set('t', token);
  form.set('c', command);
  ['a', 'b', 'd'].forEach((key, i) => {
    if (list.length > i) form.set(key, list[i]);
  });
  try {
    const response = await fetch('cgi-bin/api', {
      method: 'POST',
      cache: 'no-store',
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: form.toString()
    });
    if (response.status === 403) return fail('unauthorized');
    return parse(await response.text()) || fail(response.ok ? 'bridge' : 'offline');
  } catch (e) {
    return fail('offline');
  }
}
