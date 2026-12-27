import { clamp, clamp01 } from './util.js';
// Uma entrada só para toque, controle e teclado/mouse. O último aparelho usado define os ícones na tela.
export const I = { dev: 'touch', brand: 'xbox', mx: 0, my: 0, lx: 0, ly: 0, run: false, down: {}, hit: {}, up: {}, nav: null, sens: 1, invY: false, vib: true, menu: false, padSeen: false };
const ACT = ['atk', 'heavy', 'block', 'dodge', 'jump', 'lock', 'use', 'pot', 'menu', 'map', 'hotL', 'hotR', 'ok', 'back', 'tabL', 'tabR', 'food', 'mont'];
const src = { t: {}, k: {}, p: {} }; let prev = {};
export const press = (a, v, d = 't') => { src[d][a] = v; };
const cbs = []; export const onDev = f => cbs.push(f);
export function setDev(d) { if (I.dev === d) return; I.dev = d; document.body.dataset.dev = d; cbs.forEach(f => f(d)); }

/* ---- teclado e mouse ---- */
const KEYS = { KeyF: 'use', KeyE: 'use', Space: 'jump', KeyQ: 'dodge', AltLeft: 'dodge', KeyR: 'pot', KeyT: 'food', Tab: 'lock', KeyI: 'menu', Escape: 'menu', KeyM: 'map', KeyC: 'heavy', KeyX: 'hotL', KeyJ: 'atk', KeyK: 'block', KeyL: 'heavy', Digit1: 'hotL', Digit2: 'hotR', KeyH: 'mont', Enter: 'ok' }; const kd = {};
const toq = {}; // aperto que ainda não foi lido: um toque rápido nunca se perde, mesmo com poucos quadros por segundo
const NAVK = { ArrowUp: 'up', ArrowDown: 'down', ArrowLeft: 'left', ArrowRight: 'right', KeyW: 'up', KeyS: 'down', KeyA: 'left', KeyD: 'right' };
addEventListener('keydown', e => { if (e.target && /INPUT|TEXTAREA/.test(e.target.tagName) && e.code !== 'Escape') return; if (e.code === 'Tab' || e.code === 'Space' || e.code.startsWith('Arrow') || e.code === 'AltLeft') e.preventDefault(); if (e.repeat) { if (I.menu && NAVK[e.code]) I.nav = NAVK[e.code]; return; } setDev('kb'); kd[e.code] = 1; if (I.menu && NAVK[e.code]) I.nav = NAVK[e.code]; if (KEYS[e.code]) toq[KEYS[e.code]] = src.k[KEYS[e.code]] = 1; if (e.code === 'KeyQ' && I.menu) src.k.tabL = 1; if (e.code === 'KeyE' && I.menu) src.k.tabR = 1; if (e.code === 'Escape') src.k.back = 1; });
addEventListener('keyup', e => { kd[e.code] = 0; if (KEYS[e.code]) src.k[KEYS[e.code]] = 0; src.k.tabL = src.k.tabR = 0; if (e.code === 'Escape') src.k.back = 0; });
addEventListener('blur', () => { for (const k in kd) kd[k] = 0; src.k = {}; src.t = {}; for (const k in toq) toq[k] = 0; });
let mlx = 0, mly = 0; export let canvasEl;
export function bindMouse(cv) {
  canvasEl = cv;
  cv.addEventListener('mousedown', e => { if (e.sourceCapabilities && e.sourceCapabilities.firesTouchEvents) return; if (performance.now() - lastTouch < 800) return; setDev('kb'); if (document.pointerLockElement !== cv) { try { const r = cv.requestPointerLock(); if (r && r.catch) r.catch(() => { }); } catch (x) { } } { const a = e.button === 2 ? 'block' : e.button === 1 ? 'lock' : 'atk'; toq[a] = src.k[a] = 1; } });
  addEventListener('mouseup', e => { src.k[e.button === 2 ? 'block' : e.button === 1 ? 'lock' : 'atk'] = 0; });
  addEventListener('mousemove', e => { if (document.pointerLockElement === cv) { mlx += e.movementX; mly += e.movementY; } });
  addEventListener('contextmenu', e => e.preventDefault());
}
/* ---- toque ---- */
let lastTouch = 0, joy = null, look = null, jx = 0, jy = 0, jrun = false, tlx = 0, tly = 0;
export function bindTouch(root, joyEl, knob) {
  const area = root; const R = () => Math.min(64, innerHeight * .16);
  const base = (x, y) => { joyEl.style.left = x + 'px'; joyEl.style.top = y + 'px'; joyEl.classList.add('on'); };
  const btns = new Map();
  const start = e => {
    lastTouch = performance.now(); setDev('touch'); if (I.menu) return;
    for (const t of e.changedTouches) {
      const b = t.target.closest && t.target.closest('[data-act]');
      if (b) { toq[b.dataset.act] = src.t[b.dataset.act] = 1; b.classList.add('on'); btns.set(t.identifier, { b, x: t.clientX, y: t.clientY }); continue; }
      if (t.target.closest && t.target.closest('.solid')) continue;
      if (t.clientX < innerWidth * .42 && !joy) { joy = { id: t.identifier, x: t.clientX, y: t.clientY }; base(t.clientX, t.clientY); }
      else if (!look) look = { id: t.identifier, x: t.clientX, y: t.clientY };
    }
    if (e.cancelable && !(e.target.closest && e.target.closest('.scroll'))) e.preventDefault();
  };
  const move = e => {
    if (I.menu) return;
    for (const t of e.changedTouches) {
      if (joy && t.identifier === joy.id) { let dx = t.clientX - joy.x, dy = t.clientY - joy.y; const r = R(), d = Math.hypot(dx, dy); jrun = d > r * 1.35; if (d > r * 1.7) { joy.x += dx * (1 - r * 1.7 / d); joy.y += dy * (1 - r * 1.7 / d); base(joy.x, joy.y); dx = t.clientX - joy.x; dy = t.clientY - joy.y; } const q = Math.min(1, Math.hypot(dx, dy) / r), a = Math.atan2(dy, dx); jx = Math.cos(a) * q; jy = Math.sin(a) * q; knob.style.transform = `translate(-50%,-50%) translate(${jx * r}px,${jy * r}px)`; joyEl.classList.toggle('run', jrun); }
      else if (look && t.identifier === look.id) { tlx += t.clientX - look.x; tly += t.clientY - look.y; look.x = t.clientX; look.y = t.clientY; }
      else { const b = btns.get(t.identifier); if (b) { tlx += (t.clientX - b.x) * .8; tly += (t.clientY - b.y) * .8; b.x = t.clientX; b.y = t.clientY; } }
    }
    if (e.cancelable && !(e.target.closest && e.target.closest('.scroll'))) e.preventDefault();
  };
  const end = e => { lastTouch = performance.now(); for (const t of e.changedTouches) { if (joy && t.identifier === joy.id) { joy = null; jx = jy = 0; jrun = false; joyEl.classList.remove('on', 'run'); joyEl.style.left = joyEl.style.top = ''; knob.style.transform = 'translate(-50%,-50%)'; } if (look && t.identifier === look.id) look = null; const b = btns.get(t.identifier); if (b) { src.t[b.b.dataset.act] = 0; b.b.classList.remove('on'); btns.delete(t.identifier); } } };
  area.addEventListener('touchstart', start, { passive: false }); area.addEventListener('touchmove', move, { passive: false }); area.addEventListener('touchend', end); area.addEventListener('touchcancel', end);
  I.releaseTouch = () => { joy = look = null; jx = jy = 0; jrun = false; joyEl.classList.remove('on', 'run'); joyEl.style.left = joyEl.style.top = ''; knob.style.transform = 'translate(-50%,-50%)'; for (const [, b] of btns) b.b.classList.remove('on'); btns.clear(); src.t = {}; for (const k in toq) toq[k] = 0; };
}
/* ---- controle: API do navegador ou ponte nativa do Android ---- */
// ordem padrão: 0 A,1 B,2 X,3 Y,4 LB,5 RB,6 LT,7 RT,8 Select,9 Start,10 L3,11 R3,12-15 direcional
const dz = v => Math.abs(v) < .16 ? 0 : Math.sign(v) * (Math.abs(v) - .16) / .84;
let padRun = false, navT = 0, navD = null, l3p = false, esqT = 0;
export function readPad() {
  const N = window.AndroidPad; if (N && N.state) { try { const s = N.state(); if (s) { const a = s.split('|'); return { id: a[0], ax: a[1].split(',').map(Number), bt: a[2].split(',').map(Number) }; } } catch (e) { } }
  const L = navigator.getGamepads ? navigator.getGamepads() : []; for (const g of L) if (g && g.connected && g.buttons.length >= 10) return { id: g.id, ax: [...g.axes], bt: g.buttons.map(b => b.value), raw: g };
  return null;
}
let lastPad = null;
function pollPad(dt) {
  const g = readPad(); I.padSeen = !!g; const s = src.p = {}; if (!g) { lastPad = null; return null; } lastPad = g;
  const b = i => (g.bt[i] || 0) > .4; let x = dz(g.ax[0] || 0), y = dz(g.ax[1] || 0), rx = dz(g.ax[2] || 0), ry = dz(g.ax[3] || 0);
  const any = g.bt.some(v => v > .4) || Math.abs(x) + Math.abs(y) + Math.abs(rx) + Math.abs(ry) > .3;
  if (any) { I.brand = /xbox|045e/i.test(g.id) ? 'xbox' : /054c|sony|dualsense|dualshock|^wireless controller|playstation/i.test(g.id) ? 'ps' : /nintendo|pro controller|joy-con|057e/i.test(g.id) ? 'nin' : 'xbox'; setDev('pad'); }
  s.jump = b(0); s.dodge = b(1); s.atk = b(2) || b(5); s.heavy = b(3) || b(7); s.block = b(4) || b(6); s.lock = b(11); s.menu = b(9); s.map = b(8); s.pot = b(12); s.use = b(13); if (b(14)) { esqT += dt; if (esqT > .45) s.food = 1; } else { if (esqT > 0 && esqT <= .45) s.mont = 1; esqT = 0; } s.hotR = b(15); s.ok = b(0); s.back = b(1); s.tabL = b(4); s.tabR = b(5);
  if (b(10) && !l3p) padRun = !padRun; l3p = b(10); if (Math.hypot(x, y) < .3) padRun = false;
  let d = null; if (b(12) || y < -.6) d = 'up'; else if (b(13) || y > .6) d = 'down'; else if (b(14) || x < -.6) d = 'left'; else if (b(15) || x > .6) d = 'right';
  if (I.menu && d) { if (d !== navD) { I.nav = d; navT = .38; } else if ((navT -= dt) < 0) { I.nav = d; navT = .11; } } navD = d;
  return { x, y, rx, ry };
}
export function rumble(a = .5, ms = 120) {
  if (!I.vib) return; try { if (I.dev === 'touch') { if (window.AndroidPad && window.AndroidPad.vibrate) window.AndroidPad.vibrate(ms * .4 | 0); else if (navigator.vibrate) navigator.vibrate(ms * .4 | 0); } else if (I.dev === 'pad') { if (window.AndroidPad && window.AndroidPad.rumble) window.AndroidPad.rumble(ms | 0, Math.min(255, a * 255 | 0)); else if (lastPad && lastPad.raw && lastPad.raw.vibrationActuator) lastPad.raw.vibrationActuator.playEffect('dual-rumble', { duration: ms, strongMagnitude: a, weakMagnitude: a * .7 }).catch(() => { }); } } catch (e) { }
}
export function pollInput(dt) {
  const p = pollPad(dt); let x = 0, y = 0, run = false, lx = 0, ly = 0;
  if (!I.menu) {
    if (I.dev === 'touch') { x = jx; y = jy; run = jrun; lx = tlx * .0062; ly = tly * .0052; }
    else if (I.dev === 'pad' && p) { x = p.x; y = p.y; run = padRun; const c = v => Math.sign(v) * Math.pow(Math.abs(v), 1.6); lx = c(p.rx) * 3.4 * dt; ly = c(p.ry) * 2.3 * dt; }
    else { x = (kd.KeyD || kd.ArrowRight ? 1 : 0) - (kd.KeyA || kd.ArrowLeft ? 1 : 0); y = (kd.KeyS || kd.ArrowDown ? 1 : 0) - (kd.KeyW || kd.ArrowUp ? 1 : 0); const l = Math.hypot(x, y); if (l > 1) { x /= l; y /= l; } run = !!(kd.ShiftLeft || kd.ShiftRight); lx = mlx * .0026; ly = mly * .0022; }
  }
  tlx = tly = mlx = mly = 0; const m = Math.hypot(x, y); if (m > 1) { x /= m; y /= m; } I.mx = x; I.my = y; I.run = run; I.lx = lx * I.sens; I.ly = ly * I.sens * (I.invY ? -1 : 1);
  for (const a of ACT) { let v = !!(src.t[a] || src.k[a] || src.p[a]); if (toq[a]) { if (prev[a]) v = false; else { v = true; toq[a] = 0; } } I.hit[a] = v && !prev[a]; I.up[a] = !v && prev[a]; I.down[a] = v; prev[a] = v; }
}
export function clearInput() { for (const a of ACT) I.hit[a] = I.up[a] = false; I.nav = null; }
const PB = { xbox: { jump: 'A', dodge: 'B', atk: 'X', heavy: 'Y', block: 'LB', lock: 'R3', use: '▼', pot: '▲', food: 'segure ◀', menu: '☰', map: '⧉', ok: 'A', back: 'B', tabL: 'LB', tabR: 'RB', hotR: '▶', hotL: '▼', mont: '◀' }, ps: { jump: '✕', dodge: '○', atk: '□', heavy: '△', block: 'L1', lock: 'R3', use: '▼', pot: '▲', food: 'segure ◀', menu: 'Options', map: 'Share', ok: '✕', back: '○', tabL: 'L1', tabR: 'R1', hotR: '▶', hotL: '▼', mont: '◀' }, nin: { jump: 'B', dodge: 'A', atk: 'Y', heavy: 'X', block: 'L', lock: 'R3', use: '▼', pot: '▲', food: 'segure ◀', menu: '+', map: '−', ok: 'B', back: 'A', tabL: 'L', tabR: 'R', hotR: '▶', hotL: '▼', mont: '◀' } };
const KB = { jump: 'Espaço', dodge: 'Q', atk: 'Clique', heavy: 'C', block: 'Botão dir.', lock: 'Tab', use: 'E', pot: 'R', food: 'T', menu: 'I', map: 'M', ok: 'Enter', back: 'Esc', tabL: 'Q', tabR: 'E', hotR: '2', hotL: 'X', mont: 'H' };
export const glyph = a => I.dev === 'pad' ? PB[I.brand][a] : I.dev === 'kb' ? KB[a] : '';
