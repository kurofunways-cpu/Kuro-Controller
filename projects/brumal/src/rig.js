import * as THREE from 'three';
import { GeoB, damp, clamp01, wrapA, TAU } from './util.js';
const D = Math.PI / 180; const geoCache = new Map();

/* ---------- esqueleto com peças rígidas: um desenho por personagem ---------- */
export class Rig {
  constructor(def, build, o = {}) {
    this.names = def.map(d => d[0]); this.ix = {}; this.names.forEach((n, i) => this.ix[n] = i);
    const abs = {}; def.forEach(d => abs[d[0]] = d[2]);
    let geo = o.key && geoCache.get(o.key);
    if (!geo) { const g = new GeoB(); g.skin = []; build((bone, fn) => { g.bone = this.ix[bone]; fn(g); }, g); geo = g.build(); if (o.key) geoCache.set(o.key, geo); }
    this.shared = !!o.key;
    this.mat = new THREE.MeshLambertMaterial({ vertexColors: true, emissive: '#000000' });
    this.mesh = new THREE.SkinnedMesh(geo, this.mat); this.mesh.frustumCulled = false; this.mesh.castShadow = true; this.mesh.receiveShadow = !!o.recv;
    this.bones = def.map(d => { const b = new THREE.Bone(); b.rotation.order = 'YXZ'; return b; });
    def.forEach((d, i) => { const p = d[1] ? abs[d[1]] : [0, 0, 0]; this.bones[i].position.set(d[2][0] - p[0], d[2][1] - p[1], d[2][2] - p[2]); if (d[1]) this.bones[this.ix[d[1]]].add(this.bones[i]); else this.mesh.add(this.bones[i]); });
    this.rest = this.bones.map(b => b.position.clone());
    this.mesh.updateMatrixWorld(true); this.mesh.bind(new THREE.Skeleton(this.bones));
    const n = def.length; this.n = n; this.cur = new Float32Array(n * 9); this.tgt = new Float32Array(n * 9);
    for (let i = 0; i < n; i++) for (let k = 6; k < 9; k++) this.cur[i * 9 + k] = this.tgt[i * 9 + k] = 1;
    this.scale = o.scale || 1; this.mesh.scale.setScalar(this.scale); this.phase = 0; this.flash = 0; this.held = null; this.flashC = new THREE.Color('#ffffff');
    this.clip = null; this.clipP = 0; this.t = Math.random() * 9;
  }
  dispose() { if (!this.shared) this.mesh.geometry.dispose(); this.mat.dispose(); this.mesh.skeleton.dispose(); this.mesh.removeFromParent(); }
  hold(mesh, bone = 'we') { if (this.held) this.held.removeFromParent(); this.held = mesh; if (mesh) this.bones[this.ix[bone]].add(mesh); }
  begin() { const t = this.tgt; t.fill(0); for (let i = 0; i < this.n; i++) t[i * 9 + 6] = t[i * 9 + 7] = t[i * 9 + 8] = 1; }
  r(b, x, y = 0, z = 0) { const i = this.ix[b]; if (i === undefined) return; const t = this.tgt; t[i * 9] += x * D; t[i * 9 + 1] += y * D; t[i * 9 + 2] += z * D; }
  p(b, x, y, z) { const i = this.ix[b]; if (i === undefined) return; const t = this.tgt; t[i * 9 + 3] += x; t[i * 9 + 4] += y; t[i * 9 + 5] += z; }
  s(b, x, y, z) { const i = this.ix[b]; if (i === undefined) return; const t = this.tgt; t[i * 9 + 6] = x; t[i * 9 + 7] = y; t[i * 9 + 8] = z; }
  // fase do golpe: 0..1 preparo, 1..2 golpe, 2..3 recuperação
  play(clip, phase) { this.clip = clip; this.clipP = phase > 0 ? phase : 0; }
  finish(k, dt) {
    const { cur, tgt } = this;
    if (this.prevClip && this.prevClip !== this.clip) for (let i = 0; i < this.n; i++) for (let q = 0; q < 3; q++) cur[i * 9 + q] = wrapA(cur[i * 9 + q]);
    if (this.clip) {
      const c = this.clip, P = this.clipP; const K = c.keys; let a = K[0], b = K[0];
      for (let i = 0; i < K.length; i++) { if (K[i].p <= P) { a = K[i]; b = K[Math.min(i + 1, K.length - 1)]; } }
      let f = b === a ? 0 : clamp01((P - a.p) / (b.p - a.p)); f = b.fast ? 1 - (1 - f) * (1 - f) : f * f * (3 - 2 * f);
      const w = Math.min(1, clamp01(P / .28)) * (1 - clamp01((P - (c.out || 2.35)) / (3 - (c.out || 2.35))));
      const e = 1 - Math.exp(-(P < 1 ? 26 : 60) * dt);
      for (const bn of c.bones) {
        const i = this.ix[bn]; if (i === undefined) continue; const va = a.v[bn], vb = b.v[bn];
        const ww = bn === 'sp' ? 1 : w; for (let q = 0; q < 6; q++) { const v = va[q] + (vb[q] - va[q]) * f; tgt[i * 9 + q] = tgt[i * 9 + q] * (1 - ww) + v * ww; }
        for (let q = 0; q < 6; q++) cur[i * 9 + q] += (tgt[i * 9 + q] - cur[i * 9 + q]) * (bn === 'sp' ? 1 : e);
        this._done = this._done || new Uint8Array(this.n); this._done[i] = 1;
      }
    }
    const e = 1 - Math.exp(-k * dt);
    for (let i = 0; i < this.n; i++) {
      const o = i * 9; if (this._done && this._done[i]) { this._done[i] = 0; for (let q = 6; q < 9; q++) cur[o + q] += (tgt[o + q] - cur[o + q]) * e; }
      else for (let q = 0; q < 9; q++) cur[o + q] += (tgt[o + q] - cur[o + q]) * e;
      if (cur[o] !== cur[o]) for (let q = 0; q < 9; q++) cur[o + q] = q > 5 ? 1 : 0; const b = this.bones[i], r = this.rest[i]; b.rotation.set(cur[o], cur[o + 1], cur[o + 2]); b.position.set(r.x + cur[o + 3], r.y + cur[o + 4], r.z + cur[o + 5]); b.scale.set(cur[o + 6], cur[o + 7], cur[o + 8]);
    }
    this.prevClip = this.clip; this.clip = null;
    if (this.flash > 0) { this.flash = Math.max(0, this.flash - dt * 6); this.mat.emissive.copy(this.flashC).multiplyScalar(this.flash * .85); if (this.held && this.held.material.emissive) this.held.material.emissive.copy(this.mat.emissive); }
  }
  boneWorld(b, out) { return this.bones[this.ix[b]].getWorldPosition(out); }
}

/* ---------- golpes e gestos ---------- */
const clip = (keys, out) => {
  const bones = [...new Set(keys.flatMap(k => Object.keys(k[1])))]; const last = {}; bones.forEach(b => last[b] = [0, 0, 0, 0, 0, 0]);
  for (const b of bones) { const f = keys.find(k => k[1][b]); last[b] = f[1][b]; }
  const K = keys.map(([p, v, fast]) => { const o = {}; for (const b of bones) { if (v[b]) last[b] = v[b]; const s = last[b]; o[b] = [s[0] * D, s[1] * D, s[2] * D, s[3] || 0, s[4] || 0, s[5] || 0]; } return { p, v: o, fast }; });
  return { keys: K, bones, out };
};
export const CLIPS = {
  corte1: clip([[0, { aR: [-70, -60, 0], fR: [-60, 0, 0], we: [40, 0, 0], to: [4, -25, 0], hi: [0, -10, 0], aL: [-25, 0, 22], fL: [-40, 0, 0] }], [1, { aR: [-78, -105, 0], fR: [-55, 0, 0], we: [55, 0, 0], to: [6, -42, 0], hi: [0, -16, 0], aL: [-45, 20, 30] }], [1.7, { aR: [-84, 62, 0], fR: [-6, 0, 0], we: [82, 0, 0], to: [12, 42, 0], hi: [0, 18, 0], aL: [20, 0, 40] }, 1], [2.2, { aR: [-80, 74, 0], fR: [-14, 0, 0], to: [10, 46, 0] }], [3, {}]]),
  corte2: clip([[0, { aR: [-80, 70, 0], fR: [-40, 0, 0], we: [60, 0, 0], to: [6, 40, 0], hi: [0, 14, 0], aL: [10, 0, 34], fL: [-30, 0, 0] }], [1, { aR: [-82, 88, 0], fR: [-55, 0, 0], we: [60, 0, 0], to: [6, 48, 0] }], [1.7, { aR: [-78, -78, 0], fR: [-4, 0, 0], we: [84, 0, 0], to: [8, -40, 0], hi: [0, -14, 0], aL: [-50, 30, 20] }, 1], [2.2, { aR: [-74, -88, 0], to: [6, -44, 0] }], [3, {}]]),
  giro: clip([[0, { sp: [0, 0, 0], aR: [-80, -60, 0], fR: [-30, 0, 0], we: [70, 0, 0], to: [8, -34, 0], aL: [-70, 40, 0], fL: [-30, 0, 0], ro: [0, 0, 0] }], [1, { sp: [0, -30, 0], aR: [-84, -92, 0], fR: [-20, 0, 0], to: [12, -44, 0], ro: [0, 0, 0, 0, -.1, 0] }], [2, { sp: [0, 360, 0], aR: [-86, -40, 0], fR: [-4, 0, 0], we: [84, 0, 0], to: [10, 10, 0], aL: [-80, -50, 0], ro: [0, 0, 0, 0, -.05, 0] }, 1], [2.3, { sp: [0, 360, 0] }], [3, { sp: [0, 360, 0], ro: [0, 0, 0] }]]),
  esmagar: clip([[0, { aR: [-120, 0, 0], fR: [-50, 0, 0], we: [10, 0, 0], aL: [-110, -20, 0], fL: [-60, 0, 0], to: [-8, 0, 0], ro: [0, 0, 0], lL: [0, 0, 0], sL: [0, 0, 0] }], [1, { aR: [-196, 0, 8], fR: [-36, 0, 0], we: [-10, 0, 0], aL: [-190, 0, -10], fL: [-46, 0, 0], to: [-24, 0, 0], ro: [0, 0, 0, 0, .06, -.05] }], [1.6, { aR: [-52, 6, 0], fR: [-8, 0, 0], we: [66, 0, 0], aL: [-56, -14, 0], fL: [-14, 0, 0], to: [44, 0, 0], ro: [0, 0, 0, 0, -.18, .12], lL: [-46, 0, 0], sL: [50, 0, 0] }, 1], [2.4, { to: [40, 0, 0] }], [3, { ro: [0, 0, 0] }]], 2.4),
  estocada: clip([[0, { aR: [-40, -30, 0], fR: [-100, 0, 0], we: [50, 0, 0], to: [0, -36, 0], aL: [-70, 0, 0], fL: [-20, 0, 0] }], [1, { aR: [30, -20, 0], fR: [-110, 0, 0], we: [80, 0, 0], to: [4, -50, 0], hi: [0, -16, 0] }], [1.5, { aR: [-88, 8, 0], fR: [-2, 0, 0], we: [88, 0, 0], to: [16, 34, 0], hi: [0, 14, 0], aL: [30, 0, 30] }, 1], [2.3, { aR: [-86, 8, 0] }], [3, {}]]),
  minerar: clip([[0, { aR: [-130, 0, 0], fR: [-40, 0, 0], we: [20, 0, 0], aL: [-120, -24, 0], fL: [-50, 0, 0], to: [-6, -8, 0] }], [1, { aR: [-172, 0, 0], fR: [-50, 0, 0], aL: [-160, -16, 0], to: [-16, -14, 0] }], [1.7, { aR: [-58, 0, 0], fR: [-12, 0, 0], we: [52, 0, 0], aL: [-58, -18, 0], to: [32, 6, 0] }, 1], [3, {}]]),
  cortarArvore: clip([[0, { aR: [-78, -60, 0], fR: [-50, 0, 0], we: [50, 0, 60], aL: [-70, -50, 0], fL: [-40, 0, 0], to: [6, -34, 0] }], [1, { aR: [-80, -96, 0], to: [6, -52, 0] }], [1.7, { aR: [-80, 26, 0], fR: [-8, 0, 0], we: [76, 0, 60], aL: [-74, 20, 0], to: [12, 26, 0] }, 1], [3, {}]]),
  beber: clip([[0, { aL: [-60, -20, 0], fL: [-90, 0, 0], he: [0, 0, 0] }], [1, { aL: [-104, -34, 0], fL: [-104, 0, 0], he: [-28, 0, 0], to: [-8, 0, 0] }], [2, { aL: [-112, -34, 0], he: [-34, 0, 0] }], [3, {}]]),
  arremesso: clip([[0, { aR: [-60, -60, 0], fR: [-90, 0, 0], to: [0, -30, 0] }], [1, { aR: [-150, -50, 0], fR: [-80, 0, 0], to: [-10, -46, 0], aL: [-80, 10, 0] }], [1.4, { aR: [-70, 20, 0], fR: [-6, 0, 0], to: [22, 30, 0], aL: [10, 0, 20] }, 1], [3, {}]]),
  saltoAr: clip([[0, { ro: [0, 0, 0], to: [10, 0, 0], lR: [-40, 0, 0], sR: [80, 0, 0], lL: [-40, 0, 0], sL: [80, 0, 0], aR: [-30, 0, -30], fR: [-30, 0, 0], aL: [-30, 0, 30], fL: [-30, 0, 0] }], [1, { ro: [0, 0, 0, 0, -.34, 0], to: [36, 0, 0], lR: [-70, 0, 0], sR: [100, 0, 0], lL: [-70, 0, 0], sL: [100, 0, 0], aR: [40, 0, -30], aL: [40, 0, 30] }], [1.2, { ro: [0, 0, 0], to: [-16, 0, 0], aR: [-190, 0, 0], fR: [-20, 0, 0], we: [-10, 0, 0], aL: [-180, 0, 0], lR: [-60, 0, 0], sR: [70, 0, 0], lL: [10, 0, 0], sL: [60, 0, 0] }], [1.85, { to: [-20, 0, 0] }], [2, { aR: [-46, 0, 0], we: [60, 0, 0], aL: [-50, 0, 0], to: [48, 0, 0], ro: [0, 0, 0, 0, -.34, 0], lR: [-70, 0, 0], sR: [100, 0, 0], lL: [-30, 0, 0], sL: [90, 0, 0] }, 1], [2.6, {}], [3, { ro: [0, 0, 0] }]], 2.6),
  investida: clip([[0, { to: [20, -30, 0], aR: [20, -40, 0], fR: [-90, 0, 0], we: [70, 0, 0], aL: [-60, 0, 0], fL: [-60, 0, 0] }], [1, { to: [40, -44, 0], aR: [44, -20, 0], fR: [-100, 0, 0], ro: [0, 0, 0, 0, -.2, -.1], aL: [-80, 10, 0] }], [1.12, { to: [50, 14, 0], aR: [-92, 0, 0], fR: [-2, 0, 0], we: [90, 0, 0], ro: [0, 0, 0, 0, -.16, .1], aL: [50, 0, 30] }, 1], [2, {}], [3, { ro: [0, 0, 0] }]]),
  varrer: clip([[0, { aR: [-60, -70, 0], fR: [-20, 0, 0], to: [8, -40, 0], aL: [-20, 0, 30] }], [1, { aR: [-66, -120, 0], fR: [-20, 0, 0], to: [10, -64, 0], hi: [0, -20, 0] }], [1.8, { aR: [-66, 70, 0], fR: [-6, 0, 0], to: [18, 56, 0], hi: [0, 24, 0], aL: [20, 0, 50] }, 1], [3, {}]]),
  morder: clip([[0, { bo: [0, 0, 0], he: [0, 0, 0] }], [1, { bo: [10, 0, 0, 0, -.18, -.2], he: [-24, 0, 0], l1: [-30, 0, 0], l2: [-30, 0, 0], l3: [-50, 0, 0], l4: [-50, 0, 0] }], [1.3, { bo: [-14, 0, 0, 0, .1, .2], he: [10, 0, 0], l1: [-80, 0, 0], l2: [-80, 0, 0], l3: [50, 0, 0], l4: [50, 0, 0] }, 1], [2, { bo: [6, 0, 0, 0, 0, .1], l1: [-20, 0, 0], l2: [-20, 0, 0], l3: [10, 0, 0], l4: [10, 0, 0] }], [3, {}]]),
};

/* ---------- humanos ---------- */
const HB = [['ro', null, [0, 0, 0]], ['sp', 'ro', [0, .86, 0]], ['hi', 'sp', [0, .86, 0]], ['to', 'hi', [0, .98, 0]], ['he', 'to', [0, 1.5, 0]], ['aR', 'to', [-.365, 1.42, 0]], ['fR', 'aR', [-.365, 1.1, 0]], ['we', 'fR', [-.365, .79, .02]], ['aL', 'to', [.365, 1.42, 0]], ['fL', 'aL', [.365, 1.1, 0]], ['hL', 'fL', [.365, .79, .02]], ['lR', 'hi', [-.145, .84, 0]], ['sR', 'lR', [-.145, .46, 0]], ['lL', 'hi', [.145, .84, 0]], ['sL', 'lL', [.145, .46, 0]], ['ca', 'to', [0, 1.45, -.17]], ['cb', 'ca', [0, 1.02, -.19]]];
export function human(o = {}) {
  const L = { pele: '#d9a47c', camisa: '#5b7f86', calca: '#4a4038', bota: '#38291f', manga: null, luva: null, cinto: '#7a5230', cabelo: '#3a2a22', ...o }; const mg = L.manga || L.camisa;
  return new Rig(HB, (on) => {
    on('hi', g => { g.box(0, .9, 0, .46, .22, .29, L.calca, { bottom: true }); g.box(0, .985, 0, .5, .1, .33, L.cinto); g.box(0, .985, .17, .12, .1, .03, '#d9a441'); if (L.saia) g.box(0, .74, 0, .52, .44, .36, L.saia, { taper: .82, bottom: true }); if (L.lanterna) { g.box(.29, .84, .06, .13, .18, .13, '#ffc65a', { grad: 1, bottom: true }); g.box(.29, .95, .06, .16, .05, .16, '#2a3b40'); g.box(.29, .74, .06, .16, .04, .16, '#2a3b40', { bottom: true }); } });
    on('to', g => {
      g.box(0, 1.24, 0, .5, .5, .3, L.camisa, { taper: 1.12, taperZ: 1.04, bottom: true });
      if (L.peito) { g.box(0, 1.29, .005, .56, .34, .35, L.peito, { taper: 1.08, bottom: true }); g.box(0, 1.3, .185, .1, .3, .03, L.friso || '#d9a441'); }
      if (L.colete) { g.box(-.17, 1.24, .02, .2, .5, .33, L.colete, { bottom: true }); g.box(.17, 1.24, .02, .2, .5, .33, L.colete, { bottom: true }); }
      if (L.avental) g.box(0, 1.16, .17, .4, .62, .03, L.avental);
      if (L.ombro) for (const s of [-1, 1]) g.box(s * .4, 1.47, 0, .27, .16, .32, L.ombro, { rz: -s * .25, taper: .8, bottom: true });
      if (L.cachecol) { g.box(0, 1.5, .01, .46, .15, .4, L.cachecol, { bottom: true }); g.box(.1, 1.36, .19, .13, .26, .05, L.cachecol, { rz: .1 }); }
      if (L.mochila) { g.box(0, 1.24, -.32, .5, .62, .34, L.mochila, { bottom: true }); g.box(0, 1.6, -.32, .56, .16, .3, '#c9b48a', { bottom: true }); g.box(.2, 1.2, -.5, .16, .24, .06, '#a8443a'); }
      if (L.bandoleira) g.box(0, 1.24, .005, .1, .62, .35, L.bandoleira, { rz: .7 });
    });
    if (L.capa) { on('ca', g => g.box(0, 1.24, -.19, .56, .46, .05, L.capa, { taper: .86, bottom: true })); on('cb', g => { g.box(0, .84, -.2, .6, .4, .05, L.capa, { taper: .94, bottom: true }); if (L.capaPonta) for (let i = -1; i < 2; i++) g.box(i * .2, .6, -.2, .16, .16, .045, L.capaPonta, { taper: 1, rz: .785, bottom: true }); }); }
    on('he', g => {
      g.box(0, 1.73, 0, .44, .42, .42, L.pele, { bottom: true, grad: .9 });
      for (const s of [-1, 1]) { if (!L.semOlho) { g.box(s * .1, 1.74, .212, .065, .1, .015, L.olho || '#1f2a2d', { grad: 1 }); g.box(s * .1, 1.83, .214, .1, .025, .015, L.cabelo, { rz: s * (L.bravo ? .35 : -.05) }); } }
      if (L.nariz) g.box(0, 1.68, .24, .09, .1, .09, L.pele);
      const c = L.cabelo;
      if (L.penteado === 'curto') { g.box(0, 1.96, -.02, .48, .12, .47, c, { taper: .9 }); g.box(0, 1.8, -.2, .48, .36, .08, c); g.box(-.02, 1.92, .2, .34, .1, .07, c, { rz: .12 }); for (const s of [-1, 1]) g.box(s * .225, 1.82, -.06, .04, .22, .28, c); g.box(.12, 2.04, .02, .2, .1, .22, c, { rz: -.4 }); }
      if (L.penteado === 'coque') { g.box(0, 1.95, -.02, .48, .13, .47, c, { taper: .86 }); g.box(0, 1.78, -.21, .47, .36, .08, c); g.box(0, 2.06, -.16, .24, .2, .24, c, { ry: .5 }); for (const s of [-1, 1]) g.box(s * .22, 1.84, .02, .05, .2, .38, c); }
      if (L.penteado === 'tranca') { g.box(0, 1.95, -.01, .48, .13, .47, c, { taper: .88 }); g.box(0, 1.78, -.21, .47, .38, .08, c); for (const s of [-1, 1]) { g.box(s * .23, 1.78, 0, .06, .34, .36, c); g.box(s * .22, 1.5, .12, .1, .34, .1, c); g.box(s * .22, 1.34, .12, .12, .05, .12, '#d8433b'); } }
      if (L.penteado === 'careca') { g.box(0, 1.8, -.2, .46, .2, .06, c); }
      if (L.barba) { g.box(0, 1.56, .17, .36, .2, .14, L.barba, { bottom: true }); g.box(0, 1.42, .17, .22, .16, .1, L.barba, { bottom: true }); g.box(0, 1.645, .225, .26, .05, .05, L.barba); }
      if (L.capuz) { g.box(0, 1.98, -.02, .54, .12, .52, L.capuz, { taper: .7 }); g.box(0, 1.74, -.24, .54, .46, .08, L.capuz); for (const s of [-1, 1]) g.box(s * .25, 1.74, -.03, .06, .46, .46, L.capuz); }
      if (L.mascara) g.box(0, 1.62, .205, .46, .19, .05, L.mascara, { bottom: true });
      if (L.chapeu) { g.box(0, 1.96, 0, .86, .06, .86, L.chapeu, { bottom: true }); g.box(0, 2.08, 0, .46, .22, .46, L.chapeu, { taper: .8 }); g.box(0, 2.01, 0, .48, .06, .48, '#a8443a'); }
      if (L.gorro) { g.box(0, 1.97, 0, .5, .2, .5, L.gorro, { taper: .8 }); g.box(0, 1.89, 0, .53, .1, .53, '#ece4d2'); g.box(0, 2.13, 0, .15, .14, .15, '#ece4d2'); }
      if (L.elmo) { g.box(0, 1.9, -.01, .52, .26, .51, L.elmo, { taper: .85 }); g.box(0, 1.8, .24, .07, .3, .05, L.elmo); for (const s of [-1, 1]) g.box(s * .25, 1.74, 0, .05, .3, .4, L.elmo); }
      if (L.bico) { g.box(0, 1.76, .02, .5, .4, .48, '#3d485c', { taper: .92, bottom: true }); g.box(0, 1.68, .4, .16, .18, .4, '#d99a2e', { rx: .22, taper: .5 }); for (const s of [-1, 1]) { g.box(s * .13, 1.8, .265, .11, .09, .02, '#ffcf4a', { rz: s * .3, grad: 1 }); } for (let i = -2; i < 3; i++) g.box(i * .1, 2.1, -.08 - Math.abs(i) * .03, .08, .4 - Math.abs(i) * .06, .1, i % 2 ? '#55637c' : '#343f52', { rz: -i * .22, rx: -.35 }); }
    });
    for (const [s, a, f, h] of [[-1, 'aR', 'fR', 'we'], [1, 'aL', 'fL', 'hL']]) {
      const x = s * .365;
      on(a, g => g.box(x, 1.27, 0, .185, .38, .21, mg, { bottom: true })); on(f, g => { g.box(x, .97, 0, .17, .3, .19, L.antebraco || mg, { bottom: true }); g.box(x, .81, 0, .185, .14, .2, L.luva || L.pele, { bottom: true }); if (L.bracal) g.box(x, .98, 0, .2, .2, .22, L.bracal, { bottom: true }); });
    }
    for (const [s, a, f] of [[-1, 'lR', 'sR'], [1, 'lL', 'sL']]) { const x = s * .13; on(a, g => g.box(x, .65, 0, .205, .42, .23, L.calca, { bottom: true })); on(f, g => { g.box(x, .32, 0, .19, .32, .21, L.calca, { bottom: true }); g.box(x, .17, .01, .22, .24, .25, L.bota); g.box(x, .055, .05, .225, .11, .34, L.bota, { grad: .7 }); }); }
  }, o);
}
/* ---------- golem ---------- */
const GB = [['ro', null, [0, 0, 0]], ['sp', 'ro', [0, .8, 0]], ['hi', 'sp', [0, .8, 0]], ['to', 'hi', [0, 1, 0]], ['he', 'to', [0, 1.72, .18]], ['aR', 'to', [-.78, 1.62, 0]], ['fR', 'aR', [-.86, 1.05, 0]], ['we', 'fR', [-.86, .5, 0]], ['aL', 'to', [.78, 1.62, 0]], ['fL', 'aL', [.86, 1.05, 0]], ['lR', 'hi', [-.3, .78, 0]], ['sR', 'lR', [-.3, .4, 0]], ['lL', 'hi', [.3, .78, 0]], ['sL', 'lL', [.3, .4, 0]]];
export function golem(o = {}) {
  const [a, b, c, e] = o.pal || ['#8b7d6a', '#776a59', '#a4957e', '#ffb43c'];
  return new Rig(GB, on => {
    on('hi', g => g.box(0, .84, 0, .8, .36, .58, b, { bottom: true }));
    on('to', g => { g.box(0, 1.4, 0, 1.15, .95, .8, a, { taper: 1.14, bottom: true }); g.box(-.3, 1.92, -.1, .6, .34, .6, c, { ry: .3, taper: .8 }); g.box(.38, 1.9, -.12, .5, .28, .5, o.musgo || '#7d9f63', { ry: .8, taper: .8 }); g.box(0, 1.36, .43, .3, .34, .08, e, { grad: 1, rz: .785 }); if (o.espinhos) for (let i = 0; i < 6; i++) g.box((i - 2.5) * .3, 2.12 - Math.abs(i - 2.5) * .06, -.3, .24, 1 - Math.abs(i - 2.5) * .15, .24, '#cfeaf2', { rx: -.5, rz: -(i - 2.5) * .16, taper: .1 }); });
    on('he', g => { g.box(0, 1.86, .3, .5, .4, .44, b, { taper: .9, bottom: true }); for (const s of [-1, 1]) g.box(s * .12, 1.88, .53, .12, .08, .02, e, { grad: 1 }); g.box(0, 2.02, .42, .54, .12, .3, c); if (o.espinhos) for (const s of [-1, 1]) g.box(s * .3, 2.2, .2, .14, .6, .14, '#cfeaf2', { rz: -s * .5, taper: .1 }); });
    for (const [s, A, F] of [[-1, 'aR', 'fR'], [1, 'aL', 'fL']]) { on(A, g => { g.box(s * .84, 1.4, 0, .42, .66, .44, c, { bottom: true }); g.box(s * .84, 1.72, 0, .56, .3, .54, a, { taper: .8, bottom: true }); }); on(F, g => { g.box(s * .88, .82, .02, .5, .6, .52, a, { bottom: true }); g.box(s * .88, .46, .04, .6, .4, .6, b, { bottom: true }); if (o.espinhos) for (let i = 0; i < 3; i++) g.box(s * 1.18, .9 - i * .2, 0, .4, .14, .14, '#cfeaf2', { rz: s * .5 }); }); }
    for (const [s, A, F] of [[-1, 'lR', 'sR'], [1, 'lL', 'sL']]) { on(A, g => g.box(s * .3, .6, 0, .42, .42, .44, c, { bottom: true })); on(F, g => { g.box(s * .3, .26, 0, .46, .42, .5, a, { bottom: true }); g.box(s * .3, .08, .06, .54, .18, .66, b); }); }
  }, o);
}
/* ---------- lobo ---------- */
const WB = [['ro', null, [0, 0, 0]], ['bo', 'ro', [0, .72, 0]], ['he', 'bo', [0, .95, .55]], ['ta', 'bo', [0, .85, -.55]], ['l1', 'bo', [-.19, .66, .38]], ['l2', 'bo', [.19, .66, .38]], ['l3', 'bo', [-.18, .66, -.4]], ['l4', 'bo', [.18, .66, -.4]]];
export function wolf(o = {}) {
  const [a, b, c] = o.pal || ['#c9d6db', '#9fb3bd', '#eef4f5'];
  return new Rig(WB, on => {
    on('bo', g => { g.box(0, .8, .24, .5, .5, .66, a, { bottom: true }); g.box(0, .78, -.3, .42, .42, .6, b, { bottom: true }); g.box(0, 1.03, .3, .44, .18, .6, c, { rx: .1, taper: .7 }); g.box(0, .6, .2, .36, .12, .6, c, { bottom: true }); });
    on('he', g => { g.box(0, 1.08, .68, .42, .38, .38, a, { bottom: true }); g.box(0, 1, .98, .22, .2, .34, c, { bottom: true }); g.box(0, 1.09, 1.14, .1, .08, .06, '#23282b'); for (const s of [-1, 1]) { g.box(s * .13, 1.36, .62, .13, .24, .08, b, { taper: .3 }); g.box(s * .12, 1.14, .875, .08, .06, .015, '#ffb43c', { grad: 1 }); g.box(s * .06, .88, 1.08, .03, .08, .03, '#ffffff', { taper: .3 }); } });
    on('ta', g => g.box(0, .8, -.82, .18, .2, .6, c, { rx: .5, bottom: true }));
    for (const [n, x, z] of [['l1', -.19, .38], ['l2', .19, .38], ['l3', -.18, -.4], ['l4', .18, -.4]]) on(n, g => { g.box(x, .42, z, .15, .52, .18, a, { bottom: true }); g.box(x, .1, z + .03, .17, .2, .24, b); });
  }, o);
}
/* ---------- gosma ---------- */
export function slime(o = {}) {
  const [a, b] = o.pal || ['#6fae7a', '#a7dba0'];
  return new Rig([['ro', null, [0, 0, 0]], ['bo', 'ro', [0, 0, 0]], ['tp', 'bo', [0, .5, 0]]], on => {
    on('bo', g => { g.box(0, .34, 0, 1.1, .68, 1.1, a, { taper: .86, grad: .6 }); for (const s of [-1, 1]) { g.box(s * .2, .42, .5, .16, .2, .06, '#1d3230', { grad: 1 }); g.box(s * .2 + .03, .47, .535, .05, .06, .02, '#ffffff', { grad: 1 }); } g.box(0, .24, .53, .2, .05, .03, '#1d3230'); });
    on('tp', g => { g.box(0, .78, 0, .72, .26, .72, b, { taper: .7 }); g.box(.12, .98, -.05, .3, .2, .3, '#b5533c', { taper: .5 }); g.box(.12, .88, -.05, .12, .14, .12, '#e6d9bf'); g.box(-.22, .92, .1, .16, .12, .16, '#b5533c', { taper: .5 }); });
  }, o);
}
/* ---------- bonecos de treino ---------- */
export function dummy(spin) {
  return new Rig([['ro', null, [0, 0, 0]], ['bo', 'ro', [0, .6, 0]], ['sp', 'bo', [0, 1.2, 0]]], on => {
    on('ro', g => { g.box(0, .4, 0, .16, .9, .16, '#5f4330'); g.box(0, .06, 0, .9, .12, .16, '#5f4330'); g.box(0, .06, 0, .16, .12, .9, '#5f4330'); });
    on('bo', g => { if (!spin) { g.box(0, 1.15, 0, .52, .7, .36, '#c9a75c', { bottom: true }); g.box(0, 1.15, 0, .55, .08, .39, '#8a5a34'); g.box(0, 1.72, 0, .4, .4, .4, '#d8b970', { bottom: true }); g.box(0, 1.15, .19, .24, .24, .03, '#d8433b', { grad: 1 }); } else g.box(0, 1.1, 0, .3, 1.2, .3, '#7a5334'); });
    on('sp', g => { if (!spin) { g.box(0, 1.35, 0, 1.5, .14, .14, '#7a5334', { bottom: true }); for (const s of [-1, 1]) g.box(s * .62, 1.35, 0, .3, .22, .22, '#c9a75c', { bottom: true }); } else { g.box(0, 1.3, 0, .5, .5, .5, '#c9a75c', { bottom: true }); g.box(0, 1.62, 0, .3, .16, .3, '#d8433b'); g.box(0, 1.3, .85, .16, .16, 1.5, '#7a5334', { bottom: true }); g.box(0, 1.3, 1.62, .34, .34, .34, '#8a5a34', { bottom: true }); g.box(0, 1.3, -.7, .16, .16, 1, '#7a5334', { bottom: true }); } });
  });
}

/* ---------- armas: cabo na origem, lâmina para +Z ---------- */
const wmat = () => new THREE.MeshLambertMaterial({ vertexColors: true });
export function weaponMesh(kind, pal = {}) {
  const g = new GeoB(), P = { l: '#b9c6c9', d: '#8b989c', c: '#5a4030', g: '#d9a441', ...pal }, bt = { bottom: true };
  const blade = (len, w, z0 = .16) => { g.box(0, 0, z0 + len / 2, .05, w, len, P.l, bt); g.box(0, w * .22, z0 + len / 2, .056, w * .3, len, P.d, bt); g.box(0, 0, z0 + len + .06, .045, w * .7, .14, P.l, bt); };
  if (kind === 'espada') { g.box(0, 0, 0, .06, .07, .26, P.c, bt); g.box(0, 0, .14, .1, .32, .07, P.g, bt); blade(.86, .13); g.box(0, 0, -.16, .09, .1, .08, P.g, bt); }
  if (kind === 'lamina') { g.box(0, 0, 0, .06, .07, .3, P.c, bt); g.box(0, 0, .17, .12, .26, .08, P.g, bt); blade(1, .17, .2); for (let i = 0; i < 4; i++) g.box(0, .1, .36 + i * .24, .05, .12, .1, '#d3fbf8', { ...bt, rx: .7 }); }
  if (kind === 'sabre') { g.box(0, 0, 0, .06, .07, .28, '#2a2f34', bt); g.box(0, -.06, .1, .1, .22, .06, P.g, bt); for (let i = 0; i < 5; i++) g.box(0, .012 * i * i, .27 + i * .22, .045, .15 - i * .012, .25, i % 2 ? '#c7d0d6' : '#dfe6ea', { ...bt, rx: -.07 * i }); g.box(0, .32, 1.36, .04, .08, .16, '#dfe6ea', { ...bt, rx: -.5 }); g.box(0, -.1, -.14, .03, .2, .08, '#3a4148', bt); }
  if (kind === 'adaga') { g.box(0, 0, 0, .06, .06, .2, P.c, bt); g.box(0, 0, .11, .08, .2, .05, P.g, bt); blade(.42, .1, .13); }
  if (kind === 'lanca') { g.box(0, 0, .25, .06, .06, 2.1, P.c, bt); g.box(0, 0, 1.36, .05, .2, .36, P.l, bt); g.box(0, 0, 1.6, .045, .12, .2, P.l, bt); g.box(0, 0, 1.16, .1, .1, .1, P.g, bt); g.box(0, 0, 1.06, .16, .05, .05, '#d8433b', bt); }
  if (kind === 'machadao') { g.box(0, 0, .3, .07, .08, 1.3, P.c, bt); g.box(0, .24, .82, .07, .46, .34, P.l, bt); g.box(0, .46, .82, .05, .1, .5, P.d, bt); g.box(0, -.12, .82, .07, .18, .16, P.d, bt); g.box(0, 0, .98, .1, .12, .1, P.g, bt); }
  if (kind === 'martelo') { g.box(0, 0, .35, .08, .08, 1.4, P.c, bt); g.box(0, 0, 1.02, .36, .72, .4, P.l, bt); g.box(0, .4, 1.02, .42, .12, .46, P.d, bt); g.box(0, -.4, 1.02, .42, .12, .46, P.d, bt); g.box(0, 0, 1.02, .39, .2, .43, P.g, { ...bt, grad: 1 }); }
  if (kind === 'clava') { g.box(0, 0, .3, .1, .1, .9, '#5a4030', bt); g.box(0, 0, .86, .28, .28, .56, '#6f5138', { ...bt }); for (let i = 0; i < 6; i++) g.box(Math.cos(i) * .16, Math.sin(i) * .16, .72 + (i % 3) * .16, .08, .08, .08, '#aeb8ba', bt); }
  if (kind === 'picareta') { g.box(0, 0, .25, .06, .06, .95, '#6d4d35', bt); for (const s of [-1, 1]) { g.box(0, s * .17, .68, .09, .3, .1, P.l, { ...bt, rx: s * .25 }); g.box(0, s * .38, .61, .07, .2, .08, P.d, { ...bt, rx: s * .55 }); } g.box(0, 0, .69, .12, .14, .13, P.d, bt); }
  if (kind === 'machado') { g.box(0, 0, .25, .06, .06, .9, '#6d4d35', bt); g.box(0, .16, .62, .06, .28, .22, P.l, bt); g.box(0, .3, .62, .04, .06, .32, '#dfe6ea', bt); }
  if (kind === 'pedra') { g.box(0, 0, .08, .22, .2, .22, '#8b8a80', { ...bt, ry: .5 }); }
  if (g.empty) return null;
  const m = new THREE.Mesh(g.build(), wmat()); m.castShadow = true; return m;
}

/* ---------- locomoção ---------- */
export function poseHuman(R, s, dt) {
  // s: {fwd, side (velocidade local), run, ground, vy, block, guard, dodge, stun, dead, talk, sit, armed}
  const sp = Math.hypot(s.fwd, s.side); R.t += dt; const t = R.t; const amp = Math.min(1, sp / 5), run = s.run ? 1 : 0;
  R.phase += dt * (sp > .2 ? (4.2 + sp * .95) : 0); const ph = R.phase, S = Math.sin(ph), Cc = Math.cos(ph);
  R.begin();
  const dx = sp > .01 ? s.fwd / sp : 1, dz = sp > .01 ? s.side / sp : 0; const A = (34 + run * 18) * amp;
  R.r('lR', -S * A * dx, 0, S * A * .5 * dz); R.r('lL', S * A * dx, 0, -S * A * .5 * dz);
  R.r('sR', (Math.max(0, Cc) * 58 + 6) * amp * (1 + run * .3)); R.r('sL', (Math.max(0, -Cc) * 58 + 6) * amp * (1 + run * .3));
  R.p('ro', 0, -Math.abs(Cc) * .05 * amp + Math.sin(t * 2) * .008, 0);
  R.r('to', (6 + run * 14) * amp * dx + Math.sin(t * 2) * 1.2, S * 8 * amp, 0); R.r('hi', 0, -S * 6 * amp, 0); R.r('he', -(4 + run * 9) * amp * dx + Math.sin(t * 1.3) * 1.5, Math.sin(t * .6) * 5 * (1 - amp), 0);
  R.r('aR', S * A * .8 * dx, 0, -6); R.r('aL', -S * A * .8 * dx, 0, 6); R.r('fR', -14 - 34 * amp * (.6 + run)); R.r('fL', -14 - 34 * amp * (.6 + run));
  R.r('ca', 5 + 26 * amp * Math.max(0, dx) + Math.sin(t * 3) * 3 * (1 + amp)); R.r('cb', 3 + 16 * amp + Math.sin(t * 3.4 + 1) * 5 * (1 + amp));
  if (s.armed) { R.r('aR', -12, 0, -4); R.r('fR', -26); R.r('we', 44 + run * 26, 0, 0); }
  if (s.guard && !s.block) { R.r('to', 6, -16, 0); R.r('he', -4, 14, 0); R.r('aR', -14, 0, 0); R.r('fR', -22); R.r('we', -18, 0, 0); R.r('aL', -28, 0, 8); R.r('fL', -46); R.p('ro', 0, -.05, 0); R.r('lL', -14); R.r('sL', 16); R.r('sR', 12); }
  if (s.block) { R.r('to', 8, -10, 0); R.r('aR', -64, 26, 0); R.r('fR', -46, 0, 0); R.r('we', -30, 78, 0); R.r('aL', -72, -34, 0); R.r('fL', -58); R.p('ro', 0, -.08, 0); R.r('lL', -18); R.r('sL', 22); R.r('sR', 16); }
  if (!s.ground) { R.r('lR', s.vy > 0 ? -44 : -20); R.r('sR', s.vy > 0 ? 66 : 34); R.r('lL', s.vy > 0 ? -8 : -30); R.r('sL', 30); R.r('aR', -20, 0, -34); R.r('aL', -20, 0, 34); R.r('to', s.vy > 0 ? 4 : 12); R.r('ca', s.vy < 0 ? 40 : 0); }
  if (s.stun) { R.r('to', 22 + Math.sin(t * 9) * 5, Math.sin(t * 7) * 9, 0); R.r('he', 20, Math.sin(t * 6) * 16, 0); R.r('aR', 14, 0, -14); R.r('aL', 14, 0, 14); R.p('ro', 0, -.1, 0); R.r('lR', -16); R.r('sR', 26); R.r('lL', -10); R.r('sL', 24); }
  if (s.flinch) { R.r('to', -20 * s.flinch, 14 * s.flinch, 0); R.r('he', -16 * s.flinch); R.r('aL', -30 * s.flinch, 0, 24 * s.flinch); }
  if (s.talk) { R.r('aL', -34 - Math.sin(t * 3) * 14, 0, 8); R.r('fL', -50 - Math.sin(t * 3 + 1) * 16); R.r('he', Math.sin(t * 5) * 4); }
  if (s.sit) { R.p('ro', 0, -.42, 0); R.r('lR', -86, 0, -10); R.r('lL', -86, 0, 10); R.r('sR', 74); R.r('sL', 74); R.r('to', 10); R.r('aR', -34); R.r('aL', -34); R.r('fR', -40); R.r('fL', -40); }
  if (s.dead) { R.tgt.fill(0); for (let i = 0; i < R.n; i++) R.tgt[i * 9 + 6] = R.tgt[i * 9 + 7] = R.tgt[i * 9 + 8] = 1; R.r('sp', -88); R.p('ro', 0, -.66, 0); R.r('aR', -10, 0, -50); R.r('aL', -10, 0, 50); R.r('lR', 0, 0, -8); R.r('lL', -14, 0, 10); R.r('sL', 24); }
}
export function poseGolem(R, s, dt) {
  const sp = Math.hypot(s.fwd, s.side); R.t += dt; R.phase += dt * (sp > .1 ? 2.6 + sp * 1.1 : 0); const S = Math.sin(R.phase), a = Math.min(1, sp / 2.4), t = R.t;
  R.begin(); R.r('lR', -S * 26 * a); R.r('lL', S * 26 * a); R.r('sR', Math.max(0, Math.cos(R.phase)) * 30 * a); R.r('sL', Math.max(0, -Math.cos(R.phase)) * 30 * a);
  R.r('to', 6 + Math.sin(t * 1.6) * 2, S * 7 * a, S * 4 * a); R.r('aR', S * 18 * a - 6, 0, -8 - Math.sin(t * 1.6) * 2); R.r('aL', -S * 18 * a - 6, 0, 8 + Math.sin(t * 1.6) * 2); R.r('fR', -18); R.r('fL', -18); R.p('ro', 0, Math.abs(S) * .06 * a, 0);
  if (s.stun) { R.r('to', 26, Math.sin(t * 5) * 6, 0); R.r('he', 24); R.r('aR', 10); R.r('aL', 10); R.p('ro', 0, -.12, 0); R.r('lR', -20); R.r('sR', 30); R.r('lL', -20); R.r('sL', 30); }
  if (s.flinch) R.r('to', -8 * s.flinch, 8 * s.flinch, 0);
  if (s.dead) { R.r('sp', 78); R.p('ro', 0, -.4, .3); R.r('aR', -120); R.r('aL', -130); }
}
export function poseWolf(R, s, dt) {
  const sp = Math.hypot(s.fwd, s.side); R.t += dt; R.phase += dt * (sp > .1 ? 5 + sp * 1.1 : 0); const S = Math.sin(R.phase), Cc = Math.cos(R.phase), a = Math.min(1, sp / 6), t = R.t;
  R.begin(); const g = sp > 4; R.r('l1', S * 44 * a); R.r('l2', (g ? Math.sin(R.phase + .6) : -S) * 44 * a); R.r('l3', (g ? -Cc : -S) * 44 * a); R.r('l4', (g ? -Math.cos(R.phase + .6) : S) * 44 * a);
  R.r('bo', g ? S * 7 : 0); R.p('bo', 0, Math.abs(Cc) * .07 * a, 0); R.r('he', (s.guard ? 14 : 0) - S * 5 * a + Math.sin(t * 2) * 2, s.guard ? 0 : Math.sin(t * .8) * 16); R.r('ta', -10 + a * -30, Math.sin(t * 5) * 14);
  if (s.stun) { R.r('he', 30, Math.sin(t * 8) * 20); R.p('bo', 0, -.16, 0); R.r('l1', -30); R.r('l2', -30); R.r('l3', 30); R.r('l4', 30); }
  if (s.flinch) R.r('bo', -10 * s.flinch, 12 * s.flinch); if (s.dead) { R.r('ro', 0, 0, 86); R.p('ro', .3, .2, 0); }
}
export function poseSlime(R, s, dt) {
  R.t += dt; const t = R.t; R.begin(); let y = 1 + Math.sin(t * 3) * .05; if (s.squash !== undefined) y = s.squash; if (s.stun) y = .55 + Math.sin(t * 12) * .06; if (s.flinch) y *= 1 - .3 * s.flinch; if (s.dead) y = .12;
  const x = 1 / Math.sqrt(y); R.s('bo', x, y, x); R.r('tp', Math.sin(t * 4) * 5, 0, Math.cos(t * 3.4) * 5);
}
