import * as THREE from 'three';
import { clamp, clamp01, damp, dampA, wrapA, turnTo, lerp, TAU } from './util.js';
import { human, weaponMesh, poseHuman, CLIPS } from './rig.js';
import { groundAt, pushOut, heightAt, blocked, W } from './world.js';
import { I, rumble } from './input.js';
import { ITEMS } from './data.js';
import * as fx from './fx.js';
import { play } from './audio.js';

const LOOK = { pele: '#c98f68', camisa: '#5b7f86', manga: '#cbbd9d', calca: '#3d4a4e', bota: '#4a3526', cinto: '#7a5230', cabelo: '#2b2522', penteado: 'curto', cachecol: '#ffb43c', capa: '#a83a30', bracal: '#7a5230', lanterna: 1 };
export const WEAP = {
  espada: { v: 1, rg: 2.5, arc: 1.25, h: 'esmagar' }, lamina: { v: 1.06, rg: 2.8, arc: 1.3, h: 'esmagar' }, sabre: { v: 1.24, rg: 2.7, arc: 1.3, h: 'giro' },
  lanca: { v: .95, rg: 3.6, arc: .62, h: 'esmagar', c: ['estocada', 'estocada', 'giro'] }, machadao: { v: .74, rg: 2.8, arc: 1.4, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'] }, martelo: { v: .66, rg: 3, arc: 1.4, h: 'esmagar', c: ['corte1', 'corte2', 'esmagar'], wave: 1 },
};
const COMBO = [{ c: 'corte1', w: .13, s: .13, e: .3, m: 1, dir: 1 }, { c: 'corte2', w: .1, s: .13, e: .3, m: 1.05, dir: -1 }, { c: 'giro', w: .17, s: .24, e: .42, m: 1.55, full: 1, dir: 1 }];
export class Player {
  constructor(scene, G) {
    this.G = G; this.scene = scene; this.pos = new THREE.Vector3(7, 4, 15); this.vel = new THREE.Vector3(); this.yaw = Math.PI; this.st = 'livre'; this.t = 0; this.ground = true; this.r = .38;
    this.hp = 100; this.sta = 100; this.staWait = 0; this.combo = 0; this.comboT = 0; this.buf = null; this.bufT = 0; this.inv = 0; this.dodgeCd = 0; this.blockT = 9; this.blockGap = 9; this.stunT = 0; this.flinch = 0; this.lock = null; this.coyote = 0; this.stepD = 0; this.hitSet = new Set(); this.guardT = 0;
    this.cam = { yaw: Math.PI, pitch: .3, d: 6.4, cd: 6.4, x: 0, y: 0, z: 0 }; this.ghost = 0; this.build();
  }
  build() {
    const G = this.G, a = ITEMS[G.eq.corpo]; const look = { ...LOOK, ...(a ? a.look : {}) }; if (this.rig) this.rig.dispose();
    this.rig = human(look); this.scene.add(this.rig.mesh); this.tool = null; this.wield();
  }
  wield(k) { const G = this.G; const key = k || G.eq.arma; if (this.heldK === key && this.rig.held) return; this.heldK = key; const it = ITEMS[key]; const m = k === 'picareta' ? weaponMesh('picareta', G.count('picareta2') ? { l: '#eba06a', d: '#b86d3c' } : {}) : k === 'machado' ? weaponMesh('machado') : it ? weaponMesh(it.tipo, it.pal) : null; this.rig.hold(m); }
  get w() { return ITEMS[this.G.eq.arma]; }
  spend(n) { this.sta = Math.max(0, this.sta - n); this.staWait = .55; }
  want(a) { this.buf = a; this.bufT = .28; }
  aim(range = 5, cone = 1.3) { // escolhe para onde o golpe vai
    const P = this.pos; let best = null, bs = 1e9; if (this.lock && !this.lock.dead) return this.lock;
    const mv = Math.hypot(I.mx, I.my) > .3; const dir = mv ? this.moveYaw() : this.yaw;
    for (const e of this.G.enemies.list) { if (e.dead || e.hidden) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz) - e.r; if (d > range || Math.abs(e.pos.y - P.y) > 3.4) continue; const a = Math.abs(wrapA(Math.atan2(dx, dz) - dir)); if (a > cone && d > 2.2) continue; const s = d + a * 1.6; if (s < bs) { bs = s; best = e; } }
    return best;
  }
  moveYaw() { return this.cam.yaw + Math.atan2(-I.mx, -I.my); }
  nodeNear() { const P = this.pos; let b = null, bd = 2.7; for (const n of W.nodes) { if (!n.alive || n.type === 'planta') continue; const dx = n.x - P.x, dz = n.z - P.z; if (dx > 3 || dx < -3 || dz > 3 || dz < -3) continue; const d = Math.hypot(dx, dz) - (n.type === 'pedra' ? .5 * n.s : 0); if (d < bd && Math.abs(n.y - P.y) < 2.4) { bd = d; b = n; } } return b; }
  startAttack(heavy) {
    const w = this.w, W0 = WEAP[w ? w.tipo : 'espada']; const node = !heavy && !this.G.enemies.threat(this.pos, 9) ? this.nodeNear() : null;
    if (node) { this.gather(node); return; }
    if (this.sta < 4) { this.G.ui.lowSta(); return; }
    this.wield(); const tgt = this.aim(); this.hitSet.clear(); this.st = 'golpe'; this.t = 0; this.ph = 0; this.did = false; this.snd = false;
    if (heavy) { this.atk = { c: W0.h, w: .36 / W0.v, s: .15 / W0.v, e: .46 / W0.v, m: 2.3, heavy: 1, full: W0.h === 'giro', dir: 1 }; this.spend(22); this.combo = 0; }
    else { const i = this.comboT > 0 ? this.combo : 0, c = COMBO[i]; const clip = W0.c ? W0.c[i] : c.c; this.atk = { ...c, c: clip, w: c.w / W0.v, s: c.s / W0.v, e: c.e / W0.v, full: clip === 'giro', stab: clip === 'estocada', over: clip === 'esmagar' }; this.combo = (i + 1) % 3; this.spend(6); }
    if (tgt) { this.yaw = Math.atan2(tgt.pos.x - this.pos.x, tgt.pos.z - this.pos.z); const d = Math.hypot(tgt.pos.x - this.pos.x, tgt.pos.z - this.pos.z) - tgt.r; this.lungeV = clamp((d - W0.rg * .55) / (this.atk.w + this.atk.s), 0, heavy ? 9 : 11); }
    else { if (Math.hypot(I.mx, I.my) > .3) this.yaw = this.moveYaw(); this.lungeV = 3.4; }
  }
  gather(n) { this.st = 'coleta'; this.t = 0; this.ph = 0; this.did = false; this.node = n; this.yaw = Math.atan2(n.x - this.pos.x, n.z - this.pos.z); this.wield(n.type === 'arvore' ? 'machado' : 'picareta'); }
  startDodge() {
    const cost = 18 * (1 - this.G.st.dodge); if (this.dodgeCd > 0 || this.sta < 6) { if (this.sta < 6) this.G.ui.lowSta(); return false; }
    this.spend(cost); this.st = 'esquiva'; this.t = 0; this.dodgeCd = .5; const mv = Math.hypot(I.mx, I.my) > .25; this.back = !mv; this.dy = mv ? this.moveYaw() : this.yaw + Math.PI; if (mv) this.yaw = this.dy; play('esquiva'); fx.dust(this.pos.x, this.pos.y, this.pos.z, 5); return true;
  }
  // devolve 'esquiva' | 'aparo' | 'bloqueio' | 'dano'
  hurt(dmg, from, o = {}) {
    const G = this.G, P = this.pos; if (this.st === 'morto' || G.cine) return 'esquiva'; if (this.st === 'esquiva' && this.t < .36) { if (!this.dodged) { this.dodged = 1; fx.num(P.x, P.y + 2, P.z, 'Esquivou', 'word dim'); this.staWait = .1; } return 'esquiva'; }
    if (this.inv > 0) return 'esquiva';
    const fa = Math.atan2(from.x - P.x, from.z - P.z), front = Math.abs(wrapA(fa - this.yaw)) < 1.9; const hx = P.x + Math.sin(fa) * .6, hz = P.z + Math.cos(fa) * .6, hy = P.y + 1.2;
    if (this.st === 'bloqueio' && front) {
      const win = (this.spam ? .1 : .25) + G.st.parry;
      if (o.parry && this.blockT <= win) {
        this.sta = Math.min(G.st.sta, this.sta + 22); this.yaw = fa; fx.sparks(hx, hy, hz, ['#ffffff', '#fff1b8', '#ffd45e', '#8feae8'], 26); fx.slash(P.x, hy, P.z, fa, 1.9, { c: '#fff3c4', d: .3, pitch: Math.PI / 2 }); fx.num(P.x, P.y + 2.3, P.z, 'Aparo!', 'word parry'); play('parry'); rumble(.8, 160); G.slow(.12, .28); fx.FX.shake = .35; this.inv = .25; this.blockT = 9; this.parryT = .3; this.riposte = 1.6; G.ui.flash('parry'); G.event('aparo', from); return 'aparo';
      }
      const red = o.parry === 0 ? .45 : .8; const cost = dmg * (o.parry === 0 ? 1.5 : .95); this.spend(cost); play('bloqueio'); rumble(.4, 90); fx.sparks(hx, hy, hz, undefined, 8); this.push(fa + Math.PI, 5); fx.FX.shake = .2; this.damage(Math.max(1, dmg * (1 - red)), true);
      if (this.sta <= 0 && this.st !== 'morto') { this.st = 'tonto'; this.stunT = 1.1; play('quebra'); fx.num(P.x, P.y + 2.3, P.z, 'Guarda quebrada', 'word bad'); fx.sparks(hx, hy, hz, ['#d8433b', '#ff8a6b'], 16); }
      return 'bloqueio';
    }
    this.damage(dmg); if (this.st === 'morto') return 'dano'; const hyper = this.st === 'golpe' && this.atk.heavy; if (!hyper) { this.st = 'machucado'; this.stunT = dmg > 24 ? .5 : .32; } this.flinch = 1; this.inv = .55; this.push(fa + Math.PI, dmg > 24 ? 10 : 6); play('dano'); rumble(.7, 200); fx.FX.shake = dmg > 24 ? .7 : .4; fx.burst(hx, hy, hz, 8, { c: ['#d8433b', '#ff8a6b', '#f2ead8'], s: .1, sp: 4 }); G.slow(.05, .1); return 'dano';
  }
  damage(d, blk) { const G = this.G; d *= blk ? 1 : 100 / (100 + G.st.def * 4.2); d = Math.max(1, Math.round(d * G.diffDmg())); this.hp -= d; fx.num(this.pos.x, this.pos.y + 1.9, this.pos.z, '-' + d, 'me'); if (!blk) G.ui.flash('hurt'); if (this.hp <= 0) { this.hp = 0; this.die(); } }
  die() { this.st = 'morto'; this.t = 0; this.lock = null; play('morte'); this.G.onDeath(); }
  push(a, v) { this.vel.x += Math.sin(a) * v; this.vel.z += Math.cos(a) * v; }
  drink(k) { const G = this.G; if (this.st !== 'livre' && this.st !== 'bloqueio') return; if (!G.count(k)) { G.ui.toast(k === 'pocao' ? 'Sem poções. Descanse numa fogueira ou compre com a Mila.' : 'Sem comida. Asse cogumelos numa fogueira.', 'bad'); play('nao'); return; } if (this.hp >= G.st.hp && (k === 'pocao' || this.sta >= G.st.sta)) { G.ui.toast('Vida cheia.'); return; } this.st = 'beber'; this.t = 0; this.did = false; this.item = k; play('beber'); }
  toggleLock() { if (this.lock) { this.lock = null; return; } let b = null, bs = 1e9; const P = this.pos; for (const e of this.G.enemies.list) { if (e.dead || e.hidden) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz); if (d > 26) continue; const a = Math.abs(wrapA(Math.atan2(dx, dz) - (this.cam.yaw + Math.PI) - Math.PI)); const s = d + a * 9; if (s < bs) { bs = s; b = e; } } if (b) { this.lock = b; play('ui'); } }
  update(dt) {
    const G = this.G, P = this.pos, V = this.vel, H = I.hit; this.t += dt; this.dodgeCd -= dt; this.inv -= dt; this.comboT -= dt; this.bufT -= dt; this.blockT += dt; this.blockGap += dt; this.flinch = Math.max(0, this.flinch - dt * 4); this.parryT = Math.max(0, (this.parryT || 0) - dt); this.riposte = Math.max(0, (this.riposte || 0) - dt); this.guardT -= dt;
    const alive = this.st !== 'morto', free = alive && !G.cine;
    if (free) {
      if (H.atk) this.want('atk'); if (H.heavy) this.want('heavy'); if (H.dodge) this.want('dodge'); if (H.jump && !G.promptJump) this.want('jump'); if (H.block) { this.spam = this.blockGap < .45; this.blockGap = 0; this.bq = .16; } this.bq = (this.bq || 0) - dt;
      if (H.lock) this.toggleLock(); if (H.pot) this.drink('pocao'); if (H.food) this.drink('assado'); if (H.hotR) G.swapWeapon();
    }
    if (this.lock && (this.lock.dead || this.lock.hidden || Math.hypot(this.lock.pos.x - P.x, this.lock.pos.z - P.z) > 34)) { const was = this.lock; this.lock = null; if (was.dead && G.enemies.threat(P, 14)) this.toggleLock(); }
    const buf = this.bufT > 0 ? this.buf : null; const use = () => { this.buf = null; this.bufT = 0; };
    const mag = free ? Math.hypot(I.mx, I.my) : 0; let tx = 0, tz = 0, acc = 12; const spd = 1 + G.st.spd; const my = this.moveYaw(); this.running = false;
    const wet = P.y < -.25 ? .7 : 1;
    switch (this.st) {
      case 'livre': {
        if (buf === 'dodge' && this.startDodge()) { use(); break; } if (buf === 'jump' && this.coyote > 0) { use(); V.y = 8.8; this.ground = false; this.coyote = 0; play('pulo'); fx.dust(P.x, P.y, P.z, 4); }
        if ((buf === 'atk' || buf === 'heavy') && this.ground) { use(); this.startAttack(buf === 'heavy'); break; }
        if ((I.down.block || this.bq > 0) && this.ground && free) { this.enterBlock(); break; }
        const run = I.run && mag > .6 && this.sta > 1; this.running = run; if (run) { this.sta = Math.max(0, this.sta - 9 * dt); this.staWait = Math.max(this.staWait, .3); if (this.sta <= 0) G.ui.lowSta(); }
        const v = (run ? 8.4 : 5.3 * Math.min(1, mag * 1.1)) * spd * wet; tx = Math.sin(my) * v * (mag > .08 ? 1 : 0); tz = Math.cos(my) * v * (mag > .08 ? 1 : 0); acc = this.ground ? 13 : 4.5;
        if (mag > .08) { if (this.lock && !run) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 14, dt); else this.yaw = dampA(this.yaw, my, 13, dt); } else if (this.lock) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 12, dt);
        break;
      }
      case 'golpe': {
        const a = this.atk; let ph; if (this.t < a.w) ph = this.t / a.w; else if (this.t < a.w + a.s) ph = 1 + (this.t - a.w) / a.s; else ph = 2 + (this.t - a.w - a.s) / a.e; this.ph = ph; acc = 18;
        if (ph < 1.7) { tx = Math.sin(this.yaw) * this.lungeV; tz = Math.cos(this.yaw) * this.lungeV; }
        if (ph < .9 && this.lock) this.yaw = dampA(this.yaw, Math.atan2(this.lock.pos.x - P.x, this.lock.pos.z - P.z), 16, dt);
        if (ph > .85 && !this.snd) { this.snd = true; play(a.heavy ? 'pesado' : 'golpe'); const R = WEAP[this.w ? this.w.tipo : 'espada'].rg + .35; const over = a.c === 'esmagar'; const c = a.heavy ? '#ffd98a' : this.w && this.w.tipo === 'lamina' ? '#9ff6f4' : this.w && this.w.tipo === 'martelo' ? '#bdefff' : '#e6f4f2'; if (a.stab) fx.slash(P.x, P.y + 1.15, P.z, this.yaw, R, { c, d: .16, roll: 1.5 }); else fx.slash(P.x, P.y + 1.15, P.z, this.yaw, R, { c, d: a.full ? .3 : .2, dir: a.dir, roll: over ? 1.45 : a.dir * -.16, pitch: over ? 0 : .08 }); if (a.full) fx.slash(P.x, P.y + 1.1, P.z, this.yaw + Math.PI, R, { c, d: .32, dir: a.dir }); }
        if (ph >= 1 && ph < 2.15) this.sweep(a);
        if (ph >= 1.6 && !this.did && (a.c === 'esmagar')) { this.did = true; const x = P.x + Math.sin(this.yaw) * 1.7, z = P.z + Math.cos(this.yaw) * 1.7; fx.dust(x, P.y, z, 9); if (a.heavy) { fx.FX.shake = Math.max(fx.FX.shake, .25); play('queda'); if (this.w && this.w.tipo === 'martelo') G.enemies.wave(x, z, 5.4, this.w.dmg * .8 * G.st.dmg, '#bdefff'); } }
        const can = ph > (a.heavy ? 2.5 : 2.3); if (ph > 2.12 && buf === 'dodge' && this.startDodge()) { use(); break; } if (ph < .7 && buf === 'dodge' && this.startDodge()) { use(); break; } if (ph > 2.2 && (this.bq > 0 || I.down.block)) { this.comboT = .5; this.enterBlock(); break; }
        if (can && buf === 'atk') { this.comboT = .5; use(); this.startAttack(false); break; } if (can && buf === 'heavy') { use(); this.startAttack(true); break; } if (ph > 2.6 && mag > .3 || ph >= 3) { this.st = 'livre'; this.comboT = .45; } break;
      }
      case 'coleta': {
        const w = .24, s = .09, e = .26; this.ph = this.t < w ? this.t / w : this.t < w + s ? 1 + (this.t - w) / s : 2 + (this.t - w - s) / e; if (this.ph > 1.6 && !this.did) { this.did = true; G.hitNode(this.node); }
        if (this.ph > 2.1 && buf === 'dodge' && this.startDodge()) { use(); break; } if (this.ph > 2.3 && (I.down.atk || buf === 'atk')) { use(); this.startAttack(false); if (this.st === 'coleta') break; else break; } if (this.ph >= 3 || (this.ph > 2.3 && mag > .3)) this.st = 'livre'; break;
      }
      case 'esquiva': { const D = this.back ? .32 : .42; const k = clamp01(this.t / D); const v = (this.back ? 11 : 13.5) * (1 - k * k * .75) * spd; tx = Math.sin(this.dy) * v; tz = Math.cos(this.dy) * v; acc = 40; if (this.t >= D) { this.st = 'livre'; this.dodged = 0; } break; }
      case 'bloqueio': {
        const near = this.lock || G.enemies.nearestThreat(P, 7); if (near) this.yaw = dampA(this.yaw, Math.atan2(near.pos.x - P.x, near.pos.z - P.z), 20, dt); else if (mag > .2) this.yaw = dampA(this.yaw, my, 9, dt);
        const v = 2.4 * mag * spd; tx = Math.sin(my) * v; tz = Math.cos(my) * v; this.staWait = Math.max(this.staWait, .12); if (buf === 'dodge' && this.startDodge()) { use(); break; } if (buf === 'jump') use(); if (buf === 'atk' || buf === 'heavy') { use(); this.startAttack(buf === 'heavy'); break; } if (!I.down.block && this.t > .2) this.st = 'livre'; break;
      }
      case 'machucado': case 'tonto': this.stunT -= dt; acc = 6; if (this.st === 'machucado' && buf === 'dodge' && this.stunT < .16 && this.startDodge()) { use(); break; } if (this.stunT <= 0) this.st = 'livre'; break;
      case 'beber': { const v = 2.2 * mag; tx = Math.sin(my) * v; tz = Math.cos(my) * v; if (mag > .1) this.yaw = dampA(this.yaw, my, 8, dt); if (this.t > .5 && !this.did) { this.did = true; G.take(this.item, 1); if (this.item === 'pocao') this.hp = Math.min(G.st.hp, this.hp + Math.round(G.st.hp * .45)); else { this.hp = Math.min(G.st.hp, this.hp + 20); this.sta = G.st.sta; } play('cura'); fx.burst(P.x, P.y + 1, P.z, 14, { c: this.item === 'pocao' ? ['#ff8a6b', '#ffd45e'] : ['#5aa0ea', '#a9dfd6'], sp: 1.6, up: 3, g: -1, life: .9 }); } if (this.t > .85) this.st = 'livre'; break; }
      case 'morto': acc = 5; break;
    }
    if (G.cine && alive && this.st !== 'golpe') { tx = tz = 0; }
    this.staWait -= dt; if (this.staWait <= 0 && this.st !== 'golpe' && alive) this.sta = Math.min(G.st.sta, this.sta + (this.st === 'bloqueio' ? 13 : 32) * dt);
    V.x = damp(V.x, tx, acc, dt); V.z = damp(V.z, tz, acc, dt); V.y -= 25 * dt;
    this.moveBy(dt);
    // passos
    const hs = Math.hypot(V.x, V.z); if (this.ground && this.st === 'livre') { this.stepD += hs * dt; if (this.stepD > (this.running ? 2.7 : 2)) { this.stepD = 0; play('passo'); if (this.running) fx.dust(P.x, P.y, P.z, 2, P.y < .1 ? ['#a7d3d0', '#7fb6b5'] : undefined); if (P.y < 0) fx.burst(P.x, .1, P.z, 4, { c: ['#cfeeea', '#8fc7c4'], sp: 1.6, up: 2.4, s: .09, life: .4 }); } }
    this.pose(dt, hs);
  }
  enterBlock() { this.st = 'bloqueio'; this.t = 0; this.blockT = 0; this.bq = 0; this.wield(); }
  moveBy(dt) {
    const P = this.pos, V = this.vel; const ox = P.x, oz = P.z; const n = Math.max(1, Math.ceil(Math.hypot(V.x, V.z) * dt / .3)), h = dt / n;
    for (let i = 0; i < n; i++) { const bx = P.x, bz = P.z; P.x += V.x * h; P.z += V.z * h; pushOut(P, this.r); this.G.enemies.pushPlayer(P, this.r, this.st === 'esquiva'); if (groundAt(P.x, P.z, P.y) < -1.05) { if (groundAt(P.x, bz, P.y) >= -1.05) P.z = bz; else if (groundAt(bx, P.z, P.y) >= -1.05) P.x = bx; else { P.x = bx; P.z = bz; } } }
    P.y += V.y * dt; const g = groundAt(P.x, P.z, P.y); this.coyote -= dt;
    if (P.y <= g || (this.ground && V.y <= 0 && P.y - g < .5)) { if (!this.ground && V.y < -7) { play('queda'); fx.dust(P.x, g, P.z, 8); if (V.y < -19) { this.damage((-V.y - 18) * 4); fx.FX.shake = .5; } } P.y = this.ground && V.y <= 0 ? (g > P.y ? Math.min(g, P.y + 9 * dt + .02) : g) : g; if (P.y < g - .6) P.y = g; V.y = -1; this.ground = true; this.coyote = .12; } else this.ground = false;
    if (dt > 0) { this.rvx = (P.x - ox) / dt; this.rvz = (P.z - oz) / dt; }
  }
  sweep(a) {
    const G = this.G, P = this.pos, w = this.w, W0 = WEAP[w ? w.tipo : 'espada'];
    for (const e of G.enemies.list) {
      if (e.dead || e.hidden || this.hitSet.has(e)) continue; const dx = e.pos.x - P.x, dz = e.pos.z - P.z, d = Math.hypot(dx, dz) - e.r; if (d > W0.rg || e.pos.y - P.y > 2.6 || P.y - e.pos.y > 2.6 + e.r) continue;
      const an = Math.abs(wrapA(Math.atan2(dx, dz) - this.yaw)); if (!a.full && an > (a.over || a.c === 'esmagar' ? .85 : W0.arc) && d > .3) continue; this.hitSet.add(e);
      const st = e.stunned(), rip = this.riposte > 0 && st; let m = a.m * G.st.dmg * (.93 + Math.random() * .14) * (st ? 1.6 : 1); G.enemies.damage(e, (w ? w.dmg : 5) * m, { from: P, crit: st || a.m > 1.4, heavy: a.heavy, kb: a.heavy ? 7 : a.m > 1.4 ? 5 : 2.4 }); if (rip) fx.sparks(e.pos.x, e.pos.y + 1.2, e.pos.z, ['#ffd45e', '#fff'], 14); rumble(a.heavy ? .7 : .35, a.heavy ? 120 : 60); G.slow(.02, a.heavy || st ? .1 : .055); fx.FX.shake = Math.max(fx.FX.shake, a.heavy ? .4 : .16);
    }
  }
  pose(dt, hs) {
    const R = this.rig, V = this.vel, P = this.pos; const s = Math.sin(this.yaw), c = Math.cos(this.yaw); const act = this.st;
    const rx = this.rvx || 0, rz = this.rvz || 0; const guard = this.lock || this.G.enemies.threat(P, 12);
    const mv = act === 'livre' || act === 'bloqueio' || act === 'beber';
    poseHuman(R, { fwd: mv ? rx * s + rz * c : 0, side: mv ? rx * c - rz * s : 0, run: this.running, ground: this.ground || P.y - heightAt(P.x, P.z) < .15, vy: V.y, block: act === 'bloqueio', guard: guard && !this.running, stun: act === 'tonto', flinch: this.flinch, dead: act === 'morto', armed: 1, talk: 0, sit: this.sit }, dt);
    if (act === 'golpe') R.play(CLIPS[this.atk.c], this.ph); else if (act === 'coleta') R.play(this.node.type === 'arvore' ? CLIPS.cortarArvore : CLIPS.minerar, this.ph); else if (act === 'beber') R.play(CLIPS.beber, clamp(this.t / .3, 0, 3));
    if (act === 'esquiva') { const D = this.back ? .32 : .42, k = clamp01(this.t / D); if (this.back) { R.r('to', 24); R.r('lR', -30); R.r('lL', 20); R.p('ro', 0, -.12, 0); } else { const i = R.ix.sp; R.cur[i * 9] = k * TAU; R.tgt[i * 9] = k * TAU; R.p('ro', 0, -.42 * Math.sin(k * Math.PI), 0); R.r('to', 50); R.r('he', 30); R.r('lR', -100); R.r('sR', 120); R.r('lL', -100); R.r('sL', 120); R.r('aR', -70); R.r('aL', -70); } this.rolled = 1; } else if (this.rolled) { this.rolled = 0; R.cur[R.ix.sp * 9] = 0; }
    if (this.parryT > 0) { R.r('aR', -30, -60, 0); R.r('aL', 0, 30, 0); R.r('to', -10, -20, 0); }
    R.finish(act === 'esquiva' ? 30 : 16, dt); R.mesh.position.copy(P); R.mesh.rotation.y = this.yaw; R.mesh.visible = !(this.inv > 0 && this.st !== 'esquiva' && this.st !== 'bloqueio' && this.flinch <= 0 && (this.inv * 20 | 0) % 2 && this.parryT <= 0) && this.cam.cd > 1.3;
  }
  camera(cam, dt, time) {
    const C = this.cam, P = this.pos; const idleLook = Math.abs(I.lx) + Math.abs(I.ly) < .0004;
    C.yaw -= I.lx; C.pitch = clamp(C.pitch + I.ly, -.5, 1.25);
    let D = this.G.boss ? (this.G.boss.r > 1 ? 10.5 : 7.8) : 6.4; const mv = Math.hypot(I.mx, I.my);
    if (this.lock) { const L = this.lock.pos; const want = Math.atan2(L.x - P.x, L.z - P.z); if (idleLook) { C.yaw = dampA(C.yaw, want, 5, dt); C.pitch = damp(C.pitch, this.lock.c.boss ? .2 : .3, 3, dt); } }
    else if (idleLook && mv > .3 && I.dev !== 'kb') { C.yaw -= I.mx * dt * (this.running ? 1.15 : .8); if (Math.abs(C.pitch - .3) > .35) C.pitch = damp(C.pitch, .3, .8, dt); }
    const ty = P.y + 1.62; C.x = damp(C.x, P.x, 16, dt); C.z = damp(C.z, P.z, 16, dt); C.y = damp(C.y, ty, 11, dt); if (Math.hypot(C.x - P.x, C.z - P.z) > 12) { C.x = P.x; C.z = P.z; C.y = ty; }
    const cp = Math.cos(C.pitch), dx = -Math.sin(C.yaw) * cp, dz = -Math.cos(C.yaw) * cp, dy = Math.sin(C.pitch); let far = D; for (let i = 1; i <= 14; i++) { const k = D * i / 14; if (blocked(C.x + dx * k, C.y + dy * k, C.z + dz * k)) { far = Math.max(.9, k - .55); break; } }
    C.cd = far < C.cd ? damp(C.cd, far, 24, dt) : damp(C.cd, far, 4, dt); const sh = fx.FX.shake * fx.FX.shake * .5; const ox = Math.sin(time * 61) * sh, oy = Math.sin(time * 73 + 1) * sh; const side = C.cd > 3 ? .45 : 0; // leve desvio para o ombro
    cam.position.set(C.x + dx * C.cd + Math.cos(C.yaw) * -side + ox, C.y + dy * C.cd + oy, C.z + dz * C.cd + Math.sin(C.yaw) * side); const minY = heightAt(cam.position.x, cam.position.z) + .35; if (cam.position.y < minY) cam.position.y = minY;
    cam.lookAt(C.x + Math.cos(C.yaw) * -side + ox, C.y + .1 + oy, C.z + Math.sin(C.yaw) * side);
  }
}
