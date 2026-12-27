import { NOVO, molde, tem, modelo, heroi, matN, OSSOS } from './estilo.js';
import * as THREE from 'three';
import { GeoB, damp, clamp01, wrapA, TAU } from './util.js';
const D = Math.PI / 180; const geoCache = new Map();

/* ---------- esqueleto com peças rígidas: um desenho por personagem ---------- */
export class Rig {
  constructor(def, build, o = {}) {
    let G0 = null, gen = false; if (NOVO) { gen = def.some(d => d[0] === 'pR') && def.some(d => d[0] === 'hL'); if (o._geo) G0 = o._geo; else if (molde.id && tem(molde.id)) G0 = modelo(molde.id, 1); molde.id = null; if (G0 && gen) def = OSSOS.gente; }
    this.names = def.map(d => d[0]); this.ix = {}; this.names.forEach((n, i) => this.ix[n] = i);
    const abs = {}; def.forEach(d => abs[d[0]] = d[2]);
    let geo = G0 || (o.key && geoCache.get(o.key));
    if (!geo) { const g = new GeoB(); g.skin = []; build((bone, fn) => { g.bone = this.ix[bone]; fn(g); }, g); geo = g.build(); if (o.key) geoCache.set(o.key, geo); }
    this.shared = G0 ? !o._geo : !!o.key; this.novo = !!G0;
    this.mat = NOVO ? matN({ duplo: 1 }) : new THREE.MeshLambertMaterial({ vertexColors: true, emissive: '#000000' });
    this.mesh = new THREE.SkinnedMesh(geo, this.mat); this.mesh.frustumCulled = false; this.mesh.castShadow = true; this.mesh.receiveShadow = !!o.recv;
    this.bones = def.map(d => { const b = new THREE.Bone(); b.rotation.order = 'YXZ'; return b; });
    def.forEach((d, i) => { const p = d[1] ? abs[d[1]] : [0, 0, 0]; this.bones[i].position.set(d[2][0] - p[0], d[2][1] - p[1], d[2][2] - p[2]); if (d[1]) this.bones[this.ix[d[1]]].add(this.bones[i]); else this.mesh.add(this.bones[i]); });
    this.rest = this.bones.map(b => b.position.clone());
    this.mesh.updateMatrixWorld(true); this.mesh.bind(new THREE.Skeleton(this.bones));
    const n = def.length; this.n = n; this.cur = new Float32Array(n * 9); this.tgt = new Float32Array(n * 9);
    for (let i = 0; i < n; i++) for (let k = 6; k < 9; k++) this.cur[i * 9 + k] = this.tgt[i * 9 + k] = 1;
    this.scale = (o.scale || 1) * (G0 && gen ? 1.07 : 1); this.mesh.scale.setScalar(this.scale); this.phase = 0; this.flash = 0; this.held = null; this.flashC = new THREE.Color('#ffffff');
    this.clip = null; this.clipP = 0; this.t = Math.random() * 9;
  }
  dispose() { if (this.held && !NOVO) this.held.traverse(o => { if (o.geometry) o.geometry.dispose(); }); if (!this.shared) this.mesh.geometry.dispose(); this.mat.dispose(); this.mesh.skeleton.dispose(); this.mesh.removeFromParent(); }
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
export const clip = (keys, out) => {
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
  sacar: clip([[0, { aR: [-60, 0, 0], fR: [-60, 0, 0] }], [1, { aR: [-172, 14, 0], fR: [-118, 0, 0], we: [-60, 0, 0], to: [6, -12, 0], he: [0, 14, 0] }], [1.5, { aR: [-168, 10, 0], fR: [-124, 0, 0], we: [-50, 0, 0] }], [2, { aR: [-70, -20, 0], fR: [-20, 0, 0], we: [70, 0, 0], to: [4, 8, 0] }, 1], [3, {}]]),
  beber: clip([[0, { aL: [-60, -20, 0], fL: [-90, 0, 0], he: [0, 0, 0] }], [1, { aL: [-104, -34, 0], fL: [-104, 0, 0], he: [-28, 0, 0], to: [-8, 0, 0] }], [2, { aL: [-112, -34, 0], he: [-34, 0, 0] }], [3, {}]]),
  arremesso: clip([[0, { aR: [-60, -60, 0], fR: [-90, 0, 0], to: [0, -30, 0] }], [1, { aR: [-150, -50, 0], fR: [-80, 0, 0], to: [-10, -46, 0], aL: [-80, 10, 0] }], [1.4, { aR: [-70, 20, 0], fR: [-6, 0, 0], to: [22, 30, 0], aL: [10, 0, 20] }, 1], [3, {}]]),
  saltoAr: clip([[0, { ro: [0, 0, 0], to: [10, 0, 0], lR: [-40, 0, 0], sR: [80, 0, 0], lL: [-40, 0, 0], sL: [80, 0, 0], aR: [-30, 0, -30], fR: [-30, 0, 0], aL: [-30, 0, 30], fL: [-30, 0, 0] }], [1, { ro: [0, 0, 0, 0, -.34, 0], to: [36, 0, 0], lR: [-70, 0, 0], sR: [100, 0, 0], lL: [-70, 0, 0], sL: [100, 0, 0], aR: [40, 0, -30], aL: [40, 0, 30] }], [1.2, { ro: [0, 0, 0], to: [-16, 0, 0], aR: [-190, 0, 0], fR: [-20, 0, 0], we: [-10, 0, 0], aL: [-180, 0, 0], lR: [-60, 0, 0], sR: [70, 0, 0], lL: [10, 0, 0], sL: [60, 0, 0] }], [1.85, { to: [-20, 0, 0] }], [2, { aR: [-46, 0, 0], we: [60, 0, 0], aL: [-50, 0, 0], to: [48, 0, 0], ro: [0, 0, 0, 0, -.34, 0], lR: [-70, 0, 0], sR: [100, 0, 0], lL: [-30, 0, 0], sL: [90, 0, 0] }, 1], [2.6, {}], [3, { ro: [0, 0, 0] }]], 2.6),
  investida: clip([[0, { to: [20, -30, 0], aR: [20, -40, 0], fR: [-90, 0, 0], we: [70, 0, 0], aL: [-60, 0, 0], fL: [-60, 0, 0] }], [1, { to: [40, -44, 0], aR: [44, -20, 0], fR: [-100, 0, 0], ro: [0, 0, 0, 0, -.2, -.1], aL: [-80, 10, 0] }], [1.12, { to: [50, 14, 0], aR: [-92, 0, 0], fR: [-2, 0, 0], we: [90, 0, 0], ro: [0, 0, 0, 0, -.16, .1], aL: [50, 0, 30] }, 1], [2, {}], [3, { ro: [0, 0, 0] }]]),
  varrer: clip([[0, { aR: [-60, -70, 0], fR: [-20, 0, 0], to: [8, -40, 0], aL: [-20, 0, 30] }], [1, { aR: [-66, -120, 0], fR: [-20, 0, 0], to: [10, -64, 0], hi: [0, -20, 0] }], [1.8, { aR: [-66, 70, 0], fR: [-6, 0, 0], to: [18, 56, 0], hi: [0, 24, 0], aL: [20, 0, 50] }, 1], [3, {}]]),
  arco: clip([[0, { aL: [-60, 30, 0], fL: [-20, 0, 0], aR: [-60, -20, 0], fR: [-90, 0, 0], to: [0, -30, 0], he: [0, 28, 0] }], [1, { aL: [-88, 46, 0], fL: [0, 0, 0], aR: [-84, -52, 0], fR: [-112, 0, 0], to: [-3, -52, 0], he: [0, 50, 0] }], [1.3, { aR: [-70, -96, 0], fR: [-60, 0, 0], to: [-6, -58, 0] }, 1], [3, {}]]),
  tiro: clip([[0, { aR: [-60, -8, 0], fR: [-40, 0, 0], we: [70, 0, 0], to: [0, -14, 0], aL: [-10, 0, 20] }], [1, { aR: [-90, 4, 0], fR: [0, 0, 0], we: [88, 0, 0], to: [-2, -22, 0], he: [0, 18, 0] }], [1.3, { aR: [-122, 4, 0], fR: [-22, 0, 0], we: [70, 0, 0], to: [-12, -26, 0] }, 1], [2.1, { aR: [-92, 4, 0], fR: [0, 0, 0] }], [3, {}]]),
  cajado: clip([[0, { aR: [-70, -20, 0], fR: [-60, 0, 0], we: [-10, 0, 0], aL: [-40, 0, 20], to: [0, -12, 0] }], [1, { aR: [-150, -10, 0], fR: [-30, 0, 0], we: [-20, 0, 0], aL: [-70, 20, 20], fL: [-40, 0, 0], to: [-14, -18, 0], he: [-6, 0, 0] }], [1.5, { aR: [-80, 10, 0], fR: [-4, 0, 0], we: [70, 0, 0], aL: [10, 0, 34], to: [18, 16, 0] }, 1], [3, {}]]),
  soco1: clip([[0, { aR: [-40, -20, 0], fR: [-110, 0, 0], aL: [-60, 10, 0], fL: [-100, 0, 0], to: [4, -26, 0] }], [1, { aR: [10, -30, 0], fR: [-124, 0, 0], to: [4, -44, 0], hi: [0, -14, 0] }], [1.6, { aR: [-90, 14, 0], fR: [-4, 0, 0], we: [80, 0, 0], to: [14, 40, 0], hi: [0, 16, 0], aL: [10, 0, 14] }, 1], [3, {}]]),
  soco2: clip([[0, { aL: [-40, 20, 0], fL: [-110, 0, 0], aR: [-60, -10, 0], fR: [-100, 0, 0], to: [4, 26, 0] }], [1, { aL: [10, 30, 0], fL: [-124, 0, 0], to: [4, 44, 0], hi: [0, 14, 0] }], [1.6, { aL: [-90, -14, 0], fL: [-4, 0, 0], to: [14, -40, 0], hi: [0, -16, 0], aR: [10, 0, -14] }, 1], [3, {}]]),
  chute: clip([[0, { sp: [0, 0, 0], lR: [20, 0, 0], sR: [60, 0, 0], to: [6, -20, 0], aL: [-50, 0, 30], aR: [-30, 0, -40] }], [1, { sp: [0, -40, 0], lR: [30, 0, 0], sR: [100, 0, 0], to: [10, -30, 0] }], [1.7, { sp: [0, 360, 0], lR: [-104, 0, -16], sR: [4, 0, 0], to: [-26, 20, 0], aL: [20, 0, 60], aR: [20, 0, -60] }, 1], [2.3, { sp: [0, 360, 0], lR: [-60, 0, 0], sR: [60, 0, 0] }], [3, { sp: [0, 360, 0] }]]),
  tocar: clip([[0, { aR: [-80, 10, 0], fR: [-90, 0, 0], we: [-10, 0, 0], to: [-4, 0, 0] }], [1, { aR: [-104, 30, 0], fR: [-104, 0, 0], we: [-40, 0, 0], to: [-14, 0, 0], he: [-14, 0, 0], aL: [-90, -20, 0], fL: [-60, 0, 0] }], [2, { to: [12, 0, 0], he: [6, 0, 0] }], [3, {}]]),
  mordida: clip([[0, { bo: [0, 0, 0], he: [0, 0, 0], ja: [0, 0, 0] }], [1, { bo: [11, 0, 0, 0, -.16, -.2], he: [-26, 0, 0], ja: [34, 0, 0], l1: [-34, 0, 0], l2: [-34, 0, 0], l3: [-40, 0, 0], l4: [-40, 0, 0], k3: [50, 0, 0], k4: [50, 0, 0] }], [1.35, { bo: [-15, 0, 0, 0, .1, .24], he: [12, 0, 0], ja: [40, 0, 0], l1: [-78, 0, 0], l2: [-78, 0, 0], l3: [50, 0, 0], l4: [50, 0, 0], k3: [0, 0, 0], k4: [0, 0, 0] }, 1], [2, { bo: [7, 0, 0, 0, 0, .1], he: [16, 0, 0], ja: [0, 0, 0], l1: [-20, 0, 0], l2: [-20, 0, 0], l3: [10, 0, 0], l4: [10, 0, 0] }], [3, {}]]),
  patada: clip([[0, { bo: [0, 0, 0], l1: [0, 0, 0], k1: [0, 0, 0], he: [0, 0, 0] }], [1, { bo: [-20, -26, 0, 0, .1, 0], l1: [-124, -30, 0], k1: [-30, 0, 0], he: [10, 24, 0], ja: [30, 0, 0] }], [1.6, { bo: [8, 30, 0, 0, -.05, .2], l1: [-60, 50, 0], k1: [0, 0, 0], he: [0, -20, 0] }, 1], [3, {}]]),
  empina: clip([[0, { bo: [0, 0, 0], l1: [0, 0, 0], l2: [0, 0, 0] }], [1, { bo: [-54, 0, 0, 0, .5, -.3], tr: [44, 0, 0], l1: [-60, 0, 0], l2: [-60, 0, 0], k1: [50, 0, 0], k2: [50, 0, 0], he: [34, 0, 0], ja: [40, 0, 0] }], [1.6, { bo: [16, 0, 0, 0, -.18, .2], tr: [-10, 0, 0], l1: [-24, 0, 0], l2: [-24, 0, 0], k1: [0, 0, 0], k2: [0, 0, 0], he: [10, 0, 0] }, 1], [3, {}]], 2.5),
  galope: clip([[0, { bo: [0, 0, 0], he: [0, 0, 0] }], [1, { bo: [9, 0, 0, 0, -.14, -.25], he: [30, 0, 0], l1: [-20, 0, 0], l2: [10, 0, 0], ja: [10, 0, 0] }], [1.1, { bo: [5, 0, 0, 0, -.05, .2], he: [24, 0, 0] }, 1], [2, {}], [3, {}]]),
  pinca: clip([[0, { bo: [0, 0, 0], aR: [0, 0, 0], aL: [0, 0, 0] }], [1, { bo: [-14, 0, 0, 0, .06, -.2], aR: [-70, -40, 0], aL: [-70, 40, 0], fR: [0, 30, 0], fL: [0, -30, 0], he: [-14, 0, 0] }], [1.5, { bo: [12, 0, 0, 0, 0, .3], aR: [-6, 50, 0], aL: [-6, -50, 0], fR: [0, 0, 0], fL: [0, 0, 0], he: [16, 0, 0] }, 1], [3, {}]]),
  ferrao: clip([[0, { ta: [0, 0, 0], tb: [0, 0, 0], bo: [0, 0, 0] }], [1, { ta: [-34, 0, 0], tb: [-40, 0, 0], bo: [-8, 0, 0], he: [-20, 0, 0] }], [1.5, { ta: [60, 0, 0], tb: [70, 0, 0], bo: [12, 0, 0, 0, 0, .25], he: [20, 0, 0] }, 1], [3, {}]]),
  avanca: clip([[0, { bo: [0, 0, 0], aR: [0, 0, 0], aL: [0, 0, 0] }], [1, { bo: [-30, 0, 0, 0, .24, -.34], aR: [-120, 0, -30], aL: [-120, 0, 30], he: [-10, 0, 0], wR: [0, 0, 0], wL: [0, 0, 0] }], [1.3, { bo: [34, 0, 0, 0, -.2, .4], aR: [-60, 0, 10], aL: [-60, 0, -10], he: [10, 0, 0] }, 1], [2, {}], [3, {}]]),
  boteV: clip([[0, { s1: [0, 0, 0], s2: [0, 0, 0], s3: [0, 0, 0], s4: [0, 0, 0], he: [20, 0, 0], ja: [0, 0, 0] }], [1, { s1: [-16, 0, 0], s2: [-18, 0, 0], s3: [-10, 0, 0], s4: [10, 0, 0], he: [40, 0, 0], ja: [60, 0, 0] }], [1.6, { s1: [26, 0, 0], s2: [30, 0, 0], s3: [26, 0, 0], s4: [14, 0, 0], he: [-6, 0, 0], ja: [0, 0, 0] }, 1], [3, {}]]),
  cabecada: clip([[0, { to: [0, 0, 0], ro: [0, 0, 0] }], [1, { to: [-30, 0, 0], ro: [0, 0, 0, 0, 0, -.16], aR: [-60, 0, -40], aL: [-60, 0, 40], lR: [14, 0, 0], lL: [14, 0, 0], he: [-24, 0, 0] }], [1.4, { to: [46, 0, 0], ro: [0, 0, 0, 0, 0, .28], aR: [40, 0, -20], aL: [40, 0, 20], lR: [-40, 0, 0], lL: [20, 0, 0], he: [10, 0, 0] }, 1], [3, { ro: [0, 0, 0] }]]),
  mordeP: clip([[0, { he: [0, 0, 0], ja: [0, 0, 0], bo: [0, 0, 0] }], [1, { he: [-34, 0, 0], ja: [54, 0, 0], bo: [-12, 0, 0, 0, .1, -.2] }], [1.4, { he: [-10, 0, 0], ja: [60, 0, 0], bo: [8, 0, 0, 0, .1, .3] }, 1], [2, { he: [10, 0, 0], ja: [0, 0, 0] }], [3, {}]]),
  bica: clip([[0, { he: [0, 0, 0], bo: [0, 0, 0] }], [1, { he: [-40, 0, 0], bo: [-20, 0, 0, 0, .1, 0], wR: [0, 0, -90], wL: [0, 0, 90], ja: [30, 0, 0] }], [1.5, { he: [64, 0, 0], bo: [24, 0, 0, 0, 0, .2], ja: [0, 0, 0] }, 1], [3, {}]]),
  chicote: clip([[0, { t1: [0, 0, 0], t2: [0, 0, 0], u1: [0, 0, 0], u2: [0, 0, 0], bo: [0, 0, 0] }], [1, { t1: [-104, 0, 0], t2: [-104, 0, 0], u1: [-40, 0, 0], u2: [-40, 0, 0], bo: [-14, 0, 0], he: [-16, 0, 0] }], [1.6, { t1: [6, 0, 0], t2: [6, 0, 0], u1: [10, 0, 0], u2: [10, 0, 0], bo: [16, 0, 0], he: [14, 0, 0] }, 1], [3, {}]]),
  morder: clip([[0, { bo: [0, 0, 0], he: [0, 0, 0] }], [1, { bo: [10, 0, 0, 0, -.18, -.2], he: [-24, 0, 0], l1: [-30, 0, 0], l2: [-30, 0, 0], l3: [-50, 0, 0], l4: [-50, 0, 0] }], [1.3, { bo: [-14, 0, 0, 0, .1, .2], he: [10, 0, 0], l1: [-80, 0, 0], l2: [-80, 0, 0], l3: [50, 0, 0], l4: [50, 0, 0] }, 1], [2, { bo: [6, 0, 0, 0, 0, .1], l1: [-20, 0, 0], l2: [-20, 0, 0], l3: [10, 0, 0], l4: [10, 0, 0] }], [3, {}]]),
};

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
  const [a, b] = o.pal || ['#6fae7a', '#a7dba0'], t = o.topo || 'cogu', ol = o.olho || '#1d3230';
  return new Rig([['ro', null, [0, 0, 0]], ['bo', 'ro', [0, 0, 0]], ['tp', 'bo', [0, .5, 0]], ['ey', 'bo', [0, .42, .5]], ['tr', 'bo', [0, .3, -.5]]], on => {
    on('bo', g => { if (t === 'larva') { g.box(0, .32, .1, .8, .6, .7, a, { taper: .86, grad: .7 }); g.box(0, .3, -.42, .72, .54, .5, b, { taper: .86, grad: .7 }); } else { g.box(0, .34, 0, 1.1, .68, 1.1, a, { taper: .86, grad: .6 }); g.box(0, .1, 0, 1.22, .2, 1.22, a, { taper: .92, grad: .6 }); } if (t === 'cara') { for (const [x, y, z] of [[.3, .5, .54], [-.34, .3, .55]]) g.box(x, y, z, .2, .26, .04, b, { grad: 1 }); } g.box(0, .22, t === 'larva' ? .46 : .55, .22, .06, .03, ol); });
    on('ey', g => { const z = t === 'larva' ? .47 : .5; for (const s of [-1, 1]) { g.box(s * .2, .42, z, .17, .22, .06, ol, { grad: 1, bottom: true }); g.box(s * .2 + .03, .47, z + .035, .05, .07, .02, '#ffffff', { grad: 1, bottom: true }); } });
    on('tr', g => { if (t === 'larva') { g.box(0, .26, -.82, .58, .44, .44, a, { taper: .8, grad: .7 }); g.box(0, .22, -1.12, .38, .3, .3, b, { taper: .7, grad: .7 }); } });
    on('tp', g => {
      if (t !== 'larva') g.box(0, .78, 0, .72, .26, .72, b, { taper: .7 });
      if (t === 'cogu') { g.box(.12, .98, -.05, .3, .2, .3, '#b5533c', { taper: .5 }); g.box(.12, .88, -.05, .12, .14, .12, '#e6d9bf'); g.box(-.22, .92, .1, .16, .12, .16, '#b5533c', { taper: .5 }); }
      if (t === 'folha') { g.box(0, 1, 0, .06, .3, .06, '#4f7a42'); for (const s of [-1, 1]) g.box(s * .16, 1.16, 0, .3, .06, .18, '#6fa35a', { rz: s * .5, bottom: true }); }
      if (t === 'gota') { g.box(0, 1, 0, .3, .3, .3, b, { taper: .2, grad: 1 }); g.box(.3, .9, .2, .12, .12, .12, '#ffffff', { grad: 1 }); }
      if (t === 'espinho') for (let i = 0; i < 7; i++) g.box(Math.cos(i * .9) * .24, .98, Math.sin(i * .9) * .24, .13, .4, .13, a, { taper: .1, rz: -Math.cos(i * .9) * .5, rx: Math.sin(i * .9) * .5, grad: 1 });
      if (t === 'fogo') for (let i = 0; i < 5; i++) g.box((i - 2) * .14, 1 + (i % 2) * .1, (i % 3 - 1) * .1, .2, .44, .2, i % 2 ? '#ffd45e' : '#ff7a2a', { taper: .1, grad: 1, ry: i });
      if (t === 'laco') { for (const s of [-1, 1]) g.box(s * .15, .98, .1, .26, .2, .1, '#d8433b', { rz: s * .3, taper: .9, bottom: true }); g.box(0, .98, .12, .1, .1, .1, '#a83a30'); }
      if (t === 'concha') { g.box(0, 1.02, -.18, .7, .5, .6, '#9fc8dc', { taper: .6 }); g.box(0, 1.32, -.2, .34, .24, .3, '#7fb0c8', { taper: .4 }); for (const s of [-1, 1]) g.box(s * .22, .96, .36, .05, .34, .05, b, { rx: .3 }); }
      if (t === 'larva') { for (const s of [-1, 1]) g.box(s * .16, .76, .3, .05, .26, .05, b, { rz: -s * .4, rx: .3 }); }
    });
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
const wmat = () => NOVO ? matN({ duplo: 1 }) : new THREE.MeshLambertMaterial({ vertexColors: true });
// espadas com forma própria: comprimento, curva, ondas, dentes, ponta e guarda
function espadaNova(g, P, S) {
  const bt = { bottom: true }, L = S.len || .9, w = S.w || .13, n = S.seg || 4, z0 = S.guarda === 'nada' ? .12 : .18, gl = { bottom: true, grad: 1 }; const cy = t => (S.curva || 0) * t * t - (S.falsa ? 0 : 0), ang = t => -Math.atan((S.curva || 0) * 2 * t / L);
  const cabo = S.len > 1.2 ? .46 : S.len > 1 ? .36 : .27; g.box(0, 0, z0 - .04 - cabo / 2, .06, .075, cabo, P.c, bt); for (let i = 0; i < 4; i++) g.box(0, 0, z0 - .07 - i * cabo / 4.4, .068, .084, .022, i % 2 ? P.g : P.d, bt); if (S.guarda !== 'nada') g.box(0, 0, z0 - .06 - cabo, .09, .11, .07, P.g, { ...bt, rz: .785 });
  for (let i = 0; i < n; i++) { const t = (i + .5) / n, f = S.ponta === 'folha' ? .72 + Math.sin(t * Math.PI) * .5 : S.ponta === 'larga' ? .8 + t * .45 : S.ponta === 'reta' ? 1 : 1 - t * .34, off = S.onda ? (i % 2 ? S.onda : -S.onda) : 0, y = cy(t) * L + off, W = w * f; g.box(0, y, z0 + t * L, .05, W, L / n + .012, S.brilho && i % 2 ? S.brilho : P.l, { ...bt, rx: ang(t), ...(S.brilho ? { grad: 1 } : {}) }); g.box(0, y + W * .3, z0 + t * L, .057, W * .26, L / n + .012, P.d, { ...bt, rx: ang(t) }); if (S.fio) g.box(0, y - W * .5, z0 + t * L, .03, .018, L / n + .01, S.fio, { ...gl, rx: ang(t) }); }
  const ty = cy(1) * L, tz = z0 + L; if (S.ponta === 'seta') { g.box(0, 0, tz, .04, .22, .06, P.l, bt); g.box(0, 0, tz + .12, .04, .15, .2, P.g, { ...bt, taper: 1 }); g.box(0, 0, tz + .26, .035, .06, .12, P.l, bt); } else if (S.ponta === 'cristal') { for (const [a, b, c] of [[0, .24, .1], [.05, .16, .07], [-.05, .13, .06]]) g.box(0, ty + a, tz + b * .4, .05, c, b, S.brilho || P.l, gl); } else if (S.ponta !== 'reta') { const u = w * (S.ponta === 'larga' ? 1 : .6); g.box(0, ty + (S.curva ? .02 : 0), tz + .05, .046, u, .12, P.l, { ...bt, rx: ang(1) }); g.box(0, ty + (S.curva ? .05 : 0), tz + .13, .04, u * .5, .08, P.l, { ...bt, rx: ang(1) }); }
  if (S.dente) for (let i = 0; i < S.dente; i++) { const t = (i + .5) / S.dente; g.box(0, cy(t) * L - w * .52 * (1 - t * .3), z0 + t * L, .04, .09, .07, i % 2 ? P.l : P.d, { ...bt, rx: .7 }); } if (S.furo) for (let i = 0; i < S.furo; i++) g.box(0, w * .08, z0 + L * (S.furo === 1 ? .8 : .22 + i * .28), .062, w * .34, w * .34, '#14181a', { ...bt, rx: .4 }); if (S.faixa) { g.box(0, 0, z0 + L * .3, .06, w * .9, .06, S.faixa, bt); g.box(0, 0, z0 + L * .62, .06, w * .9, .06, S.faixa, bt); } if (S.falsa) { for (const s of [-1, 1]) g.box(0, s * .13, z0 + .16, .04, .1, .1, P.l, { ...bt, rx: s * .6 }); }
  const G = S.guarda, lg = S.larg || .34, z = z0 - .02; if (G === 'cruz') { g.box(0, 0, z, .09, lg, .07, P.g, bt); for (const s of [-1, 1]) g.box(0, s * lg * .5, z + .02, .1, .07, .1, P.g, { ...bt, rx: .785 }); } if (G === 'disco') g.box(0, 0, z, .2, .2, .04, P.g, { ...bt, rz: .785 }); if (G === 'concha') { g.box(0, -.06, z - .03, .16, .24, .06, P.g, bt); g.box(0, -.13, z - .14, .05, .05, .24, P.g, { ...bt, rx: -.3 }); } if (G === 'asa') for (const s of [-1, 1]) for (let i = 0; i < 3; i++) g.box(0, s * (.1 + i * .06), z + .03 + i * .045, .05, .1, .05, P.g, { ...bt, rx: s * -.5 }); if (G === 'motor') { g.box(0, .02, z - .02, .17, .24, .17, P.g, bt); g.box(.1, .06, z - .02, .05, .1, .1, P.d, bt); g.box(0, .17, z - .05, .05, .1, .05, '#23272b', bt); } if (G === 'osso') for (const s of [-1, 1]) { g.box(0, s * .12, z, .07, .2, .06, P.g, { ...bt, rx: s * .35 }); g.box(0, s * .22, z + .06, .08, .08, .08, P.g, bt); } if (G === 'folha') for (const s of [-1, 1]) g.box(0, s * .12, z + .01, .04, .2, .1, P.g, { ...bt, rx: s * -.6, taper: .4 }); if (G === 'cristal') for (const s of [-1, 1]) g.box(0, s * .13, z + .05, .07, .09, .22, P.g, { ...gl, rx: s * -.7 }); if (G === 'sol') for (let i = 0; i < 8; i++) { const a = i / 8 * TAU; g.box(Math.cos(a) * .02, Math.sin(a) * .15, z + Math.cos(a) * .08, .06, .12, .05, P.g, { ...gl, rx: a }); } if (G === 'relogio') { g.box(0, 0, z, .24, .24, .05, P.g, bt); g.box(0, 0, z, .26, .13, .055, '#f4f0e6', bt); g.box(0, .03, z + .03, .02, .09, .02, '#23272b', bt); } if (G === 'quadro') { for (const s of [-1, 1]) g.box(0, s * .17, z, .1, .06, .16, P.g, bt); g.box(0, 0, z - .07, .1, .4, .05, P.g, bt); g.box(0, 0, z + .07, .1, .4, .05, P.g, bt); }
}
export function weaponMesh(kind, pal = {}) {
  if (NOVO) { const k = 'w:' + kind + '|' + JSON.stringify(pal || {}); if (tem(k)) { const m = new THREE.Mesh(modelo(k), wmat()); m.castShadow = true; return m; } }
  if (pal.k) kind = pal.k; if (pal.sh) kind = 'nova';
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
  if (kind === 'espadao') { g.box(0, 0, -.04, .07, .08, .42, P.c, bt); g.box(0, 0, .2, .12, .46, .1, P.g, bt); g.box(0, 0, .88, .07, .26, 1.28, P.l, bt); g.box(0, .07, .88, .076, .07, 1.28, P.d, bt); g.box(0, 0, 1.58, .06, .18, .16, P.l, bt); g.box(0, 0, -.28, .11, .12, .1, P.g, bt); }
  if (kind === 'faca') { g.box(0, 0, 0, .06, .07, .2, P.c, bt); g.box(0, .03, .3, .03, .14, .4, '#dfe6ea', bt); }
  if (kind === 'arco') { g.box(0, 0, .04, .07, .26, .08, '#5a3a24', bt); for (const s of [-1, 1]) { g.box(0, s * .3, .02, .06, .4, .07, P.c, { ...bt, rx: s * .28 }); g.box(0, s * .62, -.12, .05, .34, .06, P.c, { ...bt, rx: s * .62 }); g.box(0, s * .76, -.22, .06, .08, .08, P.g, bt); } g.box(0, 0, -.22, .015, 1.5, .015, '#f2ead8', bt); }
  if (kind === 'cajado') { g.box(0, 0, .22, .07, .07, 1.6, P.c, bt); for (let i = 0; i < 4; i++) g.box(Math.cos(i * 1.57) * .11, Math.sin(i * 1.57) * .11, 1.08, .05, .05, .26, P.c, bt); g.box(0, 0, 1.14, .2, .2, .2, P.o || '#a8f0b0', { ...bt, grad: 1, rz: .785 }); g.box(0, 0, 1.14, .12, .12, .3, '#ffffff', { ...bt, grad: 1 }); g.box(0, 0, -.6, .09, .09, .08, P.g, bt); }
  if (kind === 'varinha') { g.box(0, 0, .16, .04, .04, .5, '#23202a', bt); g.box(0, 0, .44, .05, .05, .1, '#ffffff', bt); }
  if (kind === 'pistola') { g.box(0, -.05, .0, .07, .2, .1, P.c, { ...bt, rx: -.3 }); g.box(0, .05, .14, .08, .1, .34, P.c, bt); g.box(0, .08, .36, .06, .06, .44, P.l, bt); g.box(0, .13, .02, .04, .08, .06, P.d, bt); g.box(0, .08, .59, .08, .08, .05, P.g, bt); }
  if (kind === 'canhao') { g.box(0, .02, .3, .3, .3, .8, '#3a4148', bt); g.box(0, .02, .72, .36, .36, .1, '#59666a', bt); g.box(0, .02, .775, .2, .2, .02, '#14181a', bt); g.box(0, .02, -.12, .24, .24, .1, '#59666a', bt); }
  if (kind === 'bomba') { g.box(0, 0, .14, .3, .3, .3, '#23292e', { ...bt, ry: .4 }); g.box(0, .18, .14, .1, .1, .1, '#59666a', bt); g.box(0, .27, .16, .03, .12, .03, '#d8c08a', { ...bt, rx: .4 }); g.box(0, .35, .19, .07, .07, .07, '#ff9a3c', { ...bt, grad: 1 }); }
  if (kind === 'berrante') { for (let i = 0; i < 6; i++) g.box(0, .02 * i * i * .5, .1 + i * .13, .1 + i * .035, .1 + i * .035, .16, i % 2 ? '#e8d8a0' : '#cdb878', { ...bt, rx: -.12 * i }); g.box(0, 0, .02, .07, .07, .1, '#5a3a24', bt); g.box(0, .28, .86, .32, .32, .05, '#5a3a24', { ...bt, rx: -.7 }); }
  if (kind === 'rapieira') { g.box(0, 0, 0, .05, .06, .24, P.c, bt); g.box(0, 0, .13, .2, .2, .05, P.g, bt); g.box(0, -.07, .04, .04, .04, .22, P.g, bt); g.box(0, 0, .72, .03, .04, 1.12, P.l, bt); }
  if (kind === 'punho') { g.box(0, 0, .06, .24, .22, .22, P.l, bt); for (let i = 0; i < 3; i++) g.box((i - 1) * .08, .02, .2, .06, .1, .08, P.d, bt); }
  if (kind === 'foice') { g.box(0, 0, .3, .06, .06, 1.9, P.c, bt); for (let i = 0; i < 5; i++) g.box(0, .16 + i * .16, 1.2 - i * i * .025, .04, .2, .22 - i * .034, i % 2 ? '#dfe6ea' : P.l, { ...bt, rx: i * .14 }); g.box(0, .02, 1.2, .1, .12, .14, P.g, bt); }
  if (kind === 'tridente') { g.box(0, 0, .25, .06, .06, 1.9, P.c, bt); g.box(0, 0, 1.2, .05, .44, .08, P.l, bt); for (const y of [-.2, 0, .2]) { g.box(0, y, 1.42, .04, .06, .4, P.l, bt); g.box(0, y, 1.64, .05, .1, .08, P.d, bt); } }
  if (kind === 'martelo2' || kind === 'ancora') { g.box(0, 0, .4, .1, .1, 1.5, '#59666a', bt); g.box(0, 0, .02, .1, .5, .1, '#59666a', bt); g.box(0, 0, -.38, .1, .24, .08, '#8b989c', bt); for (const s of [-1, 1]) { g.box(0, s * .26, 1.06, .12, .5, .12, '#59666a', { ...bt, rx: s * .5 }); g.box(0, s * .5, .84, .14, .16, .26, '#8b989c', bt); } g.box(0, 0, 1.2, .14, .2, .14, '#8b989c', bt); }
  if (kind === 'clava2' || kind === 'chave') { g.box(0, 0, .3, .08, .12, 1, '#a9b6bb', bt); g.box(0, 0, .9, .1, .3, .22, '#8b989c', bt); for (const s of [-1, 1]) g.box(0, s * .13, 1.06, .1, .1, .22, '#a9b6bb', { ...bt, rx: s * .2 }); g.box(0, 0, .2, .09, .14, .3, '#d8433b', bt); }
  if (kind === 'pincel') { g.box(0, 0, .3, .07, .07, 1.5, '#a5713f', bt); g.box(0, 0, 1.08, .14, .14, .16, '#c3cdd2', bt); g.box(0, 0, 1.28, .18, .18, .3, '#e07ab0', { ...bt, grad: 1 }); g.box(0, 0, 1.46, .1, .1, .14, '#3f87d9', { ...bt, grad: 1 }); }
  if (kind === 'vassoura') { g.box(0, 0, .3, .06, .06, 1.5, '#a5713f', bt); g.box(0, 0, 1.08, .1, .2, .08, '#d8433b', bt); g.box(0, 0, 1.3, .12, .42, .38, '#d8b970', { ...bt }); }
  if (kind === 'colher') { g.box(0, 0, .3, .05, .05, 1, '#a5713f', bt); g.box(0, 0, .9, .1, .3, .32, '#c9a06a', bt); g.box(.04, 0, .9, .06, .2, .22, '#7a5030', bt); }
  if (kind === 'frasco') { g.box(0, 0, .12, .22, .3, .22, '#a8e05a', { ...bt, grad: 1 }); g.box(0, .2, .12, .1, .14, .1, '#cfe4e2', bt); g.box(0, .29, .12, .12, .06, .12, '#7a5334', bt); }
  if (kind === 'livro') { g.box(0, .02, .16, .4, .08, .32, '#8d2430', bt); g.box(0, .06, .16, .36, .06, .28, '#f2ead8', bt); }
  if (kind === 'cassetete') { g.box(0, 0, .26, .08, .08, .7, '#23202a', bt); g.box(0, -.1, .06, .06, .16, .06, '#23202a', bt); }
  if (kind === 'guarda_chuva') { g.box(0, 0, .3, .05, .05, 1.3, '#59666a', bt); g.box(0, 0, .7, .24, .24, .7, '#23202a', { ...bt }); g.box(0, 0, 1.1, .12, .12, .16, '#23202a', bt); g.box(0, -.08, -.3, .05, .18, .06, '#a5713f', bt); }
  if (kind === 'tacape') { g.box(0, 0, .16, .09, .09, .6, '#7a5334', bt); g.box(0, 0, .66, .2, .2, .5, '#8a6340', { ...bt }); g.box(.06, .08, .7, .12, .12, .2, '#a5713f', bt); g.box(0, 0, .93, .17, .17, .08, '#c39a68', bt); }
  if (g.empty && P.sh) espadaNova(g, P, P.sh);
  if (g.empty) return null;
  const m = new THREE.Mesh(g.build(), wmat()); m.castShadow = true; return m;
}

/* ---------- locomoção das criaturas ---------- */
export { human, poseHuman, HB, spring } from './gente.js';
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
  R.t += dt; const t = R.t, M = R.mv || (R.mv = { v: 0, y: 1 }), d = Math.min(dt, .04) || .001; R.begin(); let g = 1 + Math.sin(t * 3) * .04; if (s.squash !== undefined) g = s.squash; if (s.stun) g = .58 + Math.sin(t * 12) * .06; if (s.flinch) g -= .32 * s.flinch;
  M.v += ((g - M.y) * 240 - M.v * 11) * d; M.y = Math.max(.3, Math.min(1.7, M.y + M.v * d)); let y = s.dead ? .12 : M.y; const x = 1 / Math.sqrt(y), i = R.ix.bo * 9; R.s('bo', x, y, x); R.cur[i + 6] = R.cur[i + 8] = x; R.cur[i + 7] = y;
  R.r('bo', -M.v * 1.6, 0, Math.sin(t * 2.1) * 2); R.r('tp', Math.sin(t * 4) * 5 + M.v * 5, 0, Math.cos(t * 3.4) * 5); R.r('tr', Math.sin(t * 5) * 9, Math.sin(t * 3) * 14); R.s('ey', 1, Math.sin(t * 1.7) > .98 || s.stun ? .15 : 1, 1); if (s.guard) R.r('ey', 0, 0, 0);
}
