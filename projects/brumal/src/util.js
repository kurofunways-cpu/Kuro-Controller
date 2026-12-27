import * as THREE from 'three';
import { NOVO, materia, tom, rochedo, ehRocha } from './estilo.js';
export const TAU = Math.PI * 2;
export const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
export const clamp01 = v => v < 0 ? 0 : v > 1 ? 1 : v;
export const lerp = (a, b, t) => a + (b - a) * t;
export const damp = (a, b, k, dt) => a + (b - a) * (1 - Math.exp(-k * dt));
export const smooth = (a, b, x) => { const t = clamp01((x - a) / (b - a)); return t * t * (3 - 2 * t); };
export const wrapA = a => { a = (a + Math.PI) % TAU; if (a < 0) a += TAU; return a - Math.PI; };
export const dampA = (a, b, k, dt) => a + wrapA(b - a) * (1 - Math.exp(-k * dt));
export const turnTo = (a, b, max) => { const d = wrapA(b - a); return Math.abs(d) <= max ? b : a + Math.sign(d) * max; };
export const dist2 = (ax, az, bx, bz) => Math.hypot(ax - bx, az - bz);
export const pick = (arr, r = Math.random) => arr[(r() * arr.length) | 0];
export const rand = (a, b, r = Math.random) => a + (b - a) * r();
export function rng(seed) {
  let s = seed >>> 0;
  return () => { s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
export function hash2(x, y) { let h = Math.imul(x | 0, 374761393) + Math.imul(y | 0, 668265263); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; }
export function noise(x, y) {
  const xi = Math.floor(x), yi = Math.floor(y); const fx = x - xi, fy = y - yi;
  const u = fx * fx * (3 - 2 * fx), v = fy * fy * (3 - 2 * fy);
  const a = hash2(xi, yi), b = hash2(xi + 1, yi), c = hash2(xi, yi + 1), d = hash2(xi + 1, yi + 1);
  return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
}
export const fbm = (x, y) => noise(x, y) * .55 + noise(x * 2.1 + 7, y * 2.1 + 3) * .3 + noise(x * 4.3 + 1, y * 4.3 + 9) * .15;

const colCache = new Map();
export function C(hex) { let c = colCache.get(hex); if (!c) { c = new THREE.Color(hex); colCache.set(hex, c); } return c; }

// Construtor de malhas: junta muitas caixas coloridas numa geometria só (menos desenho por quadro).
const _c = new THREE.Color(), _d = new THREE.Color(), _v = new THREE.Vector3(), _n = new THREE.Vector3(), _nm = new THREE.Matrix3();
const _e = new THREE.Euler(), _q = new THREE.Quaternion(), _p = new THREE.Vector3(), _s = new THREE.Vector3(1, 1, 1);
const FACES = [ // normal, 4 cantos (sinais)
  [[1, 0, 0], [1, -1, 1], [1, -1, -1], [1, 1, -1], [1, 1, 1]],
  [[-1, 0, 0], [-1, -1, -1], [-1, -1, 1], [-1, 1, 1], [-1, 1, -1]],
  [[0, 1, 0], [-1, 1, 1], [1, 1, 1], [1, 1, -1], [-1, 1, -1]],
  [[0, 0, 1], [-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]],
  [[0, 0, -1], [1, -1, -1], [-1, -1, -1], [-1, 1, -1], [1, 1, -1]],
  [[0, -1, 0], [-1, -1, -1], [1, -1, -1], [1, -1, 1], [-1, -1, 1]],
];
export class GeoB {
  constructor() { this.mx = []; this.uvm = []; this.pos = []; this.nor = []; this.col = []; this.idx = []; this.skin = null; this.bone = 0; this.glow = null; }
  mat(x, y, z, rx = 0, ry = 0, rz = 0) { _e.set(rx, ry, rz, 'YXZ'); _q.setFromEuler(_e); return new THREE.Matrix4().compose(_p.set(x, y, z), _q, _s); }
  // o: {rx,ry,rz, taper, tx,tz, grad, bottom, m}
  box(x, y, z, sx, sy, sz, color, o = {}) {
    if (NOVO && !this.skin && !o.m && !o.rx && !o.rz && o.taper < .9 && Math.min(sx, sz) >= 3.2 && sy >= 3.2 && ehRocha(color)) return rochedo(this, x, y, z, sx, sy, sz, color, o);
    const mid = NOVO ? (o.mid ?? materia(color, sx, sy, sz)) : 0, ac = NOVO ? (Math.abs(x * 7.3 + z * 3.1 + y * 5.7) * 10 | 0) & 63 : 0;
    let m = this.mat(x, y, z, o.rx || 0, o.ry || 0, o.rz || 0);
    if (o.m) m = new THREE.Matrix4().multiplyMatrices(o.m, m);
    _nm.getNormalMatrix(m);
    const c = NOVO && o.grad !== 1 ? tom(_c.copy(C(color))) : C(color), g = o.grad ?? .82, tp = o.taper ?? 1, tz = o.taperZ ?? tp;
    for (let f = 0; f < 6; f++) {
      if (f === 5 && !o.bottom) continue;
      const F = FACES[f], b = this.pos.length / 3;
      _n.set(F[0][0], F[0][1], F[0][2]);
      if (tp !== 1 && F[0][1] === 0) _n.y = (1 - tp) * .5 * (sx / sy);
      _n.applyMatrix3(_nm).normalize();
      for (let k = 1; k < 5; k++) {
        const top = F[k][1] > 0;
        _v.set(F[k][0] * sx / 2 * (top ? tp : 1) + (top ? (o.shX || 0) : 0), F[k][1] * sy / 2, F[k][2] * sz / 2 * (top ? tz : 1) + (top ? (o.shZ || 0) : 0)).applyMatrix4(m);
        this.pos.push(_v.x, _v.y, _v.z); this.nor.push(_n.x, _n.y, _n.z);
        const s = top ? 1 : g; this.col.push(c.r * s, c.g * s, c.b * s);
        if (NOVO) { const F0 = F[k], ax = f < 2 ? 0 : f === 2 || f === 5 ? 1 : 2; let u = ax === 0 ? F0[2] : F0[0], hu = (ax === 0 ? sz : sx) / 2, v = ax === 1 ? F0[2] : F0[1], hv = (ax === 1 ? sz : sy) / 2; if (hu > hv && (mid === 6 || mid === 23)) { let q = u; u = v; v = q; q = hu; hu = hv; hv = q; } this.uvm.push(u * hu, v * hv, hu, hv); this.mx.push(mid, 0, 0, ac); }
        if (this.skin) this.skin.push(this.bone);
      }
      this.idx.push(b, b + 1, b + 2, b, b + 2, b + 3);
    }
    return this;
  }
  // telhado / tenda: prisma triangular ao longo de Z
  prism(x, y, z, sx, sy, sz, color, o = {}) {
    let m = this.mat(x, y, z, o.rx || 0, o.ry || 0, o.rz || 0);
    if (o.m) m = new THREE.Matrix4().multiplyMatrices(o.m, m);
    _nm.getNormalMatrix(m);
    const c = NOVO ? tom(_c.copy(C(color))) : C(color), c2 = NOVO ? tom(_d.copy(C(o.end || color))) : C(o.end || color), hx = sx / 2, hz = sz / 2, sl = Math.hypot(hx, sy), pm = NOVO ? (o.end === '#3a2d28' ? 1 : 19) : 0;
    const quad = (pts, n, col, uv) => {
      const b = this.pos.length / 3; _n.set(...n).applyMatrix3(_nm).normalize();
      for (const p of pts) { _v.set(...p).applyMatrix4(m); this.pos.push(_v.x, _v.y, _v.z); this.nor.push(_n.x, _n.y, _n.z); const s = p[1] > 0 ? 1 : .8; this.col.push(col.r * s, col.g * s, col.b * s); if (this.skin) this.skin.push(this.bone); if (NOVO) { if (uv) this.uvm.push(p[2], (p[1] > 0 ? 1 : -1) * sl / 2, hz, sl / 2); else this.uvm.push(p[0], p[1] - sy / 2, hx, sy / 2); this.mx.push(uv ? pm : pm === 1 ? 1 : 6, 0, 0, 5); } }
      this.idx.push(b, b + 1, b + 2); if (pts.length > 3) this.idx.push(b, b + 2, b + 3);
    };
    quad([[hx, 0, hz], [hx, 0, -hz], [0, sy, -hz], [0, sy, hz]], [sy, hx, 0], c, 1);
    quad([[-hx, 0, -hz], [-hx, 0, hz], [0, sy, hz], [0, sy, -hz]], [-sy, hx, 0], c, 1);
    quad([[-hx, 0, hz], [hx, 0, hz], [0, sy, hz]], [0, 0, 1], c2);
    quad([[hx, 0, -hz], [-hx, 0, -hz], [0, sy, -hz]], [0, 0, -1], c2);
    return this;
  }
  tri(a, b, c, col, cb, cc) {
    const i = this.pos.length / 3;
    const ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
    let nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx; const l = Math.hypot(nx, ny, nz) || 1; nx /= l; ny /= l; nz /= l;
    this.pos.push(...a, ...b, ...c); for (let k = 0; k < 3; k++) this.nor.push(nx, ny, nz);
    this.col.push(col.r, col.g, col.b); cb = cb || col; cc = cc || col; this.col.push(cb.r, cb.g, cb.b, cc.r, cc.g, cc.b);
    if (NOVO) for (let k = 0; k < 3; k++) { this.mx.push(5, 0, 0, 0); this.uvm.push(0, 0, 0, 0); }
    this.idx.push(i, i + 1, i + 2);
  }
  build() {
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(this.pos, 3));
    g.setAttribute('normal', new THREE.Float32BufferAttribute(this.nor, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(this.col, 3));
    if (NOVO) { g.setAttribute('mx', new THREE.BufferAttribute(new Uint8Array(this.mx), 4)); g.setAttribute('uvm', new THREE.Float32BufferAttribute(this.uvm, 4)); }
    if (this.skin) {
      const n = this.skin.length, si = new Uint16Array(n * 4), sw = new Float32Array(n * 4);
      for (let i = 0; i < n; i++) { si[i * 4] = this.skin[i]; sw[i * 4] = 1; }
      g.setAttribute('skinIndex', new THREE.BufferAttribute(si, 4)); g.setAttribute('skinWeight', new THREE.BufferAttribute(sw, 4));
    }
    g.setIndex(this.pos.length / 3 > 65535 ? new THREE.Uint32BufferAttribute(this.idx, 1) : new THREE.Uint16BufferAttribute(this.idx, 1));
    g.computeBoundingSphere();
    return g;
  }
  get empty() { return !this.pos.length; }
}
