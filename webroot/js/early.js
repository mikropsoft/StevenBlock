(() => {
  'use strict';
  const root = document.documentElement;
  let choice = 'dark';
  try {
    const saved = window.localStorage.getItem('sb-theme');
    if (saved === 'light' || saved === 'dark' || saved === 'auto') choice = saved;
  } catch (e) {
    choice = 'dark';
  }
  const light = choice === 'light' || (choice === 'auto' && !!window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches);
  root.setAttribute('data-theme', light ? 'light' : 'dark');
  const memory = Number(navigator.deviceMemory) || 0;
  const cores = Number(navigator.hardwareConcurrency) || 0;
  if ((memory && memory <= 2) || (cores && cores <= 4)) root.setAttribute('data-effects', 'lite');
  if (typeof window.ksu !== 'object' || !window.ksu) {
    const policy = document.createElement('meta');
    policy.httpEquiv = 'Content-Security-Policy';
    policy.content = "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'; connect-src 'self'; base-uri 'none'; form-action 'none'";
    document.head.appendChild(policy);
  }
})();
