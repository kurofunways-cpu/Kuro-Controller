// O cavalo de névoa: vem quando chamam, leva quem monta e some em brasa quando a luta começa.
import * as THREE from 'three';
import { Rig, poseHuman } from './rig.js';
import { NOVO, molde, OSSOS } from './estilo.js';
import { clamp01, damp } from './util.js';
import * as fx from './fx.js';
import { play } from './audio.js';
const TAU = Math.PI * 2, sin = Math.sin, cos = Math.cos;
const CV = [['ro', null, [0, 0, 0]], ['bo', 'ro', [0, 1.28, 0]], ['ga', 'bo', [0, 1.3, -.45]], ['ne', 'bo', [0, 1.42, .55]], ['nb', 'ne', [0, 1.78, .84]], ['he', 'nb', [0, 2.06, 1.02]], ['ja', 'he', [0, 1.98, 1.12]], ['ta', 'ga', [0, 1.45, -.82]], ['tb', 'ta', [0, 1.12, -1.02]]]; for (const [s, a] of [[-1, 'R'], [1, 'L']]) CV.push(['f' + a, 'bo', [s * .19, 1.12, .5]], ['g' + a, 'f' + a, [s * .19, .7, .5]], ['h' + a, 'g' + a, [s * .19, .3, .48]], ['t' + a, 'ga', [s * .2, 1.18, -.55]], ['u' + a, 't' + a, [s * .2, .76, -.5]], ['v' + a, 'u' + a, [s * .2, .4, -.68]]);
export const SELA = .66; // altura extra de quem monta
export function cavalo() {
  if (NOVO) molde.id = 'c:cavalo'; const A = '#7a5236', E = '#5a3a26', C = '#2b2019', S = '#a8443a', bt = { bottom: true };
  const r = new Rig(NOVO && OSSOS ? OSSOS.cavalo : CV, on => {
    on('bo', g => { g.box(0, 1.3, .1, .56, .62, 1, A, bt); g.box(0, 1.64, .02, .42, .1, .56, '#4a2c1a'); g.box(0, 1.72, .26, .2, .16, .1, '#4a2c1a'); g.box(0, 1.42, -.02, .6, .46, .5, S, bt); }); on('ga', g => g.box(0, 1.34, -.58, .54, .58, .5, A, bt));
    on('ne', g => { g.box(0, 1.66, .68, .3, .62, .36, A, { rx: .65, ...bt }); g.box(0, 1.8, .52, .1, .6, .16, C, { rx: .65, ...bt }); }); on('nb', g => { g.box(0, 1.98, .94, .26, .3, .3, A, bt); g.box(0, 2.1, .8, .1, .34, .14, C, bt); });
    on('he', g => { g.box(0, 2.08, 1.08, .25, .28, .3, A, bt); g.box(0, 1.94, 1.32, .19, .22, .34, E, { rx: .3, ...bt }); for (const s of [-1, 1]) { g.box(s * .08, 2.3, .98, .07, .16, .06, A, { taper: .4 }); g.box(s * .13, 2.12, 1.14, .02, .07, .07, '#1a1e20', { grad: 1, bottom: true }); } g.box(0, 2.26, 1.06, .1, .1, .22, C); });
    on('ta', g => g.box(0, 1.3, -.94, .13, .42, .14, C, { rx: .45, ...bt })); on('tb', g => g.box(0, .9, -1.06, .15, .56, .13, C, bt));
    for (const [s, a] of [[-1, 'R'], [1, 'L']]) { const x = s * .19; on('f' + a, g => g.box(x, .92, .5, .17, .5, .2, A, bt)); on('g' + a, g => g.box(x, .5, .49, .13, .42, .14, E, bt)); on('h' + a, g => { g.box(x, .2, .5, .12, .24, .13, E, bt); g.box(x, .06, .54, .16, .12, .2, C, bt); }); on('t' + a, g => g.box(s * .2, 1, -.54, .2, .54, .3, A, bt)); on('u' + a, g => g.box(s * .2, .6, -.59, .14, .42, .17, A, { rx: .4, ...bt })); on('v' + a, g => { g.box(s * .2, .25, -.64, .12, .34, .13, E, bt); g.box(s * .2, .06, -.57, .16, .12, .2, C, bt); }); }
  }, { key: 'cavalo', scale: 1.02 }); r.mesh.castShadow = true; return r;
}
// passo, trote e galope conforme a velocidade
export function poseCavalo(R, s, dt) {
  const M = R.mv || (R.mv = { v: 0, yaw: s.yaw || 0, tr: 0 }), sp = Math.abs(s.fwd); M.v = damp(M.v, sp, 6, dt); const v = M.v; let dy = (s.yaw || 0) - M.yaw; dy = Math.atan2(sin(dy), cos(dy)); M.yaw = s.yaw || 0; M.tr = damp(M.tr, dt > 0 ? dy / dt : 0, 6, dt); R.t += dt; const t = R.t, a = clamp01(v / 1.6), g = clamp01((v - 6.5) / 4), tq = clamp01((v - 2.6) / 1.6) * (1 - g); R.phase += dt * (v < .15 ? 0 : 4.4 + v * (g > .5 ? .62 : 1.05)); const p = R.phase; R.begin();
  const A = (17 + 15 * tq + 27 * g) * a, off = (w, tr, ga) => w * (1 - tq - g) + tr * tq + ga * g; const F = [['R', off(.25, 0, .5), off(.0, .5, .02)], ['L', off(.75, .5, .62), off(.5, 0, .12)]];
  for (const [k, of, ot] of F) { const q = p + of * TAU, z = p + ot * TAU, sf = sin(q), cf = Math.max(0, cos(q)), sh = sin(z), ch = Math.max(0, cos(z)); R.r('f' + k, -sf * A - 4 * g); R.r('g' + k, cf * (38 + 34 * g + 20 * tq) * a); R.r('h' + k, (cf * 40 - Math.max(0, -sf) * 16) * a); R.r('t' + k, -sh * A * .95 + 3 * g); R.r('u' + k, ch * (30 + 26 * g) * a); R.r('v' + k, -ch * (24 + 20 * g) * a + Math.max(0, sh) * 10 * a); }
  R.p('ro', 0, (Math.abs(sin(p)) * .05 * tq + sin(p + .8) * .085 * g) * a, 0); R.r('ro', 0, 0, Math.max(-13, Math.min(13, -M.tr * v * .55))); R.r('bo', (sin(p * 2) * 1.2 * (1 - g) + sin(p + 2.2) * 6.5 * g) * a); R.r('ga', sin(p + .6) * 9 * g); R.r('ne', (12 * g + sin(p * 2) * 4 * (1 - g) - sin(p + 2.2) * 8 * g) * a, Math.max(-22, Math.min(22, M.tr * 9))); R.r('nb', (6 * g - sin(p + 1.4) * 7 * g + sin(p * 2 + .6) * 3) * a, Math.max(-16, Math.min(16, M.tr * 7))); R.r('he', (-8 * g + sin(p + .9) * 5 * g) * a);
  R.r('ta', -16 * a - 24 * g, sin(t * 2.1) * 13); R.r('tb', -12 * g + sin(t * 2.6) * 6, sin(t * 2.1 - .8) * 18); if (!s.ground) { R.r('ro', -9); R.r('fR', -34); R.r('fL', -44); R.r('gR', 64); R.r('gL', 74); R.r('tR', 24); R.r('tL', 18); }
  if (v < .3) { const c = (t * .11) % 1; if (c < .42 && !s.mont) { const e = Math.min(1, sin(c / .42 * Math.PI) * 2); R.r('ne', 52 * e); R.r('nb', 28 * e); R.r('he', 14 * e); R.r('ja', Math.max(0, sin(t * 7)) * 9 * e); } else if (c > .7 && c < .8) R.r('gL', Math.max(0, sin(t * 9)) * 44); R.r('he', sin(t * .9) * 3, sin(t * .6) * 9, 0); R.r('bo', sin(t * 1.5) * .7); }
}
// quem está em cima: acompanha o balanço
export function sentar(R, C, v) { const g = clamp01((v - 6.5) / 4), a = clamp01(v / 1.6), p = C.phase; for (const [l, k, f, s] of [['lR', 'sR', 'pR', -1], ['lL', 'sL', 'pL', 1]]) { R.r(l, -58 - 6 * g, 0, s * 25); R.r(k, 66 + 10 * g); R.r(f, -14); } R.r('to', 9 + 20 * g + sin(p + 1.2) * 6 * g * a); R.r('he', -4 - 15 * g); R.r('aL', -34 - 8 * g, -8, 5); R.r('fL', -42); R.r('aR', -34 - 8 * g, 8, -5); R.r('fR', -42); R.p('ro', 0, sin(p + .8) * .085 * g + Math.abs(sin(p)) * .05 * (1 - g) * a, 0); }
export function bruma(x, y, z, n = 26) { fx.burst(x, y + 1, z, n, { c: NOVO ? ['#ffb45a', '#c8b48a', '#6a5a44', '#ffe0a0'] : ['#dfeceb', '#ffffff', '#ffc65a'], sp: 3.4, up: 3, g: -.6, s: .2, life: .9 }); fx.dust(x, y, z, 10); }
/* a montaria do jogador */
export class Montaria {
  constructor(P) { this.P = P; this.on = false; this.rig = null; this.t = 0; }
  pode() { const P = this.P, G = P.G; return P.st === 'livre' && P.ground && P.pos.y > -.2 && !G.cine && !(G.boss); }
  troca() { if (this.on) { this.desce(); return; } if (!this.pode()) { play('nao'); this.P.G.ui.toast(this.P.G.boss ? 'O cavalo não vem para perto de chefe.' : 'Aqui não dá para montar.', 'bad'); return; } if (!this.rig) this.rig = cavalo(); const P = this.P; this.on = true; this.t = 0; P.scene.add(this.rig.mesh); this.rig.mesh.visible = true; bruma(P.pos.x, P.pos.y, P.pos.z); play('esquiva'); if (!P.G.s.guardada && !P.punho()) { P.G.s.guardada = 1; P.heldK = null; P.wield(); this.sacou = 1; } this.lado = 0; }
  desce(seco) { if (!this.on) return; this.on = false; const P = this.P; bruma(P.pos.x, P.pos.y, P.pos.z, seco ? 14 : 22); this.rig.mesh.removeFromParent(); if (this.sacou) { this.sacou = 0; P.G.s.guardada = 0; P.heldK = null; P.wield(); P.G.ui.hot(); } if (!seco) P.vel.multiplyScalar(.5); }
  passo(dt, hs) { if (!this.on) return; const P = this.P, C = this.rig; if (P.st !== 'livre' || P.pos.y < -.35 || P.G.cine || P.G.boss) { this.desce(1); return; } this.t += dt; const s = sin(P.yaw), c = cos(P.yaw); poseCavalo(C, { fwd: (P.rvx || 0) * s + (P.rvz || 0) * c, yaw: P.yaw, ground: P.ground, mont: 1 }, dt); C.finish(16, dt); C.mesh.position.copy(P.pos); C.mesh.rotation.y = P.yaw; const k = Math.floor(C.phase / Math.PI); if (k !== this.k && hs > 1 && P.ground) { this.k = k; play('passo'); fx.dust(P.pos.x - s * .5, P.pos.y, P.pos.z - c * .5, hs > 8 ? 4 : 1); } }
}
