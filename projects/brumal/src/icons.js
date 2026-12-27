// Ícones talhados em polígonos, desenhados em código.
const sh = (c, k) => { const n = parseInt(c.slice(1), 16); const f = v => Math.max(0, Math.min(255, Math.round(v * k))); return `rgb(${f(n >> 16)},${f(n >> 8 & 255)},${f(n & 255)})`; };
const p = (d, c) => `<path d="${d}" fill="${c}"/>`;
const T = {
  sword: c => p('M19 2l3 0 0 3L11 16l-3-3z', c) + p('M22 5L11 16l-1.5-1.5L20.500 3.500z', sh(c, .75)) + p('M5 12l7 7-2 2-7-7z', '#d9a441') + p('M6 16l2 2-4 4-2-2z', '#6b4a30'),
  sabre: c => p('M20 1c2 6-2 12-9 16l-3-3c6-2 10-6 12-13z', c) + p('M20 1c2 6-2 12-9 16l-1-1c6-4 9-9 10-15z', sh(c, .7)) + p('M5 12l7 7-2 2-7-7z', '#d9a441') + p('M6 16l2 2-4 4-2-2z', '#2a2f34'),
  spear: c => p('M3 20l12-12 1.500 1.500-12 12z', '#8a6340') + p('M14 6l7-4 1 1-4 7z', c) + p('M22 3l-4 7-2-2z', sh(c, .72)) + p('M12 9l3 3-1.500 1.500-3-3z', '#d8433b'),
  axe: c => p('M4 21L15 7l2 1.500L6 22.500z', '#8a6340') + p('M11 4c4-3 8-2 11 2 0 4-2 6-4 7l-3-4-4-1z', c) + p('M22 6c0 4-2 6-4 7l-1-1.500c2-1 3-3 3-6z', sh(c, .72)),
  hammer: c => p('M3 21L13 10l2 2L5 23z', '#8a6340') + p('M9 6l5-5 9 9-5 5z', c) + p('M14 1l9 9-2 2-9-9z', sh(c, 1.15)) + p('M18 15l5-5-2-2-5 5z', sh(c, .72)),
  pick: c => p('M4 21L14 9l2 1.500L6 22.500z', '#8a6340') + p('M5 5c6-4 13-2 17 9l-3-1c-3-6-7-8-14-7z', c) + p('M22 14c-1-4-3-7-5-9l-1 1c2 2 3 4 3 7z', sh(c, .72)),
  vest: c => p('M4 4l5-2 3 3 3-3 5 2 2 5-4 2v11H6V11L2 9z', c) + p('M12 5l3-3 5 2 2 5-4 2v11h-6z', sh(c, .78)) + p('M11 9h2v8h-2z', '#ffb43c'),
  cape: c => p('M8 2h8l5 19-3 2-3-2-3 2-3-2-3 2-3-2z', c) + p('M12 2h4l5 19-3 2-3-2-3 2z', sh(c, .7)) + p('M9 2h6l-1 3h-4z', '#d9a441'),
  ring: c => p('M12 8l8 4v5l-5 5H9l-5-5v-5zm0 3l-5 2.500v3L10 19h4l3-2.500v-3z', c) + p('M12 1l4 4-4 4-4-4z', '#fff') + p('M12 1l4 4-4 4z', sh(c, 1.1)),
  amulet: c => p('M4 2h2l6 9 6-9h2l-7 11h-2z', '#d9a441') + p('M12 11l5 5-5 7-5-7z', c) + p('M12 11l5 5-5 7z', sh(c, .72)),
  boot: c => p('M7 2h7v12l7 3v5H6z', c) + p('M6 19h15v3H6z', sh(c, .6)) + p('M3 6h4v2H3zm-1 4h5v2H2z', '#fff'),
  feather: c => p('M21 2c-9 0-15 6-15 14l-4 6 2 0 4-5c8 0 13-6 13-15z', c) + p('M21 2L8 17c8 0 13-6 13-15z', sh(c, .68)),
  fang: c => p('M6 3h11c0 8-3 14-9 19 1-6 0-13-2-19z', c) + p('M13 3h4c0 8-3 14-9 19 4-6 5-12 5-19z', sh(c, .75)),
  shell: c => p('M12 3l7 4 3 8-7 6H9l-7-6 3-8z', c) + p('M12 3l1 18h-2zM5 7l5 14-1 0L4 9zM19 7l-5 14 1 0 5-12z', sh(c, .72)),
  log: c => p('M2 9l14-5 6 5v6L8 21l-6-5z', c) + p('M2 9l6 5v7l-6-5z', '#e0b584') + p('M4 12l2 2v3l-2-2z', sh(c, .8)),
  rock: c => p('M3 14l5-9 8-1 6 8-3 8H6z', c) + p('M16 4l6 8-3 8-6-7z', sh(c, .75)) + p('M8 5l8-1-3 9z', sh(c, 1.18)),
  ore: c => p('M3 14l5-9 8-1 6 8-3 8H6z', '#6b6a66') + p('M16 4l6 8-3 8-6-7z', '#565753') + p('M7 9l4-1 1 4-4 1zM14 13l4 0 0 4-4 0zM8 15l3 0 0 3-3-1z', c),
  gem: c => p('M12 1l7 7-7 15L5 8z', c) + p('M12 1l7 7-7 15z', sh(c, .72)) + p('M12 1l7 7H5z', sh(c, 1.2)),
  cloth: c => p('M3 5l9-2 9 2-1 14-8 3-8-3z', c) + p('M12 3l9 2-1 14-8 3z', sh(c, .8)) + p('M6 9h3v1H6zm8 4h4v1h-4z', '#f2ead8'),
  drop: c => p('M12 2l7 11-2 7-5 2-5-2-2-7z', c) + p('M12 2l7 11-2 7-5 2z', sh(c, .78)) + p('M9 12h2v5H9z', '#fff'),
  mush: c => p('M10 12h5l1 9H9z', '#e6d9bf') + p('M2 13l4-8 6-3 6 3 4 8z', c) + p('M12 2l6 3 4 8H12z', sh(c, .8)) + p('M7 7h3v3H7zm7 1h2v2h-2z', '#f2ead8'),
  flower: c => p('M11 12h2v10h-2z', '#4f7a42') + p('M13 17l5-3 0 3-5 3z', '#6f9a4a') + p('M12 1l4 4 4 1-2 5-6 2-6-2-2-5 4-1z', c) + p('M10 5h4v4h-4z', '#ffd76a'),
  key: c => p('M4 6l5-3 5 3v5l-3 2v9H8v-3H6v-3h2v-3l-4-2z', c) + p('M8 6h2v3H8z', '#22373c'),
  ember: c => p('M12 1l5 7 2 7-4 7H9l-4-7 3-5 1 3z', c) + p('M12 10l3 5-1 5h-4l-1-4z', '#fff3c4'),
  flask: c => p('M9 2h6v2h-1v5l6 9-2 4H6l-2-4 6-9V4H9z', '#cfe4e2') + p('M8 13h8l3 5-1 3H6l-1-3z', c) + p('M12 13h4l3 5-1 3h-6z', sh(c, .78)),
  coin: c => p('M12 3l7 4v9l-7 5-7-5V7z', c) + p('M12 3l7 4v9l-7 5z', sh(c, .75)) + p('M11 8h2v8h-2z', '#fff3c4'),
};
export const icon = (k, c = '#eef3ee') => `<svg viewBox="0 0 24 24" aria-hidden="true">${(T[k] || T.rock)(c)}</svg>`;
const W = '#f4f7f3', M = '#a9cbca';
const B = {
  atk: p('M20 2l2 0 0 2L11 15l-2-2z', W) + p('M5 11l8 8-2 2-3-3-4 4-2-2 4-4-3-3z', M), heavy: p('M8 7l6-6 9 9-6 6-3-3L5 22l-3-3 9-9z', W) + p('M14 1l9 9-2 2-9-9z', M), block: p('M12 1l9 3v8c0 5-4 9-9 11-5-2-9-6-9-11V4z', W) + p('M12 4l6 2v6c0 4-3 6-6 8z', M),
  dodge: p('M2 8h9V4l11 8-11 8v-4H2z', W) + p('M2 8h4v8H2z', M), jump: p('M12 2l9 10h-5v5H8v-5H3z', W) + p('M7 19h10v3H7z', M), lock: p('M10 1h4v5h-4zM10 18h4v5h-4zM1 10h5v4H1zM18 10h5v4h-5zM10 10h4v4h-4z', W),
  pot: T.flask('#e0463c'), map: p('M2 5l6-3 8 3 6-3v17l-6 3-8-3-6 3z', W) + p('M8 2l8 3v17l-8-3z', M) + p('M10 9l3 1-1 4-3-1z', '#d8433b'), menu: p('M8 2h8v4h3l2 16H3L5 6h3z', W) + p('M10 4v2h4V4zM7 13h10v5H7z', '#2f4a50') + p('M11 12h2v3h-2z', '#ffb43c'),
};
export const btnIcon = k => `<svg viewBox="0 0 24 24" aria-hidden="true">${B[k]}</svg>`;
