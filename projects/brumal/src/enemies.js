import * as THREE from 'three';
import { clamp, clamp01, damp, dampA, wrapA, turnTo, lerp, pick, rand, TAU } from './util.js';
import { human, golem, wolf, slime, dummy, weaponMesh, poseHuman, poseGolem, poseWolf, poseSlime, CLIPS } from './rig.js';
import { groundAt, pushOut, heightAt, W, PLACES } from './world.js';
import { ENEMIES } from './data.js';
import * as fx from './fx.js';
import { play as snd } from './audio.js';

const THIEF = [
  { pele: '#c48f68', camisa: '#5a3b38', calca: '#3a3532', capuz: '#7c3f38', mascara: '#23292e', cinto: '#a8443a', cabelo: '#2b2522', bravo: 1, bandoleira: '#3a2d28' },
  { pele: '#a8704a', camisa: '#4b4f45', calca: '#33302c', capuz: '#4a4f3c', mascara: '#7c3f38', cinto: '#3a2d28', cabelo: '#2b2522', bravo: 1 },
  { pele: '#d9a47c', camisa: '#6a5238', calca: '#3a3532', capuz: '#33383c', mascara: '#33383c', cinto: '#d9a441', cabelo: '#2b2522', bravo: 1, bandoleira: '#7c3f38' },
];
const mk = {
  ladrao: i => { const r = human({ ...THIEF[i % 3], key: 'lad' + i % 3, scale: 1 + (i % 5) * .02 }); r.hold(weaponMesh('adaga')); return r; },
  atirador: i => { const r = human({ ...THIEF[(i + 1) % 3], capuz: null, penteado: 'curto', mascara: '#a8443a', camisa: '#6b6f4a', key: 'ati', scale: .97 }); r.hold(weaponMesh('pedra')); return r; },
  bruto: () => { const r = human({ pele: '#b9805a', camisa: '#4a3a34', calca: '#33302c', penteado: 'careca', cabelo: '#2b2522', barba: '#3a2a22', mascara: null, ombro: '#6b4a30', bracal: '#3a2d28', peito: '#6b4a30', friso: '#a8443a', bravo: 1, key: 'bru', scale: 1.28 }); r.hold(weaponMesh('clava')); return r; },
  gosma: (i, s) => slime({ key: s.big ? 'gosB' : 'gos', scale: s.big ? 1.5 : 1, pal: s.big ? ['#5a8f9e', '#93c7d0'] : undefined }),
  pedregulho: (i, s) => golem(s.gelo ? { key: 'pedG', pal: ['#86b0c6', '#6f9bb3', '#a7cbd9', '#9ff2ff'], musgo: '#eef6f8' } : { key: 'ped' }),
  lobo: () => wolf({ key: 'lobo' }),
  barao: () => { const r = human({ pele: '#23272b', camisa: '#46536a', manga: '#55637c', calca: '#343f52', bota: '#23272b', cinto: '#d9a441', cabelo: '#1c2024', bico: 1, semOlho: 1, capa: '#2f3a50', capaPonta: '#55637c', ombro: '#2a3346', peito: '#5a6880', friso: '#ffcf4a', luva: '#d99a2e', cachecol: '#7a3b52', key: 'bar', scale: 1.42 }); r.hold(weaponMesh('sabre', { g: '#d9a441' })); return r; },
  colosso: () => golem({ key: 'col', scale: 2.5, espinhos: 1, pal: ['#86b0c6', '#6f9bb3', '#a7cbd9', '#9ff2ff'], musgo: '#eef6f8' }),
  boneco: () => dummy(false), giratorio: () => dummy(true),
};
const poser = { gosma: poseSlime, pedregulho: poseGolem, colosso: poseGolem, lobo: poseWolf };
let uid = 1;
export class Enemies {
  constructor(scene, G) { this.scene = scene; this.G = G; this.list = []; this.spawns = W.spawns.map((s, i) => ({ ...s, i, dead: 0, e: null })); this.shots = []; this.spk = []; this.chk = 0; this.shotMesh = weaponMesh('pedra'); W.dummies.forEach(([x, z]) => this.spawns.push({ type: 'boneco', x, z, i: 900 + x, dead: 0, ry: Math.PI })); this.spawns.push({ type: 'giratorio', x: W.spinner[0], z: W.spinner[1], i: 950, dead: 0 }); }
  make(sp) {
    const c = ENEMIES[sp.type], rig = mk[sp.type](sp.i || 0, sp); const e = { id: uid++, type: sp.type, kind: c.kind || sp.type, c, rig, sp, pos: new THREE.Vector3(sp.x, 0, sp.z), vel: new THREE.Vector3(), home: [sp.x, sp.z], yaw: sp.ry ?? Math.random() * TAU, hp: c.hp * (sp.big ? 2 : 1), max: c.hp * (sp.big ? 2 : 1), r: c.r * (sp.big ? 1.4 : 1), st: 'ocioso', t: 0, cd: rand(.2, 1), poise: 0, flinch: 0, rate: 1, stunT: 0, showT: 0, side: Math.random() < .5 ? 1 : -1, wt: rand(1, 4), wx: sp.x, wz: sp.z, vy: 0, stunned() { return this.st === 'tonto'; } };
    e.pos.y = groundAt(sp.x, sp.z, 60, 0); if (e.pos.y > heightAt(sp.x, sp.z) + 1.5) e.pos.y = heightAt(sp.x, sp.z); pushOut(e.pos, e.r); this.scene.add(rig.mesh); this.list.push(e); sp.e = e; return e;
  }
  remove(e) { e.rig.dispose(); if (e.sp) e.sp.e = null; const i = this.list.indexOf(e); if (i >= 0) this.list.splice(i, 1); }
  resetAll() { for (const e of [...this.list]) this.remove(e); for (const s of this.spawns) { s.dead = 0; if (s.temp) s.gone = 1; } this.spawns = this.spawns.filter(s => !s.gone); this.shots.forEach(s => s.m.removeFromParent()); this.shots = []; this.spk.forEach(s => s.m && s.m.removeFromParent()); this.spk = []; }
  threat(P, d) { for (const e of this.list) if (!e.dead && !e.c.fixed && (e.st === 'caça' || e.st === 'golpe' || e.st === 'tonto') && Math.hypot(e.pos.x - P.x, e.pos.z - P.z) < d + e.r) return e; return null; }
  nearestThreat(P, d) { let b = null, bs = d; for (const e of this.list) { if (e.dead || e.hidden || (e.c.fixed && !e.c.atk.length)) continue; let k = Math.hypot(e.pos.x - P.x, e.pos.z - P.z) - e.r; if (e.st === 'golpe') k -= 3; if (k < bs && (e.st !== 'ocioso' || e.c.fixed)) { bs = k; b = e; } } return b; }
  pushPlayer(P, r, soft) { for (const e of this.list) { if (e.dead || e.hidden || e.air) continue; if (Math.abs(P.y - e.pos.y) > 2.2 + e.r) continue; const dx = P.x - e.pos.x, dz = P.z - e.pos.z, d = Math.hypot(dx, dz), R = (e.r + r) * (soft ? .4 : .95); if (d < R && d > .001) { P.x = e.pos.x + dx / d * R; P.z = e.pos.z + dz / d * R; } } }
  stream(dt) {
    if ((this.chk -= dt) > 0) return; this.chk = .5; const P = this.G.player.pos, now = this.G.time;
    for (const s of this.spawns) { const d = Math.hypot(s.x - P.x, s.z - P.z); if (s.dead) { if (now - s.dead > 170 && d > 48 && !s.temp) s.dead = 0; continue; } if (!s.e && d < 72 && !s.gone) this.make(s); else if (s.e && !s.e.dead && d > 96 && Math.hypot(s.e.pos.x - P.x, s.e.pos.z - P.z) > 90 && !s.e.c.boss) this.remove(s.e); }
  }
  alert(e) { if (e.st === 'ocioso' || e.st === 'volta') { e.st = 'caça'; e.cd = Math.max(e.cd, .45); fx.num(e.pos.x, e.pos.y + 2.3 * (e.c.sc || 1), e.pos.z, '!', 'word alert'); if (e.kind === 'ladrao' || e.type === 'lobo') for (const o of this.list) if (o !== e && !o.dead && o.st === 'ocioso' && o.kind === e.kind && Math.hypot(o.pos.x - e.pos.x, o.pos.z - e.pos.z) < 9) { o.st = 'caça'; o.cd = rand(.7, 1.6); } if (e.type === 'lobo') snd('uivo', e.pos.x, e.pos.z, this.G.player.pos); } }
  damage(e, d, o = {}) {
    const G = this.G; if (e.dead) return; d = Math.round(d); const fixed = e.c.fixed; if (!fixed) e.hp -= d; e.showT = 4; e.rig.flashC.set(e.type === 'gosma' ? '#cfffd0' : '#ffffff'); e.rig.flash = 1; e.flinch = 1; G.dps(d);
    const sc = e.rig.scale, hy = e.pos.y + 1.2 * sc; fx.num(e.pos.x, hy + .7 * sc, e.pos.z, d, o.crit ? 'crit' : ''); snd(o.crit ? 'critico' : 'acerto', e.pos.x, e.pos.z, G.player.pos);
    const a = o.from ? Math.atan2(e.pos.x - o.from.x, e.pos.z - o.from.z) : 0; const cc = { gosma: ['#6fae7a', '#a7dba0'], pedregulho: ['#a4957e', '#776a59', '#ffb43c'], lobo: ['#eef4f5', '#9fb3bd'], colosso: ['#cfeaf2', '#86b0c6', '#9ff2ff'], barao: ['#1c2024', '#3a4148', '#ffcf4a'], boneco: ['#d8b970', '#c9a75c'], giratorio: ['#d8b970', '#7a5334'] }[e.type] || ['#f2ead8', '#d8433b', '#ffb43c'];
    fx.burst(e.pos.x - Math.sin(a) * e.r * .6, hy, e.pos.z - Math.cos(a) * e.r * .6, o.crit ? 14 : 8, { c: cc, sp: 5, up: 3, dx: Math.sin(a) * 2, dz: Math.cos(a) * 2, s: .12 });
    if (fixed) { e.wob = 1; return; } this.alert(e);
    if (!e.c.boss) { e.vel.x += Math.sin(a) * (o.kb || 2) / (e.c.poise > 3 ? 2.5 : 1); e.vel.z += Math.cos(a) * (o.kb || 2) / (e.c.poise > 3 ? 2.5 : 1); e.poise += o.heavy ? 3 : o.crit ? 2 : 1; if (e.poise > e.c.poise && e.st !== 'tonto') { e.poise = 0; if (!(e.st === 'golpe' && e.ph >= 1 && e.ph < 2)) { this.cancel(e); e.st = 'dor'; e.t = 0; e.cd = Math.max(e.cd, .35); } } }
    if (e.hp <= 0) this.kill(e); else if (e.c.boss && !e.p2 && e.hp < e.max * .5) this.phase2(e);
  }
  phase2(e) { e.p2 = 1; this.cancel(e); e.st = 'rugido'; e.t = 0; e.rate = 1.2; snd('rugido'); fx.FX.shake = .7; this.G.ui.toast(e.type === 'barao' ? 'O Barão chamou ajuda!' : 'O gelo do Colosso rachou. Ele está furioso!', 'bad'); if (e.type === 'barao') for (const s of [-1, 1]) { const a = e.yaw + s * 1.9; const sp = { type: 'ladrao', x: e.pos.x + Math.sin(a) * 6, z: e.pos.z + Math.cos(a) * 6, i: 700 + s, temp: 1, dead: 0 }; this.spawns.push(sp); const k = this.make(sp); k.st = 'caça'; k.cd = 1.4; fx.burst(k.pos.x, k.pos.y + 1, k.pos.z, 14, { c: ['#3a4148', '#1c2024'], s: .2 }); } }
  cancel(e) { fx.endTele(e.tele); e.tele = null; e.air = 0; e.atk = null; e.squash = undefined; }
  stun(e, T = 1.5) { if (e.dead) return; this.cancel(e); e.st = 'tonto'; e.t = 0; e.stunT = T; e.showT = 4; e.poise = 0; }
  kill(e) {
    const G = this.G, c = e.c; e.dead = 1; e.hp = 0; e.t = 0; this.cancel(e); e.sp.dead = G.time || 1; const m = e.sp.big ? 2 : 1;
    const gold = Math.round(rand(c.gold[0], c.gold[1]) * m); const got = {}; if (gold) got.lascas = gold; for (const [k, p, n] of c.drop) if (Math.random() < p) got[k] = (got[k] || 0) + (n > 1 && !c.boss ? 1 + (Math.random() * n | 0) : n) * (k === 'gosma' ? m : 1);
    fx.orb(e.pos.x, e.pos.y + 1, e.pos.z, '#ffd45e', c.boss ? 18 : 5); G.gain(got, c.boss); G.xp(c.xp * m); G.event('morte', e); if (c.boss) { G.slow(1.1, .22); fx.FX.shake = .9; snd('rugido'); fx.burst(e.pos.x, e.pos.y + 2, e.pos.z, 50, { c: e.type === 'barao' ? ['#1c2024', '#3a4148', '#ffcf4a'] : ['#cfeaf2', '#86b0c6', '#9ff2ff'], sp: 9, up: 9, s: .3, life: 1.4 }); G.bossDown(e); }
  }
  wave(x, z, r, dmg, c) { fx.circle(x, z, r, .3, c); fx.burst(x, heightAt(x, z) + .3, z, 24, { c: [c, '#ffffff'], sp: 9, up: 4, s: .2, life: .6 }); snd('impacto'); fx.FX.shake = .6; for (const e of this.list) if (!e.dead && !e.hidden && Math.hypot(e.pos.x - x, e.pos.z - z) < r + e.r) this.damage(e, dmg, { from: { x, z }, heavy: 1, kb: 6 }); }
  shoot(e, tgt, sp, dmg) { const m = this.shotMesh.clone(); this.scene.add(m); const x = e.pos.x + Math.sin(e.yaw) * .6, z = e.pos.z + Math.cos(e.yaw) * .6, y = e.pos.y + 1.6, d = Math.hypot(tgt.x - x, tgt.z - z), t = d / sp; m.scale.setScalar(1.3); this.shots.push({ m, x, y, z, vx: (tgt.x - x) / t, vz: (tgt.z - z) / t, vy: (tgt.y + 1.1 - y) / t + 4.5 * t, g: 9, t: 0, dmg, owner: e }); }
  tickShots(dt) {
    const pl = this.G.player, P = pl.pos;
    for (let i = this.shots.length - 1; i >= 0; i--) {
      const s = this.shots[i]; s.t += dt; s.vy -= s.g * dt; s.x += s.vx * dt; s.y += s.vy * dt; s.z += s.vz * dt; s.m.position.set(s.x, s.y, s.z); s.m.rotation.x += dt * 12; s.m.rotation.y += dt * 7; let end = s.t > 4 || s.y < groundAt(s.x, s.z, s.y, .1);
      if (!s.back) { if (Math.hypot(P.x - s.x, P.z - s.z) < .62 && s.y > P.y - .1 && s.y < P.y + 2) { const r = pl.hurt(s.dmg, { x: s.x - s.vx, z: s.z - s.vz }, { parry: 1, shot: 1 }); if (r === 'aparo') { s.back = 1; s.t = 0; const o = s.owner, d = Math.max(1, Math.hypot(o.pos.x - s.x, o.pos.z - s.z)), t = d / 24; s.vx = (o.pos.x - s.x) / t; s.vz = (o.pos.z - s.z) / t; s.vy = (o.pos.y + 1.1 - s.y) / t + 4.5 * t; } else if (r !== 'esquiva') end = true; } }
      else for (const e of this.list) if (!e.dead && Math.hypot(e.pos.x - s.x, e.pos.z - s.z) < e.r + .5 && Math.abs(e.pos.y + 1 - s.y) < 1.6) { this.damage(e, s.dmg * 3.2 * this.G.st.dmg, { from: P, crit: 1, heavy: 1, kb: 6 }); end = true; break; }
      if (end) { fx.burst(s.x, s.y, s.z, 6, { c: ['#8b8a80', '#a8a79c'], sp: 3 }); s.m.removeFromParent(); this.shots.splice(i, 1); }
    }
    for (let i = this.spk.length - 1; i >= 0; i--) { const s = this.spk[i]; s.t -= dt; if (s.t > 0) continue; if (!s.done) { s.done = 1; const y = heightAt(s.x, s.z); const m = this.spike(); m.position.set(s.x, y - 1.6, s.z); m.rotation.y = Math.random() * 6; this.scene.add(m); s.m = m; s.y = y; snd('impacto', s.x, s.z, P); fx.burst(s.x, y + .4, s.z, 8, { c: ['#cfeaf2', '#ffffff'], sp: 4, up: 5, s: .18 }); if (Math.hypot(P.x - s.x, P.z - s.z) < 1.9 && P.y < y + 1.6) pl.hurt(s.dmg, { x: s.x, z: s.z }, { parry: 0 }); } s.m.position.y = s.y + (s.t > -.12 ? -1.6 - s.t / .12 * 1.6 : s.t > -.9 ? 0 : -(-.9 - s.t) * 6); if (s.t < -1.4) { s.m.removeFromParent(); this.spk.splice(i, 1); } }
  }
  spike() { if (!this._sp) { const r = new THREE.Mesh(new THREE.ConeGeometry(.75, 3, 4), new THREE.MeshLambertMaterial({ color: '#cfeaf2', emissive: '#2c6a7a', emissiveIntensity: .5, flatShading: true })); r.geometry.translate(0, 1.4, 0); this._sp = r; } return this._sp.clone(); }
  update(dt) {
    this.stream(dt); this.tickShots(dt); const G = this.G, pl = G.player, P = pl.pos, alive = pl.st !== 'morto' && !G.cine; let tokens = 0; for (const e of this.list) if (e.st === 'golpe') tokens++;
    for (let i = this.list.length - 1; i >= 0; i--) {
      const e = this.list[i], c = e.c; e.t += dt; e.cd -= dt * e.rate; e.showT -= dt; e.flinch = Math.max(0, e.flinch - dt * 5); const dx = P.x - e.pos.x, dz = P.z - e.pos.z, d = Math.hypot(dx, dz), to = Math.atan2(dx, dz);
      if (e.dead) { this.pose(e, dt, 0, 0); if (e.t > (c.boss ? 2.6 : 1.5)) { fx.burst(e.pos.x, e.pos.y + .4, e.pos.z, c.boss ? 40 : 12, { c: ['#9fc4c4', '#cfe4e2', '#ffffff'], sp: 2.4 * (c.sc || 1), up: 3, g: -2, life: 1, s: .15 * (c.sc || 1) }); this.remove(e); } continue; }
      if (e.hidden) { e.rig.mesh.visible = false; continue; } e.rig.mesh.visible = d < 90;
      if (c.fixed) { this.fixed(e, dt, d, to, alive); continue; }
      let vx = 0, vz = 0, acc = 9; const S = c.sp * (e.rate > 1 ? 1.12 : 1);
      const go = (a, v) => { vx = Math.sin(a) * v; vz = Math.cos(a) * v; };
      switch (e.st) {
        case 'ocioso': { if (alive && d < c.aggro && Math.abs(P.y - e.pos.y) < 7 && (!c.boss || G.boss === e)) { this.alert(e); break; } if ((e.wt -= dt) < 0) { e.wt = rand(2, 6); const a = Math.random() * TAU, q = Math.random() * 5; e.wx = e.home[0] + Math.sin(a) * q; e.wz = e.home[1] + Math.cos(a) * q; } const wx = e.wx - e.pos.x, wz = e.wz - e.pos.z; if (Math.hypot(wx, wz) > .7 && !c.boss) { const a = Math.atan2(wx, wz); e.yaw = dampA(e.yaw, a, 4, dt); go(a, S * .32); } break; }
        case 'volta': { const hx = e.home[0] - e.pos.x, hz = e.home[1] - e.pos.z; if (Math.hypot(hx, hz) < 2) { e.st = 'ocioso'; e.hp = e.max; break; } if (alive && d < c.aggro * .6) { this.alert(e); break; } const a = Math.atan2(hx, hz); e.yaw = dampA(e.yaw, a, 6, dt); go(a, S); break; }
        case 'caça': {
          if (!alive) { if (!c.boss) e.st = 'volta'; break; } const hd = Math.hypot(e.pos.x - e.home[0], e.pos.z - e.home[1]); if (!c.boss && ((hd > 42 && d > 12) || d > 34)) { e.st = 'volta'; break; }
          e.yaw = dampA(e.yaw, to, c.boss ? 6 : 8, dt); const dd = d - pl.r; if (e.back > 0) { e.back -= dt; go(to + Math.PI, 10); acc = 16; break; }
          if (e.cd <= 0 && (tokens < 2 || c.boss) && Math.abs(P.y - e.pos.y) < 3.4) { const opt = c.atk.filter(a => !a.chain && dd <= a.rg + (a.lunge ? 1.2 : 0) + (c.boss ? 0 : 0) && dd >= (a.min || 0) && a.id !== (c.atk.length > 2 ? e.lastA : '')); if (opt.length) { this.begin(e, pick(opt)); tokens++; break; } }
          const keep = c.keep || 0, near = e.type === 'colosso' ? 4 : 1.7 * (c.sc || 1) + e.r * .4; if (keep) { if (dd < keep - 3) go(to + Math.PI, S * .8); else if (dd > keep + 3) go(to, S); else go(to + Math.PI / 2 * e.side, S * .35); }
          else if (e.cd > .25 && !c.boss && dd < 5.5 && dd > 2) { go(to + Math.PI / 2 * e.side * (dd < 3.4 ? 1.25 : .9), S * .45); if (Math.random() < dt * .35) e.side *= -1; } else if (dd > near) go(to, S * (dd > 7 ? 1 : .85)); else if (dd < near * .6 && !c.boss) go(to + Math.PI, S * .4); break;
        }
        case 'golpe': [vx, vz, acc] = this.strike(e, dt, d, to, P, pl); break;
        case 'dor': if (e.t > .38) e.st = 'caça'; acc = 5; break;
        case 'tonto': acc = 6; if (e.t > e.stunT) { e.st = 'caça'; e.cd = c.boss ? .5 : .7; } if (Math.random() < dt * 9) { const a = this.G.time * 6 + Math.random(); fx.part(e.pos.x + Math.sin(a) * .5 * (c.sc || 1), e.pos.y + 2.15 * e.rig.scale * (e.type === 'gosma' || e.type === 'lobo' ? .7 : 1), e.pos.z + Math.cos(a) * .5 * (c.sc || 1), { c: '#ffd45e', s: .13, g: 0, life: .4 }); } break;
        case 'rugido': if (e.t > 1.3) { e.st = 'caça'; e.cd = .2; } if (e.t < .9 && Math.random() < .5) fx.FX.shake = Math.max(fx.FX.shake, .4); break;
      }
      if (c.hop && (vx || vz) && e.st !== 'golpe') { const k = (this.G.time * 1.5 + e.id * .37) % 1; e.hopY = Math.max(0, Math.sin((k - .3) / .7 * Math.PI)) * .7 * (k > .3 ? 1 : 0); const m = k > .3 ? 1.5 : 0; vx *= m; vz *= m; e.squash = k < .3 ? .72 : 1.12; acc = 20; } else if (c.hop) { e.hopY = damp(e.hopY || 0, 0, 14, dt); if (e.st !== 'golpe') e.squash = undefined; }
      e.vel.x = damp(e.vel.x, vx, acc, dt); e.vel.z = damp(e.vel.z, vz, acc, dt); const ox = e.pos.x, oz = e.pos.z; e.pos.x += e.vel.x * dt; e.pos.z += e.vel.z * dt; const py = e.pos.y;
      if (!e.air) { pushOut(e.pos, Math.min(e.r, 1.6)); if (groundAt(e.pos.x, e.pos.z, e.pos.y) < -.5) { e.pos.x = ox; e.pos.z = oz; } for (const o of this.list) if (o !== e && !o.dead && !o.air && !o.hidden) { const ax = e.pos.x - o.pos.x, az = e.pos.z - o.pos.z, q = Math.hypot(ax, az), r = e.r + o.r + .1; if (q < r && q > .001) { const k = (r - q) * .5 / q; e.pos.x += ax * k; e.pos.z += az * k; } } const g = groundAt(e.pos.x, e.pos.z, e.pos.y + .3); e.pos.y = g > e.pos.y ? damp(e.pos.y, g, 16, dt) : Math.max(g, e.pos.y - 12 * dt); }
      this.pose(e, dt, (e.pos.x - ox) / dt, (e.pos.z - oz) / dt);
    }
  }
  begin(e, a) {
    e.st = 'golpe'; e.t = 0; e.atk = a; e.hit = false; e.sw = 0; e.hitR = null; e.cue = false; e.ph = 0; if (!a.chain) e.lastA = a.id; e.fired = 0; const P = this.G.player.pos; e.tx = P.x; e.tz = P.z; const rt = e.rate;
    if (a.area && !a.jump) { const o = a.off || 0; e.tele = fx.circle(e.pos.x + Math.sin(e.yaw) * o * 1, e.pos.z + Math.cos(e.yaw) * o, a.area, (a.w + a.s) / rt, '#ff4a34'); }
    if (a.dash) { e.tele = fx.line(e.pos.x, e.pos.z, e.yaw, 14, 2.4, a.w / rt, '#ffb43c'); snd('perigo', e.pos.x, e.pos.z, P); } if (a.jump) snd('perigo', e.pos.x, e.pos.z, P); if (a.leap && e.type === 'gosma') snd('gosma', e.pos.x, e.pos.z, P);
    if (a.spikes) { snd('rugido'); }
  }
  cue(e, a) { e.cue = true; const v = new THREE.Vector3(); const b = e.rig.ix.we !== undefined ? 'we' : e.rig.ix.he !== undefined ? 'he' : e.rig.ix.sp !== undefined ? 'sp' : 'tp'; e.rig.boneWorld(b, v); const ok = a.parry; fx.burst(v.x, v.y + .1, v.z, 7, { c: ok ? ['#fff3b0', '#ffc93c'] : ['#ff4a34', '#ff8a6b'], sp: 2.6, up: 1.6, s: .1 * Math.min(2, e.c.sc || 1), life: .32, g: 0 }); fx.part(v.x, v.y, v.z, { c: ok ? '#fff3b0' : '#ff4a34', s: .42 * Math.min(2.4, e.c.sc || 1), life: .3, g: 0, w: 14 }); snd(ok ? 'aviso' : 'perigo', e.pos.x, e.pos.z, this.G.player.pos); }
  strike(e, dt, d, to, P, pl) {
    const a = e.atk, rt = e.rate, w = a.w / rt, s = a.s / (a.jump || a.dash || a.leap ? 1 : rt), rc = a.e / rt, t = e.t; e.ph = t < w ? t / w : t < w + s ? 1 + (t - w) / s : 2 + (t - w - s) / rc; const ph = e.ph; let vx = 0, vz = 0, acc = 14; const f = () => [Math.sin(e.yaw), Math.cos(e.yaw)];
    if (!e.cue && t > w + (a.area && !a.jump ? s * .6 : 0) - .34) this.cue(e, a);
    if (ph < 1) {
      if (ph < .86) { e.yaw = dampA(e.yaw, to, (a.dash ? 7 : 9) * rt, dt); if (e.tele && a.area) { e.tele.m.position.x = e.pos.x + Math.sin(e.yaw) * (a.off || 0); e.tele.m.position.z = e.pos.z + Math.cos(e.yaw) * (a.off || 0); } if (e.tele && a.dash) { e.tele.m.position.x = e.pos.x; e.tele.m.position.z = e.pos.z; e.tele.m.rotation.y = e.yaw; } }
      if (a.leap) { e.squash = 1 - ph * .4; e.tx = P.x; e.tz = P.z; } if (a.lunge && ph > .7 && d > a.rg * .62 + e.r * .5) { const [x, z] = f(); vx = x * a.lunge; vz = z * a.lunge; } return [vx, vz, acc];
    }
    if (!e.sw) { e.sw = 1; if (!a.shoot && !a.leap) snd(a.area || a.dash ? 'pesado' : 'golpe', e.pos.x, e.pos.z, P); if (a.shoot) { snd('lanca', e.pos.x, e.pos.z, P); if (e.rig.held) e.rig.held.visible = false; this.shoot(e, P, a.shoot, a.d); e.hit = true; } if (a.jump) { const k = .25; e.tx = P.x + (pl.rvx || 0) * k; e.tz = P.z + (pl.rvz || 0) * k; const q = Math.hypot(e.tx - e.pos.x, e.tz - e.pos.z), mx = 15; if (q > mx) { e.tx = e.pos.x + (e.tx - e.pos.x) * mx / q; e.tz = e.pos.z + (e.tz - e.pos.z) * mx / q; } e.tele = fx.circle(e.tx, e.tz, a.area, s, '#ff4a34'); e.sx = e.pos.x; e.sz = e.pos.z; e.sy = e.pos.y; e.air = 1; snd('pulo'); fx.dust(e.pos.x, e.pos.y, e.pos.z, 12); }
      if (a.leap) { e.sx = e.pos.x; e.sz = e.pos.z; const q = Math.max(.1, Math.hypot(e.tx - e.pos.x, e.tz - e.pos.z)), L = Math.min(q + .3, a.rg + .8); e.lx = (e.tx - e.pos.x) / q * L / s; e.lz = (e.tz - e.pos.z) / q * L / s; }
      if (!a.shoot && !a.jump && !a.dash && !a.leap && a.c && a.c !== 'esmagar') fx.slash(e.pos.x, e.pos.y + 1.15 * (e.c.sc || (e.type === 'pedregulho' ? 1.1 : 1)), e.pos.z, e.yaw, a.rg + e.r * .6, { c: '#ffd9cf', d: .24, dir: a.c === 'corte2' ? -1 : 1 }); }
    if (ph < 2) {
      const q = ph - 1;
      if (a.jump) { e.air = 1; const k = q; e.pos.x = lerp(e.sx, e.tx, k); e.pos.z = lerp(e.sz, e.tz, k); const gy = groundAt(e.tx, e.tz, e.sy + 2); e.pos.y = lerp(e.sy, gy, k) + Math.sin(k * Math.PI) * 6.2; e.vel.set(0, 0, 0); return [0, 0, 1]; }
      if (a.dash) { const [x, z] = f(); vx = x * a.dash; vz = z * a.dash; acc = 30; if (Math.random() < .6) fx.dust(e.pos.x, e.pos.y, e.pos.z, 2); if (!e.hit && d < (a.hitR || 1.4) + pl.r) this.land(e, a, to); return [vx, vz, acc]; }
      if (a.leap) { e.leapY = Math.sin(q * Math.PI) * (e.type === 'gosma' ? 1.5 : .9); e.squash = 1.2; if (!e.hit && q > .25 && d < (a.hitR || 1.2) * (e.sp.big ? 1.4 : 1) + pl.r && P.y < e.pos.y + 1.8) this.land(e, a, to); return [e.lx, e.lz, 60]; }
      if (a.area) { } else if (a.spin) { if (!e.hit && q > .45 && d < a.rg + pl.r) this.land(e, a, to); } else if (!e.hit && !a.shoot && q > .3 && d < a.rg + e.r * .5 + pl.r && Math.abs(wrapA(to - e.yaw)) < (a.arc || 1.15) && Math.abs(P.y - e.pos.y) < 2.6) this.land(e, a, to);
      if (a.lunge && d > a.rg * .5) { const [x, z] = f(); vx = x * a.lunge * .7; vz = z * a.lunge * .7; } return [vx, vz, acc];
    }
    if (!e.fired) {
      e.fired = 1; e.leapY = 0; if (e.type === 'gosma') { e.squash = .5; snd('gosma', e.pos.x, e.pos.z, P); }
      if (a.area) { const o = a.jump ? 0 : (a.off || 0), x = e.pos.x + Math.sin(e.yaw) * o, z = e.pos.z + Math.cos(e.yaw) * o, y = heightAt(x, z); if (a.jump) { e.air = 0; e.pos.y = groundAt(e.pos.x, e.pos.z, e.pos.y); pushOut(e.pos, e.r); } snd(a.snd || 'impacto', x, z, P); fx.FX.shake = Math.max(fx.FX.shake, .7 * clamp01(1.3 - d / 22)); fx.burst(x, y + .2, z, 22, { c: e.type === 'colosso' || e.sp.gelo ? ['#ffffff', '#cfeaf2', '#a7cbd9'] : ['#c9b795', '#8d7350', '#a49a86'], sp: a.area * 2, up: 5, s: .22, life: .7 }); if (Math.hypot(P.x - x, P.z - z) < a.area + pl.r * .5 && P.y < y + 1.15) { e.hit = true; pl.hurt(a.d, e.pos, { parry: 0 }); } }
      if (a.spikes && d < 7.5) { snd('impacto'); fx.FX.shake = .5; for (let k = 0; k < (e.p2 ? 2 : 1); k++) for (let i = 0; i < 10 + k * 5; i++) { const an = i / (10 + k * 5) * TAU + k * .3, x = e.pos.x + Math.sin(an) * (4.3 + k * 3), z = e.pos.z + Math.cos(an) * (4.3 + k * 3); if (i % 2) fx.circle(x, z, 1.5, .62 + k * .3, '#ff4a34'); this.spk.push({ x, z, t: .62 + k * .3, dmg: a.d }); } }
      else if (a.spikes) { const n = e.p2 ? 3 : 1; snd('impacto'); fx.FX.shake = .5; for (let j = 0; j < n; j++) { const ang = e.yaw + (j - (n - 1) / 2) * .42; for (let i = 1; i < 11; i++) { const x = e.pos.x + Math.sin(ang) * (2.4 + i * 2.3), z = e.pos.z + Math.cos(ang) * (2.4 + i * 2.3), tt = .28 + i * .085; if (i % 2 || j === (n - 1) / 2) fx.circle(x, z, 1.5, tt, '#ff4a34'); this.spk.push({ x, z, t: tt, dmg: a.d }); } } }
    }
    if (a.next && ph > 2.05 + (.3) && !(e.hitR === 'aparo')) { const nx = e.c.atk.find(k => k.id === a.next); if (nx && d < 6.5 && (e.c.boss || Math.random() < .6)) { e.sw = 0; this.begin(e, nx); return [0, 0, 10]; } }
    if (ph >= 3) { if (e.type === 'barao' && a.chain && Math.random() < .55) { e.back = .42; snd('esquiva', e.pos.x, e.pos.z, P); fx.dust(e.pos.x, e.pos.y, e.pos.z, 6); } e.st = 'caça'; e.sw = 0; e.squash = undefined; e.cd = a.cd * rand(.8, 1.3) * (e.c.boss ? 1 : this.G.pace()); if (e.rig.held) e.rig.held.visible = true; e.atk = null; e.tele = null; }
    return [0, 0, 7];
  }
  land(e, a) {
    e.hit = true; const r = this.G.player.hurt(a.d * (e.sp.big ? 1.4 : 1), e.pos, { parry: a.parry }); e.hitR = r;
    if (r === 'aparo') { if (e.type === 'giratorio') this.G.event('aparo_treino'); e.sw = 0; if (!e.c.fixed) { const ang = Math.atan2(e.pos.x - this.G.player.pos.x, e.pos.z - this.G.player.pos.z); e.vel.x += Math.sin(ang) * 5; e.vel.z += Math.cos(ang) * 5; e.leapY = 0; this.stun(e, 1.5); if (e.rig.held) e.rig.held.visible = true; } }
  }
  fixed(e, dt, d, to, alive) {
    e.wob = Math.max(0, (e.wob || 0) - dt * 2); const R = e.rig; e.pos.y = heightAt(e.pos.x, e.pos.z);
    if (e.c.atk.length) { const on = this.G.quest('quindim') === 1 || e.showT > 0; if (e.st === 'golpe') { this.strike(e, dt, d, to, this.G.player.pos, this.G.player); e.yaw = to; if (e.st !== 'golpe') e.cd = 1; } else if (alive && on && d < e.c.aggro && e.cd <= 0) { e.st = 'ocioso'; this.begin(e, e.c.atk[0]); e.sw = 1; } else e.yaw = dampA(e.yaw, to, 3, dt); if (e.st === 'caça') e.st = 'ocioso'; }
    R.begin(); const w = Math.sin(this.G.time * 26) * 13 * e.wob; R.r('bo', w, 0, w * .6); if (e.c.atk.length) { let a = 0; if (e.st === 'golpe') a = e.ph < 1 ? e.ph * 130 : e.ph < 2 ? 130 + (e.ph - 1) * 460 : 590 + Math.min(1, e.ph - 2) * 130; const i = R.ix.sp; R.cur[i * 9 + 1] = R.tgt[i * 9 + 1] = a * Math.PI / 180; }
    R.finish(20, dt); R.mesh.position.copy(e.pos); R.mesh.rotation.y = e.yaw;
  }
  pose(e, dt, rx, rz) {
    const R = e.rig, s = Math.sin(e.yaw), c = Math.cos(e.yaw), sc = R.scale; const f = poser[e.type] || poseHuman; const a = e.atk;
    f(R, { fwd: (rx * s + rz * c) / Math.sqrt(sc), side: (rx * c - rz * s) / Math.sqrt(sc), run: Math.hypot(rx, rz) > 5, ground: !e.air, vy: 0, guard: e.st === 'caça', stun: e.st === 'tonto', flinch: e.flinch, dead: e.dead, armed: e.type !== 'atirador', squash: e.squash }, dt);
    if (e.st === 'golpe' && a && a.c && !e.dead) R.play(CLIPS[a.c], e.ph); if (e.st === 'rugido') { R.r('to', -26); R.r('he', -30); R.r('aR', -30, 0, -70); R.r('aL', -30, 0, 70); }
    R.finish(e.dead ? 9 : 14, dt); R.mesh.position.set(e.pos.x, e.pos.y + (e.hopY || 0) + (e.leapY || 0), e.pos.z); R.mesh.rotation.y = e.yaw;
  }
}
