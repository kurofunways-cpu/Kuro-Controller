import * as THREE from 'three';
import { clamp, clamp01, damp, dampA, wrapA, turnTo, lerp, TAU } from './util.js';
import { human, weaponMesh, poseHuman, CLIPS } from './rig.js';
import { groundAt, pushOut, heightAt, blocked, regionBase, W } from './world.js';
import { ZONA } from './zonas.js';
import { I, rumble } from './input.js';
import { ITEMS } from './data.js';
import * as fx from './fx.js';
import { play } from './audio.js';

const LOOK = { pele: '#c98f68', camisa: '#5b7f86', manga: '#cbbd9d', calca: '#3d4a4e', bota: '#4a3526', cinto: '#7a5230', cabelo: '#2b2522', penteado: 'curto', cachecol: '#ffb43c', capa: '#a83a30', bracal: '#7a5230', lanterna: 1 };
export const WEAP = {
  espada: { v: 1, rg: 2.5, arc: 1.25, h: 'esmagar' }, lamina: { v: 1.06, rg: 2.8, arc: 1.3, h: 'esmagar' }, sabre: { v: 1.24, rg: 2.7, arc: 1.3, h: 'giro' },
  lanca: { v: .95, rg: 3.6, arc: .62, h: 'esmagar', c: ['estocada', 'estocada', 'giro'] }, machadao: { v: .74, rg: 2.8, arc: 1.4, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'] }, martelo: { v: .66, rg: 3, arc: 1.4, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'], wave: 1 },
};
Object.assign(WEAP, {
  adaga: { v: 1.6, rg: 2, arc: 1.25, h: 'giro', c: ['corte1', 'corte2', 'estocada'], mix: 1 }, espadao: { v: .76, rg: 3.2, arc: 1.5, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'] }, rapieira: { v: 1.4, rg: 3.3, arc: .6, h: 'estocada', c: ['estocada', 'estocada', 'corte2'], mix: 1 }, punho: { v: 1.75, rg: 2, arc: 1.2, h: 'chute', c: ['soco1', 'soco2', 'chute'] },
  clava: { v: .92, rg: 2.5, arc: 1.3, h: 'esmagar' }, clava2: { v: .95, rg: 2.5, arc: 1.3, h: 'esmagar' }, berrante: { v: 1, rg: 2.3, arc: 1.2, h: 'tocar' }, foice: { v: .86, rg: 3.3, arc: 1.7, h: 'giro', c: ['corte1', 'corte2', 'giro'] }, tridente: { v: 1, rg: 3.6, arc: .7, h: 'esmagar', c: ['estocada', 'estocada', 'giro'] }, martelo2: { v: .68, rg: 3, arc: 1.4, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'], wave: 1 }, pincel: { v: 1.08, rg: 2.9, arc: 1.3, h: 'giro', mag: 1 },
  arco: { tiro: 'flecha', v: 1, clip: 'arco', w: .3, s: .05, e: .24, V: 36, g: 3, hv: 2.1 }, cajado: { tiro: 'magia', v: 1, clip: 'cajado', w: .26, s: .06, e: .26, V: 19, g: 0, home: 5, hv: 2.2, mag: 1 }, pistola: { tiro: 'bala', v: 1, clip: 'tiro', w: .13, s: .05, e: .62, V: 52, g: 0, hv: 1.8 },
});
const COMBO = [{ c: 'corte1', w: .13, s: .13, e: .3, m: 1, dir: 1 }, { c: 'corte2', w: .1, s: .13, e: .3, m: 1.05, dir: -1 }, { c: 'giro', w: .17, s: .24, e: .42, m: 1.55, full: 1, dir: 1 }];
export class Player {
  constructor(scene, G) {
    this.G = G; this.scene = scene; this.pos = new THREE.Vector3(7, 4, 15); this.vel = new THREE.Vector3(); this.yaw = Math.PI; this.st = 'livre'; this.t = 0; this.ground = true; this.r = .38;
    this.hp = 100; this.heavyCd = 0; this.dodgeT = 1; this.heavyT = 3; this.guarda = 0; this.guardaW = 0; this.combo = 0; this.comboT = 0; this.buf = null; this.bufT = 0; this.inv = 0; this.dodgeCd = 0; this.blockT = 9; this.blockGap = 9; this.stunT = 0; this.flinch = 0; this.lock = null; this.coyote = 0; this.stepD = 0; this.hitSet = new Set(); this.guardT = 0; this.jumps = 0; this.buffs = {}; this.dots = []; this.bolhaT = 0; this.seis = 0; this.palhaN = 0; this.furiaN = 0; this.fila = []; this.fov = 0;
    this.cam = { yaw: Math.PI, pitch: .3, d: 6.4, cd: 6.4, x: 0, y: 0, z: 0 }; this.ghost = 0; this.build();
  }
  look(eq = this.G.eq) { let L = { ...LOOK }; const c = ITEMS[eq.corpo]; if (c) L = { ...L, ...c.look }; for (const k of ['a1', 'a2', 'a3']) { const a = eq[k] && ITEMS[eq[k]]; if (a && a.vis) L = { ...L, ...a.vis }; } if (this.G.s.semChapeu) L.hat = L.hat2 = L.capuz = L.elmo = null; return L; }
  build() { const o = this.rig; this.rig = human(this.look()); if (o) { this.rig.phase = o.phase; o.dispose(); } this.scene.add(this.rig.mesh); this.tool = null; this.wield(); }
  wield(k) { const G = this.G; const key = k || G.eq.arma; if (this.heldK === key && this.rig.held) return; this.heldK = key; const it = ITEMS[key]; const m = k === 'picareta' ? weaponMesh('picareta', G.count('picareta2') ? { l: '#eba06a', d: '#b86d3c' } : {}) : k === 'machado' ? weaponMesh('machado') : it ? weaponMesh(it.tipo, it.pal) : null; this.rig.hold(m); }
  get w() { return ITEMS[this.G.eq.arma]; }
  // nada de barra de energia: esquiva e golpe pesado têm um tempo de espera
  esperaEsquiva() { const S = this.G.st; return Math.max(.5, 1.05 * (1 - S.rec) * (1 - S.dodge)); }
  esperaPesado() { return Math.max(1.2, 3 * (1 - this.G.st.rec)); }
  gastaPesado() { this.heavyT = this.heavyCd = this.esperaPesado() + this.atk.w + this.atk.s; }
  want(a) { this.buf = a; this.bufT = .28; }
  tem(k) { return this.G.st.ef.has(k); }
  aim(range = 5, cone = 1.3) { // escolhe para onde o golpe vai
    const P = this.pos; let best = null, bs = 1e9; if (this.lock && !this.lock.dead) return this.lock;
    const mv = Math.hypot(I.mx, I.my) > .3; const dir = mv ? this.moveYaw() : this.yaw;
    for (const e of this.G.enemies.list) { if (e.dead || e.hidden || e.under) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz) - e.r; if (d > range || Math.abs(e.pos.y - P.y) > (range > 9 ? 9 : 3.4) || (e.c.fixed && range > 9 && d > 9)) continue; const a = Math.abs(wrapA(Math.atan2(dx, dz) - dir)); if (a > cone && d > 2.2) continue; const s = d + a * 1.6; if (s < bs) { bs = s; best = e; } }
    return best;
  }
  moveYaw() { return this.cam.yaw + Math.atan2(-I.mx, -I.my); }
  nodeNear() { const P = this.pos; let b = null, bd = 2.7; for (const n of W.nodes) { if (!n.alive || n.type === 'planta') continue; const dx = n.x - P.x, dz = n.z - P.z; if (dx > 3 || dx < -3 || dz > 3 || dz < -3) continue; const d = Math.hypot(dx, dz) - (n.type === 'pedra' ? .5 * n.s : 0); if (d < bd && Math.abs(n.y - P.y) < 2.4) { bd = d; b = n; } } return b; }
  startAttack(heavy) {
    const w = this.w, W0 = WEAP[w ? w.tipo : 'espada']; const node = !heavy && !this.G.enemies.threat(this.pos, 9) ? this.nodeNear() : null;
    if (node) { this.gather(node); return; }
    if (heavy && this.heavyCd > 0) { this.G.ui.espera('heavy'); return; }
    this.wield(); if (W0.tiro) { this.atirar(heavy, W0); return; } const V0 = W0.v * (this.buffs.rola > 0 ? 1.2 : 1) * (this.tem('lanca') && /lanca|tridente/.test(w.tipo) ? 1.15 : 1); const tgt = this.aim(); this.hitSet.clear(); this.st = 'golpe'; this.t = 0; this.ph = 0; this.did = false; this.snd = false;
    if (heavy) { this.atk = { c: W0.h, w: .36 / V0, s: .15 / V0, e: .46 / V0, m: W0.h === 'tocar' ? .4 : 2.3, heavy: 1, full: W0.h === 'giro' || W0.h === 'chute' || W0.h === 'tocar', stab: W0.h === 'estocada', dir: 1, horn: W0.h === 'tocar' }; if (this.atk.horn) play('berrante'); if (this.furiaN > 0) { const n = this.furiaN; this.furiaN = 0; this.fila.push({ t: .4, f: () => this.G.enemies.wave(this.pos.x, this.pos.z, 3 + n * .7, this.w.dmg * n * .4 * this.G.st.melee, '#ff7a2a', { fx: 'fogo' }) }); } this.gastaPesado(); this.combo = 0; }
    else { const i = this.comboT > 0 ? this.combo : 0, c = COMBO[i]; const clip = W0.c ? W0.c[i] : c.c; this.atk = { ...c, c: clip, w: c.w / V0, s: c.s / V0, e: c.e / V0, last: i === 2, full: clip === 'giro' || clip === 'chute', stab: clip === 'estocada', over: clip === 'esmagar' }; this.combo = (i + 1) % 3; }
    if (tgt) { this.yaw = Math.atan2(tgt.pos.x - this.pos.x, tgt.pos.z - this.pos.z); const d = Math.hypot(tgt.pos.x - this.pos.x, tgt.pos.z - this.pos.z) - tgt.r; this.lungeV = clamp((d - W0.rg * .55) / (this.atk.w + this.atk.s), 0, heavy ? 9 : 11); }
    else { if (Math.hypot(I.mx, I.my) > .3) this.yaw = this.moveYaw(); this.lungeV = 3.4; }
  }
  atirar(heavy, W0) { const tgt = this.aim(24, 1.1); this.hitSet.clear(); this.st = 'golpe'; this.t = 0; this.ph = 0; this.did = false; this.snd = false; const q = (this.buffs.rola > 0 ? 1.2 : 1) * (this.buffs.recarga > 0 && W0.tiro === 'bala' ? 1.45 : 1); this.atk = { c: W0.clip, w: W0.w * (heavy ? 1.7 : 1) / q, s: W0.s, e: W0.e * (heavy ? 1.3 : 1) / q, m: heavy ? W0.hv : 1, heavy, tiro: W0, tgt }; if (heavy) this.gastaPesado(); this.combo = 0; this.lungeV = 0; if (tgt) this.yaw = Math.atan2(tgt.pos.x - this.pos.x, tgt.pos.z - this.pos.z); else this.yaw = Math.hypot(I.mx, I.my) > .3 && !this.lock ? this.moveYaw() : this.cam.yaw; }
  soltar(a) { const G = this.G, P = this.pos, w = this.w, T = a.tiro, st = G.st; let n = 1, sp = .14; if (a.heavy && T.tiro === 'bala') n = 3; if (T.tiro === 'bala' && this.tem('leque')) n = Math.max(n, 3); if (this.tem('extra') && Math.random() < .25) n += 2; const mult = T.mag ? st.magia * (this.tem('fundo') && this.hp < st.hp * .35 ? 1.25 : 1) : st.dist; const x = P.x + Math.sin(this.yaw) * .7 - Math.cos(this.yaw) * .22, z = P.z + Math.cos(this.yaw) * .7 + Math.sin(this.yaw) * .22, y = P.y + 1.32; const t = a.tgt && !a.tgt.dead ? a.tgt : null; const d = t ? Math.hypot(t.pos.x - x, t.pos.z - z) : 14, ty = t ? t.pos.y + Math.min(t.alt * .55, 2.6) : y + Math.sin(-this.cam.pitch + .3) * 3, ba = t ? Math.atan2(t.pos.x - x, t.pos.z - z) : this.yaw, V = T.V, tt = d / V; const fxk = w.ef && /fogo|gelo|raio|veneno/.test(w.ef) ? w.ef : null, cor = T.tiro === 'magia' ? (w.pal.o || '#c9b0ff') : undefined;
    for (let i = 0; i < n; i++) { const an = ba + (i - (n - 1) / 2) * sp; G.enemies.shot({ proj: T.tiro, cor, x, y, z, vx: Math.sin(an) * V, vz: Math.cos(an) * V, vy: (ty - y) / tt + .5 * T.g * tt, g: T.g, dmg: w.dmg * a.m * mult * (n > 1 ? .62 : 1) * (a.heavy && T.tiro === 'flecha' ? 1.25 : 1), back: 1, jog: 1, homing: T.home || 0, alvo: t, life: 1.6, fura: T.tiro === 'flecha' && a.heavy, esc: a.heavy ? 1.8 : 1.1, area: a.heavy && T.tiro === 'magia' ? 3 * (this.tem('estouro') ? 1.5 : 1) : 0, heavy: a.heavy, fxk }); } play(T.tiro === 'bala' ? 'tiro' : T.tiro === 'magia' ? 'magia' : 'flecha'); fx.burst(x, y, z, T.tiro === 'bala' ? 10 : 5, { c: [cor || '#ffd45e', '#ffffff'], sp: 3, up: 1, s: .1, life: .25 }); rumble(.4, 60); if (T.tiro === 'bala') { fx.FX.shake = Math.max(fx.FX.shake, .22); this.vel.x -= Math.sin(this.yaw) * 3; this.vel.z -= Math.cos(this.yaw) * 3; } }
  // acerto de projétil do herói
  shotHit(e, s) { const w = this.w, dist = Math.hypot(e.pos.x - this.pos.x, e.pos.z - this.pos.z); let m = .93 + Math.random() * .14; if (w.tipo === 'pistola' && this.tem('perto') && dist < 6) m *= 1.25; if (w.tipo === 'pistola' && this.tem('recarga')) this.buff('recarga', 2); if (this.tem('palha') && ++this.palhaN >= 25) { this.palhaN = 0; this.escudo = Math.min(2, (this.escudo || 0) + 1); fx.num(this.pos.x, this.pos.y + 2.2, this.pos.z, 'Palha!', 'word dim'); } if (this.tem('atraso')) this.fila.push({ t: .9, f: () => { if (!e.dead) this.G.enemies.wave(e.pos.x, e.pos.z, 2.6 * (this.tem('estouro') ? 1.5 : 1), s.dmg * .5, '#7fe3e2'); } }); this.acertou(e, s.dmg * m, { heavy: s.heavy, dist: 1, kb: s.heavy ? 5 : 2 }); }
  buff(k, T) { this.buffs[k] = Math.max(this.buffs[k] || 0, T + (this.tem('dura') ? 2 : 0)); }
  // todo dano do herói passa por aqui: crítico, efeitos de roupa, acessório e arma
  acertou(e, d, o = {}) {
    const G = this.G, st = G.st, w = this.w, E = G.enemies, tonto = e.stunned(); let c = .05 + st.crit + (o.heavy && tonto && this.tem('palco') ? .5 : 0); let crit = tonto || Math.random() < c; if (w && w.tipo === 'adaga' && this.tem('seis') && !o.eco) { if (++this.seis > 6) { this.seis = 0; crit = true; d *= 1.5; } }
    if (crit) d *= 1.6; if ((e.c.mini || e.c.boss) && this.tem('gigante')) d *= 1.15; const h = G.s.day, noite = h < .22 || h > .8; if (this.tem('dia') && !noite) d *= 1.12; if (this.tem('lua') && noite) d *= 1.12; if (this.buffs.solar > 0) d *= 1.25; if (this.buffs.vinganca > 0) d *= 1.2; if (this.furiaN) d *= 1 + this.furiaN * .06; if (w && w.tipo === 'punho' && this.tem('punho')) d *= 1.2;
    E.damage(e, d, { from: this.pos, crit, heavy: o.heavy, kb: o.kb || 2.4 }); if (e.c.fixed) return; const T = 3 * (this.tem('feitico') ? 1.5 : 1), q = (k, p) => this.tem(k) && Math.random() < p; const por = (k, p) => { if (q(k, p)) E.status(e, k, Math.max(2, d * .16), T); }; por('fogo', .3); por('gelo', .3); por('veneno', .3); por('raio', .24); if (q('fogoAzul', .45)) E.status(e, 'azul', Math.max(3, d * .24), T); if (crit && this.tem('tinta')) { E.status(e, ['fogo', 'gelo', 'veneno', 'raio'][(Math.random() * 4) | 0], Math.max(2, d * .2), T); fx.burst(e.pos.x, e.pos.y + 1.4, e.pos.z, 12, { c: ['#e0463c', '#3f87d9', '#ffc93c', '#7fc48a', '#c07be0'], sp: 4, up: 4, s: .18 }); }
    if (crit && this.tem('vampiro')) this.cura(st.hp * .03, 1); if (this.tem('eco') && !o.eco) this.fila.push({ t: .32, f: () => { if (!e.dead) { fx.burst(e.pos.x, e.pos.y + 1.2, e.pos.z, 6, { c: ['#9fb8ff', '#5a6488'], sp: 3 }); E.damage(e, d * .25, { from: this.pos, eco: 1, kb: 1 }); } } }); if (w && w.tipo === 'adaga' && !o.eco && q('duplo', .18)) this.fila.push({ t: .1, f: () => { if (!e.dead) E.damage(e, d * .8, { from: this.pos, crit: 1, kb: 1 }); } });
  }
  cura(n, quieto) { const v = Math.round(n * (this.tem('curaMais') ? 1.3 : 1)); if (v <= 0 || this.hp >= this.G.st.hp) return; this.hp = Math.min(this.G.st.hp, this.hp + v); if (v > 1) fx.num(this.pos.x, this.pos.y + 2.1, this.pos.z, '+' + v, 'cura'); }
  // males que os inimigos passam
  mal(k, d) { if (!k || this.st === 'morto') return; if (k === 'veneno' && this.tem('antiveneno')) return; const T = 4 * (this.tem('resiste') ? .5 : 1); if (k === 'gelo') { this.frio = Math.max(this.frio || 0, T * .7); return; } if (k === 'raio') { this.dodgeCd = Math.max(this.dodgeCd, 1.3); this.dodgeT = Math.max(this.dodgeT, this.dodgeCd); fx.sparks(this.pos.x, this.pos.y + 1.2, this.pos.z, ['#ffe35e', '#ffffff'], 10); return; } const q = this.dots.find(x => x.k === k); if (q) q.t = T; else this.dots.push({ k, t: T, n: .8, d: Math.max(1, d * .1) }); this.G.ui.tip('mal_' + k, k === 'veneno' ? 'Você foi envenenado: perde vida por alguns segundos.' : 'Você está queimando: perde vida por alguns segundos.'); }
  gather(n) { this.st = 'coleta'; this.t = 0; this.ph = 0; this.did = false; this.node = n; this.yaw = Math.atan2(n.x - this.pos.x, n.z - this.pos.z); this.wield(n.type === 'arvore' ? 'machado' : 'picareta'); }
  startDodge() {
    if (this.dodgeCd > 0) return false;
    this.dodgeT = this.dodgeCd = this.esperaEsquiva(); this.G.ui.tip('espera', 'A esquiva e o golpe pesado precisam de um instante para voltar. O botão mostra quanto falta.'); if (this.tem('furia')) this.furiaN = Math.min(5, this.furiaN + 1); if (this.tem('rola')) this.buff('rola', 2.5); this.st = 'esquiva'; this.t = 0; const mv = Math.hypot(I.mx, I.my) > .25; this.back = !mv; this.dy = mv ? this.moveYaw() : this.yaw + Math.PI; if (mv) this.yaw = this.dy; play('esquiva'); fx.dust(this.pos.x, this.pos.y, this.pos.z, 5); return true;
  }
  // devolve 'esquiva' | 'aparo' | 'bloqueio' | 'dano'
  hurt(dmg, from, o = {}) {
    const G = this.G, P = this.pos; if (this.st === 'morto' || G.cine) return 'esquiva'; if (this.st === 'esquiva' && this.t < (this.tem('esquivaLonga') ? .54 : .36)) { if (!this.dodged) { this.dodged = 1; fx.num(P.x, P.y + 2, P.z, 'Esquivou', 'word dim'); } return 'esquiva'; }
    if (this.inv > 0) return 'esquiva'; if (this.st === 'golpe' && this.ph < 1 && this.tem('casca') && Math.random() < .3) { fx.num(P.x, P.y + 2.2, P.z, 'Casca', 'word dim'); this.inv = .3; return 'esquiva'; } if (this.escudo > 0 && !(this.st === 'bloqueio' && o.parry)) { this.escudo--; this.inv = .5; play('bolha'); fx.burst(P.x, P.y + 1.1, P.z, 20, { c: ['#a7f0c4', '#ffffff', '#9fe6ff'], sp: 5, up: 3, s: .14 }); fx.num(P.x, P.y + 2.2, P.z, 'Protegido', 'word dim'); return 'bloqueio'; }
    const fa = Math.atan2(from.x - P.x, from.z - P.z), front = Math.abs(wrapA(fa - this.yaw)) < 1.9; const hx = P.x + Math.sin(fa) * .6, hz = P.z + Math.cos(fa) * .6, hy = P.y + 1.2;
    if (this.st === 'bloqueio' && front) {
      const win = (this.spam ? .1 : .25) + G.st.parry;
      if (o.parry && this.blockT <= win) {
        this.dodgeCd = 0; this.heavyCd = Math.max(0, this.heavyCd - 1.5); this.guarda = Math.max(0, this.guarda - .5); this.yaw = fa; fx.sparks(hx, hy, hz, ['#ffffff', '#fff1b8', '#ffd45e', '#8feae8'], 26); fx.slash(P.x, hy, P.z, fa, 1.9, { c: '#fff3c4', d: .3, pitch: Math.PI / 2 }); fx.num(P.x, P.y + 2.3, P.z, 'Aparo!', 'word parry'); play('parry'); rumble(.8, 160); G.slow(.12, .28); fx.FX.shake = .35; this.inv = .25; this.blockT = 9; this.parryT = .3; this.riposte = 1.6; G.ui.flash('parry'); G.event('aparo', from); if (this.tem('neve')) this.buff('neve', 5); if (o.from && this.tem('espelho') && !o.from.dead) G.enemies.damage(o.from, dmg * 1.5 * G.st.dmg, { from: P, kb: 2 }); return 'aparo';
      }
      const red = o.parry === 0 ? .45 : .8; const cost = dmg * (o.parry === 0 ? 1.5 : .95) / ((52 + G.s.lvl * 7 + Math.max(0, G.st.def) * 1.4) * (this.tem('guarda') ? 2 : 1)); if (o.fx && Math.random() < .4) this.mal(o.fx, dmg); this.guarda += cost; this.guardaW = 1.1; play('bloqueio'); rumble(.4, 90); fx.sparks(hx, hy, hz, undefined, 8); this.push(fa + Math.PI, 5); fx.FX.shake = .2; this.damage(Math.max(1, dmg * (1 - red)), true);
      if (this.guarda >= 1 && this.st !== 'morto') { this.guarda = 0; this.st = 'tonto'; this.stunT = 1.1; play('quebra'); fx.num(P.x, P.y + 2.3, P.z, 'Guarda quebrada', 'word bad'); fx.sparks(hx, hy, hz, ['#d8433b', '#ff8a6b'], 16); }
      return 'bloqueio';
    }
    if (!front && this.tem('casco')) dmg *= .5; this.damage(dmg); if (this.st === 'morto') return 'dano'; this.mal(o.fx, dmg); if (dmg > 12 && this.tem('solar') && !(this.solarCd > 0)) { this.solarCd = 22; this.buff('solar', 7); this.dodgeCd = this.heavyCd = 0; fx.num(P.x, P.y + 2.4, P.z, 'Meio-dia!', 'word parry'); } if (this.tem('vinganca')) this.buff('vinganca', 5); const hyper = this.st === 'golpe' && this.atk.heavy; if (!hyper) { this.st = 'machucado'; this.stunT = dmg > 24 ? .5 : .32; } this.flinch = 1; this.inv = .55; this.push(fa + Math.PI, dmg > 24 ? 10 : 6); play('dano'); rumble(.7, 200); fx.FX.shake = dmg > 24 ? .7 : .4; fx.burst(hx, hy, hz, 8, { c: ['#d8433b', '#ff8a6b', '#f2ead8'], s: .1, sp: 4 }); G.slow(.05, .1); return 'dano';
  }
  damage(d, blk) { const G = this.G; if (!blk) { let D = G.st.def; if (this.tem('cerco')) { let n = 0; for (const e of G.enemies.list) if (!e.dead && !e.c.fixed && Math.hypot(e.pos.x - this.pos.x, e.pos.z - this.pos.z) < 8) n++; d *= 1 - Math.min(.2, n * .05); } if (this.buffs.neve > 0) d *= .8; d *= D >= 0 ? 100 / (100 + D * 3.6) : 1 - D * .03; } d = Math.max(1, Math.round(d * G.diffDmg())); this.hp -= d; fx.num(this.pos.x, this.pos.y + 1.9, this.pos.z, '-' + d, 'me'); if (!blk) G.ui.flash('hurt'); if (this.hp <= 0) { this.hp = 0; this.die(); } }
  die() { this.st = 'morto'; this.t = 0; this.lock = null; play('morte'); this.G.onDeath(); }
  push(a, v) { this.vel.x += Math.sin(a) * v; this.vel.z += Math.cos(a) * v; }
  drink(k) { const G = this.G; if (this.st !== 'livre' && this.st !== 'bloqueio') return; if (!G.count(k)) { G.ui.toast(k === 'pocao' ? 'Sem poções. Descanse numa fogueira ou compre com a Mila.' : 'Sem comida. Asse cogumelos numa fogueira.', 'bad'); play('nao'); return; } if (this.hp >= G.st.hp && k === 'pocao') { G.ui.toast('Vida cheia.'); return; } this.st = 'beber'; this.t = 0; this.did = false; this.item = k; play('beber'); }
  toggleLock() { if (this.lock) { this.lock = null; return; } let b = null, bs = 1e9; const P = this.pos; for (const e of this.G.enemies.list) { if (e.dead || e.hidden || e.under) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz); if (d > 28) continue; const a = Math.abs(wrapA(Math.atan2(dx, dz) - (this.cam.yaw + Math.PI) - Math.PI)); const s = d + a * 9; if (s < bs) { bs = s; b = e; } } if (b) { this.lock = b; play('ui'); } }
  update(dt) {
    const G = this.G, P = this.pos, V = this.vel, H = I.hit; this.t += dt; this.dodgeCd -= dt; this.inv -= dt; this.comboT -= dt; this.bufT -= dt; this.blockT += dt; this.blockGap += dt; this.flinch = Math.max(0, this.flinch - dt * 4); this.parryT = Math.max(0, (this.parryT || 0) - dt); this.riposte = Math.max(0, (this.riposte || 0) - dt); this.guardT -= dt; this.solarCd = (this.solarCd || 0) - dt; this.frio = Math.max(0, (this.frio || 0) - dt); for (const k in this.buffs) this.buffs[k] = Math.max(0, this.buffs[k] - dt);
    for (let i = this.fila.length - 1; i >= 0; i--) { const q = this.fila[i]; if ((q.t -= dt) <= 0) { this.fila.splice(i, 1); q.f(); } }
    if (this.st !== 'morto') { if (G.st.reg && this.hp < G.st.hp) this.hp = Math.min(G.st.hp, this.hp + G.st.reg * dt); if (this.tem('bolha')) { this.bolhaT += dt; if (this.bolhaT > 15) { this.bolhaT = 0; if (!(this.escudo > 0)) { this.escudo = 1; play('bolha'); fx.burst(P.x, P.y + 1, P.z, 14, { c: ['#a7f0c4', '#9fe6ff'], sp: 2, up: 3, g: -1, life: .8 }); } } } for (let i = this.dots.length - 1; i >= 0; i--) { const q = this.dots[i]; q.t -= dt; q.n -= dt; if (Math.random() < dt * 14) fx.part(P.x + (Math.random() - .5) * .7, P.y + .4 + Math.random() * 1.2, P.z + (Math.random() - .5) * .7, { c: q.k === 'veneno' ? '#a8e05a' : '#ff9a3c', s: .11, vy: 1.3, g: -1, life: .5 }); if (q.n <= 0) { q.n = .8; this.hp = Math.max(1, this.hp - Math.max(1, Math.round(q.d * G.diffDmg()))); G.ui.flash('hurt'); } if (q.t <= 0) this.dots.splice(i, 1); } const zn = P.x > 1000 ? regionBase(P.x, P.z) : null; if (zn && ZONA[zn] && ZONA[zn].lava && P.y < .35 && this.ground) { this.lavaT = (this.lavaT || 0) - dt; if (this.lavaT <= 0) { this.lavaT = .5; this.damage(9 + G.s.lvl); this.mal('fogo', 30); fx.burst(P.x, P.y + .3, P.z, 10, { c: ['#ff9a3c', '#ffd45e'], sp: 3, up: 5 }); play('dano'); if (this.st !== 'morto') { this.vel.y = 7; this.ground = false; } } } }
    const alive = this.st !== 'morto', free = alive && !G.cine;
    if (free) {
      if (H.atk) this.want('atk'); if (H.heavy) this.want('heavy'); if (H.dodge) { this.want('dodge'); if (this.dodgeCd > .28) G.ui.espera('dodge'); } if (H.jump && !G.promptJump) this.want('jump'); if (H.block) { this.spam = this.blockGap < .45; this.blockGap = 0; this.bq = .16; } this.bq = (this.bq || 0) - dt;
      if (H.lock) this.toggleLock(); if (H.pot) this.drink('pocao'); if (H.food) this.drink('assado'); if (H.hotR) G.swapWeapon();
    }
    if (this.lock && (this.lock.dead || this.lock.hidden || Math.hypot(this.lock.pos.x - P.x, this.lock.pos.z - P.z) > 34)) { const was = this.lock; this.lock = null; if (was.dead && G.enemies.threat(P, 14)) this.toggleLock(); }
    const buf = this.bufT > 0 ? this.buf : null; const use = () => { this.buf = null; this.bufT = 0; };
    const mag = free ? Math.hypot(I.mx, I.my) : 0; let tx = 0, tz = 0, acc = 12; const hora = G.s.day, spd = (1 + G.st.spd + (this.tem('noite') && (hora < .22 || hora > .8) ? .25 : 0) + (this.buffs.rola > 0 || this.buffs.solar > 0 ? .15 : 0) + (this.buffs.pressa > 0 ? .15 : 0)) * (this.frio > 0 ? .62 : 1); const my = this.moveYaw(); this.running = false;
    const wet = P.y < -.25 ? .7 : 1;
    switch (this.st) {
      case 'livre': {
        if (buf === 'dodge' && this.startDodge()) { use(); break; } if (buf === 'jump' && this.coyote > 0) { use(); V.y = 8.9; this.ground = false; this.coyote = 0; this.jumps = G.st.pulo; this.corta = 1; play('pulo'); fx.dust(P.x, P.y, P.z, 5); } else if (buf === 'jump' && !this.ground && this.jumps > 0) { use(); this.jumps--; V.y = 8.4; this.corta = 1; this.giroAr = .42; play('pulo'); fx.burst(P.x, P.y + .1, P.z, 12, { c: ['#ffffff', '#cfe4e2'], sp: 3, up: -1, s: .14, g: 0, life: .4 }); }
        if (this.corta && !this.ground && V.y > 3.4 && !I.down.jump) { V.y *= .55; this.corta = 0; }
        if ((buf === 'atk' || buf === 'heavy') && this.ground) { use(); this.startAttack(buf === 'heavy'); break; }
        if ((I.down.block || this.bq > 0) && this.ground && free) { this.enterBlock(); break; }
        const run = I.run && mag > .6; this.running = run;
        const v = (run ? 8.6 : 5.4 * Math.min(1, mag * mag * .35 + mag * .72)) * spd * wet; const cur = Math.hypot(V.x, V.z), vir = Math.abs(wrapA(my - this.yaw)); const dirv = run && cur > 5 && !this.lock ? this.yaw : my; tx = Math.sin(dirv) * v * (mag > .08 ? 1 : 0); tz = Math.cos(dirv) * v * (mag > .08 ? 1 : 0); acc = this.ground ? (mag < .08 ? (cur > 6 ? 7 : 12) : v > cur + 1 ? 8.5 : 12) : 3.6; if (this.ground && cur > 6.4 && ((mag < .08 && !this.skid) || (mag > .5 && vir > 2.1 && !this.skid))) { this.skid = .32; play('derrapa'); fx.dust(P.x, P.y, P.z, 7); } this.skid = Math.max(0, (this.skid || 0) - dt); if (this.skid > 0 && Math.random() < dt * 40) fx.dust(P.x, P.y, P.z, 1);
        if (mag > .08) { if (this.lock && !run) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 14, dt); else this.yaw = dampA(this.yaw, my, run ? 7.5 : 12, dt); } else if (this.lock) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 12, dt);
        break;
      }
      case 'golpe': {
        const a = this.atk; let ph; if (this.t < a.w) ph = this.t / a.w; else if (this.t < a.w + a.s) ph = 1 + (this.t - a.w) / a.s; else ph = 2 + (this.t - a.w - a.s) / a.e; this.ph = ph; acc = 18;
        if (a.tiro) { const v = 3.1 * mag * spd; tx = Math.sin(my) * v; tz = Math.cos(my) * v; if (ph < 1 && a.tgt && !a.tgt.dead) this.yaw = dampA(this.yaw, Math.atan2(a.tgt.pos.x - P.x, a.tgt.pos.z - P.z), 16, dt); if (ph >= 1 && !this.did) { this.did = true; this.soltar(a); } } else if (ph < 1.7) { tx = Math.sin(this.yaw) * this.lungeV; tz = Math.cos(this.yaw) * this.lungeV; }
        if (ph < .9 && this.lock) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 16, dt);
        if (ph > .85 && !this.snd && !a.tiro) { this.snd = true; play(a.heavy ? 'pesado' : 'golpe'); const R = WEAP[this.w ? this.w.tipo : 'espada'].rg + .35; const over = a.c === 'esmagar'; const c = a.heavy ? '#ffd98a' : this.w && this.w.tipo === 'lamina' ? '#9ff6f4' : this.w && this.w.tipo === 'martelo' ? '#bdefff' : '#e6f4f2'; if (a.stab) fx.slash(P.x, P.y + 1.15, P.z, this.yaw, R, { c, d: .16, roll: 1.5 }); else fx.slash(P.x, P.y + 1.15, P.z, this.yaw, R, { c, d: a.full ? .3 : .2, dir: a.dir, roll: over ? 1.45 : a.dir * -.16, pitch: over ? 0 : .08 }); if (a.full) fx.slash(P.x, P.y + 1.1, P.z, this.yaw + Math.PI, R, { c, d: .32, dir: a.dir }); }
        if (ph >= 1 && ph < 2.15 && !a.tiro) this.sweep(a); if (ph >= 1.2 && a.horn && !this.did) { this.did = true; G.enemies.wave(P.x, P.z, 6.5, this.w.dmg * 1.4 * G.st.melee, '#ffe9a8', { stun: 1.6 }); } if (ph >= 1.5 && a.heavy && !a.sino && this.tem('sinos')) { a.sino = 1; for (let i = 0; i < 3; i++) { const an = this.yaw + (i - 1) * .9; G.enemies.shot({ proj: 'magia', cor: '#ffd45e', x: P.x, y: P.y + 1.6, z: P.z, vx: Math.sin(an) * 9, vy: 3, vz: Math.cos(an) * 9, dmg: this.w.dmg * .6 * G.st.dmg, back: 1, jog: 1, homing: 4, life: 2.4 }); } play('magia'); }
        if (ph >= 1.6 && !this.did && (a.c === 'esmagar')) { this.did = true; const x = P.x + Math.sin(this.yaw) * 1.7, z = P.z + Math.cos(this.yaw) * 1.7; fx.dust(x, P.y, z, 9); if (a.heavy) { fx.FX.shake = Math.max(fx.FX.shake, .25); play('queda'); if (this.w && /martelo/.test(this.w.tipo)) G.enemies.wave(x, z, 5.4 * (this.tem('estouro') ? 1.4 : 1), this.w.dmg * .8 * G.st.melee, this.w.tipo === 'martelo' ? '#bdefff' : '#d8d2c0'); } }
        const can = ph > (a.heavy ? 2.5 : 2.3); if (ph > 2.12 && buf === 'dodge' && this.startDodge()) { use(); break; } if (ph < .7 && buf === 'dodge' && this.startDodge()) { use(); break; } if ((ph > 2.2 && (this.bq > 0 || I.down.block)) || (ph < .75 && this.bq > 0)) { this.comboT = .5; this.enterBlock(); break; }
        if (can && buf === 'atk') { this.comboT = .5; use(); this.startAttack(false); break; } if (can && buf === 'heavy') { use(); this.startAttack(true); break; } if (ph > 2.6 && mag > .3 || ph >= 3) { this.st = 'livre'; this.comboT = .45; } break;
      }
      case 'coleta': {
        const w = .24, s = .09, e = .26; this.ph = this.t < w ? this.t / w : this.t < w + s ? 1 + (this.t - w) / s : 2 + (this.t - w - s) / e; if (this.ph > 1.6 && !this.did) { this.did = true; G.hitNode(this.node); }
        if (this.ph > 2.1 && buf === 'dodge' && this.startDodge()) { use(); break; } if (this.ph > 2.3 && (I.down.atk || buf === 'atk')) { use(); this.startAttack(false); if (this.st === 'coleta') break; else break; } if (this.ph >= 3 || (this.ph > 2.3 && mag > .3)) this.st = 'livre'; break;
      }
      case 'esquiva': { const D = (this.back ? .32 : .42) * (this.tem('esquivaLonga') ? 1.3 : 1); const k = clamp01(this.t / D); const v = (this.back ? 11 : 13.5) * (1 - k * k * .75) * spd; tx = Math.sin(this.dy) * v; tz = Math.cos(this.dy) * v; acc = 40; if (this.t >= D) { this.st = 'livre'; this.dodged = 0; } break; }
      case 'bloqueio': {
        const near = this.lock || G.enemies.nearestThreat(P, 7); if (near) this.yaw = dampA(this.yaw, Math.atan2(near.pos.x - P.x, near.pos.z - P.z), 20, dt); else if (mag > .2) this.yaw = dampA(this.yaw, my, 9, dt);
        const v = 2.4 * mag * spd; tx = Math.sin(my) * v; tz = Math.cos(my) * v; if (buf === 'dodge' && this.startDodge()) { use(); break; } if (buf === 'jump') use(); if (buf === 'atk' || buf === 'heavy') { use(); this.startAttack(buf === 'heavy'); break; } if (!I.down.block && this.t > .2) this.st = 'livre'; break;
      }
      case 'machucado': case 'tonto': this.stunT -= dt; acc = 6; if (this.st === 'machucado' && buf === 'dodge' && this.stunT < .16 && this.startDodge()) { use(); break; } if (this.stunT <= 0) this.st = 'livre'; break;
      case 'beber': { const v = 2.2 * mag; tx = Math.sin(my) * v; tz = Math.cos(my) * v; if (mag > .1) this.yaw = dampA(this.yaw, my, 8, dt); if (this.t > .5 && !this.did) { this.did = true; G.take(this.item, 1); if (this.item === 'pocao') this.cura(G.st.hp * .45); else { this.cura(20); this.buff('pressa', 10); } play('cura'); fx.burst(P.x, P.y + 1, P.z, 14, { c: this.item === 'pocao' ? ['#ff8a6b', '#ffd45e'] : ['#5aa0ea', '#a9dfd6'], sp: 1.6, up: 3, g: -1, life: .9 }); } if (this.t > .85) this.st = 'livre'; break; }
      case 'morto': acc = 5; break;
    }
    if (G.cine && alive && this.st !== 'golpe') { tx = tz = 0; }
    this.heavyCd = Math.max(0, this.heavyCd - dt); if ((this.guardaW -= dt) <= 0) this.guarda = Math.max(0, this.guarda - (this.st === 'bloqueio' ? .12 : .4) * dt);
    V.x = damp(V.x, tx, acc, dt); V.z = damp(V.z, tz, acc, dt); V.y -= (this.tem('pluma') && V.y < 0 ? 13 : V.y < 0 ? 29 : 24) * dt; if (this.tem('pluma') && V.y < -9) V.y = -9;
    this.moveBy(dt);
    const hs = Math.hypot(V.x, V.z); this.fov = damp(this.fov, this.running && hs > 6 ? 7 : this.st === 'esquiva' ? 5 : 0, 5, dt);
    this.pose(dt, hs); const pe = this.rig.step; if (pe && this.ground && (this.st === 'livre' || this.st === 'bloqueio')) { play('passo'); const fxx = P.x + Math.cos(this.yaw) * .16 * -pe, fzz = P.z - Math.sin(this.yaw) * .16 * -pe; if (P.y < 0) fx.burst(P.x, .1, P.z, 5, { c: ['#cfeeea', '#8fc7c4'], sp: 1.8, up: 2.6, s: .09, life: .4 }); else if (this.running) fx.dust(fxx, P.y, fzz, 3); else if (hs > 3) fx.dust(fxx, P.y, fzz, 1); } if (this.running && hs > 7 && Math.random() < dt * 14) fx.part(P.x + (Math.random() - .5), P.y + .5 + Math.random() * 1.4, P.z + (Math.random() - .5), { c: '#ffffff', s: .05, g: 0, life: .25, vx: -V.x * .3, vz: -V.z * .3 });
  }
  enterBlock() { this.st = 'bloqueio'; this.t = 0; this.blockT = 0; this.bq = 0; this.wield(); }
  moveBy(dt) {
    const P = this.pos, V = this.vel; const ox = P.x, oz = P.z; const n = Math.max(1, Math.ceil(Math.hypot(V.x, V.z) * dt / .3)), h = dt / n;
    for (let i = 0; i < n; i++) { const bx = P.x, bz = P.z; P.x += V.x * h; P.z += V.z * h; pushOut(P, this.r); this.G.enemies.pushPlayer(P, this.r, this.st === 'esquiva'); if (groundAt(P.x, P.z, P.y) < -1.05) { if (groundAt(P.x, bz, P.y) >= -1.05) P.z = bz; else if (groundAt(bx, P.z, P.y) >= -1.05) P.x = bx; else { P.x = bx; P.z = bz; } } }
    P.y += V.y * dt; const g = groundAt(P.x, P.z, P.y); this.coyote -= dt;
    if (P.y <= g || (this.ground && V.y <= 0 && P.y - g < .5)) { if (!this.ground && V.y < -7) { play('queda'); fx.dust(P.x, g, P.z, 8); if (V.y < -19 && !this.tem('pluma')) { this.damage((-V.y - 18) * 4); fx.FX.shake = .5; } else if (V.y < -13) fx.FX.shake = Math.max(fx.FX.shake, .2); } P.y = this.ground && V.y <= 0 ? (g > P.y ? Math.min(g, P.y + 9 * dt + .02) : g) : g; if (P.y < g - .6) P.y = g; V.y = -1; this.ground = true; this.coyote = .12; this.jumps = this.G.st.pulo; } else this.ground = false;
    if (dt > 0) { this.rvx = (P.x - ox) / dt; this.rvz = (P.z - oz) / dt; }
  }
  sweep(a) {
    const G = this.G, P = this.pos, w = this.w, W0 = WEAP[w ? w.tipo : 'espada'];
    for (const e of G.enemies.list) {
      if (e.dead || e.hidden || e.under || this.hitSet.has(e)) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz) - e.r; if (d > W0.rg || e.pos.y - P.y > 2.6 || P.y - e.pos.y > Math.max(2.6, e.alt)) continue;
      const an = Math.abs(wrapA(Math.atan2(dx, dz) - this.yaw)); if (!a.full && an > (a.over || a.c === 'esmagar' ? .85 : W0.arc) && d > .3) continue; this.hitSet.add(e);
      const st = e.stunned(), rip = this.riposte > 0 && st, T = G.st; let base = W0.mag ? T.magia : W0.mix ? (T.melee + T.dist) / 2 : T.melee; let m = a.m * base * (.93 + Math.random() * .14) * (a.last && this.tem('final') ? 1.5 : 1); this.acertou(e, (w ? w.dmg : 5) * m, { heavy: a.heavy, kb: a.heavy ? 7 : a.m > 1.4 ? 5 : 2.4 }); if (rip) fx.sparks(e.pos.x, e.pos.y + 1.2, e.pos.z, ['#ffd45e', '#fff'], 14); rumble(a.heavy ? .7 : .35, a.heavy ? 120 : 60); G.slow(.02, a.heavy || st ? .1 : .055); fx.FX.shake = Math.max(fx.FX.shake, a.heavy ? .4 : .16);
    }
  }
  pose(dt, hs) {
    const R = this.rig, V = this.vel, P = this.pos; const s = Math.sin(this.yaw), c = Math.cos(this.yaw); const act = this.st;
    const rx = this.rvx || 0, rz = this.rvz || 0; const guard = this.lock || this.G.enemies.threat(P, 12);
    const mv = act === 'livre' || act === 'bloqueio' || act === 'beber';
    poseHuman(R, { fwd: mv ? rx * s + rz * c : 0, side: mv ? rx * c - rz * s : 0, run: this.running, ground: this.ground || P.y - heightAt(P.x, P.z) < .15, vy: V.y, block: act === 'bloqueio', guard: guard && !this.running, stun: act === 'tonto', flinch: this.flinch, dead: act === 'morto', armed: !this.punho(), talk: 0, sit: this.sit, yaw: this.yaw, look: this.olhar(dt), tired: act === 'livre' && this.hp < this.G.st.hp * .28 ? .85 : 0 }, dt); if (this.giroAr > 0) { this.giroAr -= dt; const i = R.ix.sp, k = 1 - Math.max(0, this.giroAr) / .42; R.cur[i * 9] = R.tgt[i * 9] = k * TAU; R.r('lR', -80); R.r('sR', 100); R.r('lL', -80); R.r('sL', 100); if (this.giroAr <= 0) R.cur[i * 9] = 0; }
    if (act === 'golpe') R.play(CLIPS[this.atk.c], this.ph); else if (act === 'coleta') R.play(this.node.type === 'arvore' ? CLIPS.cortarArvore : CLIPS.minerar, this.ph); else if (act === 'beber') R.play(CLIPS.beber, clamp(this.t / .3, 0, 3));
    if (act === 'esquiva') { const D = (this.back ? .32 : .42) * (this.tem('esquivaLonga') ? 1.3 : 1), k = clamp01(this.t / D); if (this.back) { R.r('to', 24); R.r('lR', -30); R.r('lL', 20); R.p('ro', 0, -.12, 0); } else { const i = R.ix.sp; R.cur[i * 9] = k * TAU; R.tgt[i * 9] = k * TAU; R.p('ro', 0, -.42 * Math.sin(k * Math.PI), 0); R.r('to', 50); R.r('he', 30); R.r('lR', -100); R.r('sR', 120); R.r('lL', -100); R.r('sL', 120); R.r('aR', -70); R.r('aL', -70); } this.rolled = 1; } else if (this.rolled) { this.rolled = 0; R.cur[R.ix.sp * 9] = 0; }
    if (this.parryT > 0) { R.r('aR', -30, -60, 0); R.r('aL', 0, 30, 0); R.r('to', -10, -20, 0); }
    R.finish(act === 'esquiva' ? 30 : 16, dt); R.mesh.position.copy(P); R.mesh.rotation.y = this.yaw; R.mesh.visible = !(this.inv > 0 && this.st !== 'esquiva' && this.st !== 'bloqueio' && this.flinch <= 0 && (this.inv * 20 | 0) % 2 && this.parryT <= 0) && this.cam.cd > 1.3;
  }
  punho() { const w = this.w; return w && w.tipo === 'punho'; }
  // a cabeça acompanha o que interessa: alvo, inimigo, morador ou a câmera
  olhar() { const P = this.pos, G = this.G; let T = this.lock && !this.lock.dead ? this.lock.pos : null, y = 1.2; if (!T) { const e = G.enemies.nearestThreat(P, 14); if (e) T = e.pos; } if (!T && G.prompt && G.prompt.x !== undefined) T = G.prompt; if (T) { const d = Math.hypot(T.x - P.x, T.z - P.z); if (d < .3) return null; const a = wrapA(Math.atan2(T.x - P.x, T.z - P.z) - this.yaw); if (Math.abs(a) < 1.9) return [a, clamp(-(T.y - P.y) / Math.max(3, d) * .4, -.4, .3)]; } if (this.st === 'livre' && Math.hypot(I.mx, I.my) < .1) { const a = wrapA(this.cam.yaw - this.yaw); if (Math.abs(a) < 1.5 && Math.abs(a) > .3) return [a * .7, 0]; } return null; }
  camera(cam, dt, time) {
    const C = this.cam, P = this.pos; const idleLook = Math.abs(I.lx) + Math.abs(I.ly) < .0004;
    C.yaw -= I.lx; C.pitch = clamp(C.pitch + I.ly, -.5, 1.25);
    const chefe = this.G.boss || this.G.enemies.miniE; let D = chefe ? (chefe.r > 1 || chefe.alt > 4 ? 10.5 : 7.8) : 6.4 + this.fov * .06; const mv = Math.hypot(I.mx, I.my);
    if (this.lock) { const L = this.lock.pos; const want = Math.atan2(L.x - P.x, L.z - P.z); if (idleLook) { C.yaw = dampA(C.yaw, want, 5, dt); C.pitch = damp(C.pitch, this.lock.alt > 3 ? .16 : .3, 3, dt); } }
    else if (idleLook && mv > .3 && I.dev !== 'kb') { C.yaw -= I.mx * dt * (this.running ? 1.15 : .8); if (Math.abs(C.pitch - .3) > .35) C.pitch = damp(C.pitch, .3, .8, dt); }
    const ty = P.y + 1.62; C.x = damp(C.x, P.x, 16, dt); C.z = damp(C.z, P.z, 16, dt); C.y = damp(C.y, ty, 11, dt); if (Math.hypot(C.x - P.x, C.z - P.z) > 12) { C.x = P.x; C.z = P.z; C.y = ty; }
    const cp = Math.cos(C.pitch), dx = -Math.sin(C.yaw) * cp, dz = -Math.cos(C.yaw) * cp, dy = Math.sin(C.pitch); let far = D; for (let i = 1; i <= 14; i++) { const k = D * i / 14; if (blocked(C.x + dx * k, C.y + dy * k, C.z + dz * k)) { far = Math.max(.9, k - .55); break; } }
    C.cd = far < C.cd ? damp(C.cd, far, 24, dt) : damp(C.cd, far, 4, dt); const sh = fx.FX.shake * fx.FX.shake * .5; const ox = Math.sin(time * 61) * sh, oy = Math.sin(time * 73 + 1) * sh; const side = C.cd > 3 ? .45 : 0; // leve desvio para o ombro
    const f0 = cam.fovBase || (cam.fovBase = cam.fov), f1 = cam.fovBase + this.fov; if (Math.abs(cam.fov - f1) > .04) { cam.fov = f1; cam.updateProjectionMatrix(); }
    cam.position.set(C.x + dx * C.cd + Math.cos(C.yaw) * -side + ox, C.y + dy * C.cd + oy, C.z + dz * C.cd + Math.sin(C.yaw) * side); const minY = heightAt(cam.position.x, cam.position.z) + .35; if (cam.position.y < minY) cam.position.y = minY;
    cam.lookAt(C.x + Math.cos(C.yaw) * -side + ox, C.y + .1 + oy, C.z + Math.sin(C.yaw) * side);
  }
}
