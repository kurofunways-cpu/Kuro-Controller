import * as THREE from 'three';
import { PASSAGENS } from './zonas.js';
import { NOVO, chao, matN, modelo, tem, sombraFolha, moita, matCapim, tom, ar } from './estilo.js';
const AGUA = `precision highp float; precision highp sampler2DArray; uniform sampler2DArray uTex; uniform vec3 uHor,uTopo,uSol,uSolC,fogC; varying float vD; varying vec3 vW; varying float vZ; uniform float t,fogN,fogF,light; void main(){ vec2 q=vW.xz; float a=texture(uTex,vec3(q*.045+vec2(t*.012,t*.006),9.)).r, b=texture(uTex,vec3(q*.13-vec2(t*.02,-t*.013),9.)).r, c0=texture(uTex,vec3(q*.41+vec2(t*.03,t*.02),9.)).r; vec3 n=normalize(vec3((a-.5)*.5+(b-.5)*.4+(c0-.5)*.25,1.,(b-.5)*.5-(a-.5)*.35+(c0-.5)*.2)), V=normalize(cameraPosition-vW), R=reflect(-V,n); float F=.04+.96*pow(1.-max(dot(n,V),0.),5.), d=clamp(vD/4.5,0.,1.); vec3 c=mix(vec3(.075,.085,.06),vec3(.008,.018,.024),d)*(.4+light*.6), s=mix(uHor,uTopo,smoothstep(0.,.45,R.y)); c=mix(c,s*.9,F*.9)+uSolC*pow(max(dot(R,uSol),0.),140.)*1.6; float fo=smoothstep(.5,.06,vD+sin(t*1.1+q.x*.4+q.y*.33)*.12+(b-.5)*.7); c=mix(c,vec3(.42,.42,.38)*light,fo*.5); float f=clamp((vZ-fogN)/(fogF-fogN),0.,1.); f=f*f*(3.-2.*f); gl_FragColor=vec4(mix(c,fogC,f),mix(.72,.97,max(max(d,f),F)));\n#include <colorspace_fragment>\n}`;
import { GeoB, C, clamp, clamp01, lerp, smooth, fbm, noise, rng, hash2, TAU } from './util.js';

export const SIZE = 528, CELL = 4, N = SIZE / CELL, HALF = SIZE / 2, CH = 22, NC = N / CH;
export const PLACES = {
  vila: { x: 0, z: 0, r: 36, h: 3.2, nome: 'Vila Candeia' },
  acamp: { x: -104, z: -22, r: 19, h: 5.4, nome: 'Acampamento dos Ladrões' },
  ninho: { x: -148, z: -104, r: 24, h: 9, nome: 'Ninho da Gralha' },
  trono: { x: 62, z: -178, r: 26, h: 16, nome: 'Trono de Geada' },
  nilo: { x: 4, z: -122, r: 8, h: 9.5, nome: 'Abrigo do Nilo' },
  pier: { x: 56, z: 160, r: 9, h: 1.7, nome: 'Píer do Zé Brisa' },
  pedreira: { x: 118, z: 8, r: 9, h: 3.4, nome: 'Pedreira Funda' },
};
export const REGIONS = {
  campos: { nome: 'Campos de Candeia', sub: 'Capim alto e estrada batida' },
  bosque: { nome: 'Bosque Âmbar', sub: 'Aqui é sempre outono' },
  pedreira: { nome: 'Pedreira Funda', sub: 'A pedra se mexe quando ninguém olha' },
  brejo: { nome: 'Brejo do Sussurro', sub: 'Não responda às vozes' },
  neve: { nome: 'Alto Nevado', sub: 'O frio aqui tem dono' },
  vila: { nome: 'Vila Candeia', sub: 'A última luz antes da névoa' },
  acamp: { nome: 'Acampamento dos Ladrões', sub: 'Segure bem a bolsa' },
  ninho: { nome: 'Ninho da Gralha', sub: 'O Barão coleciona o que brilha' },
  trono: { nome: 'Trono de Geada', sub: 'Algo enorme respira devagar' },
};
const PATHS = [
  [[0, 14], [-20, 6], [-44, 2], [-78, -2], [-92, -12], [-104, -22], [-118, -44], [-132, -70], [-140, -86], [-148, -104]],
  [[14, 4], [40, 12], [70, 16], [90, 14], [118, 8]],
  [[4, 14], [6, 44], [4, 80], [-2, 108], [-14, 132]],
  [[-2, 108], [20, 126], [42, 146], [56, 160]],
  [[2, -14], [6, -44], [2, -78], [2, -100], [6, -122], [24, -144], [44, -160], [62, -178]],
];
export function pathDist(x, z) {
  let m = 1e9;
  for (const p of PATHS) for (let i = 0; i < p.length - 1; i++) {
    const [ax, az] = p[i], [bx, bz] = p[i + 1]; const dx = bx - ax, dz = bz - az;
    const t = clamp01(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz));
    const d = Math.hypot(x - ax - dx * t, z - az - dz * t); if (d < m) m = d;
  }
  return m;
}
function rawH(x, z) {
  const d = Math.hypot(x, z), R = 230 + (fbm(x * .012 + 50, z * .012 + 11) - .5) * 60;
  const edge = smooth(R, R - 30, d);
  let h = 2 + fbm(x * .018 + 3, z * .018) * 5;
  const sN = smooth(-78, -150, z), sF = smooth(-48, -96, x), sS = smooth(84, 116, z);
  h += sN * 10 + sN * fbm(x * .045, z * .045) * 5;
  h += sF * (fbm(x * .035 + 9, z * .035) * 6 - 1);
  h = lerp(h, .95 + (fbm(x * .05 + 31, z * .05) - .5) * 4.4, sS);
  const dq = Math.hypot(x - 118, z - 8);
  if (dq < 70) {
    const st = clamp((dq - 12) / 9.5, 0, 4), fl = Math.floor(st), fr = st - fl;
    const qh = 2.4 + (fl + smooth(.55, .95, fr)) * 2.1 + noise(x * .2, z * .2) * .5;
    let w = 1 - smooth(44, 68, dq);
    // rampa de entrada pelo oeste
    const ramp = smooth(9, 4, Math.abs(z - 13)) * (x < 118 ? 1 : 0);
    h = lerp(h, lerp(qh, 2.6 + noise(x * .1, z * .1) * .4, ramp), w);
  }
  h = lerp(-7, h, edge);
  for (const k in PLACES) { const f = PLACES[k]; const w = 1 - smooth(f.r, f.r + 15, Math.hypot(x - f.x, z - f.z)); if (w > 0) h = lerp(h, f.h, w); }
  for (const p of PASSAGENS) if (p.tipo !== 'barco') { const d2 = Math.hypot(x - p.x, z - p.z); if (d2 < 13) { if (p.h === undefined) { p.h = -99; p.h = Math.max(1.8, rawH(p.x, p.z)); } if (p.h > -90) h = lerp(h, p.h, 1 - smooth(6, 13, d2)); } }
  return h;
}
const H = new Float32Array((N + 1) * (N + 1));
export const ZB = []; // grades de altura das regiões novas, por índice
export function heightAt(x, z) {
  if (x > 1000) { const Z = ZB[Math.round(x / 2000)]; if (!Z) return 0; let gx = (x - Z.ox + Z.half) / CELL, gz = (z + Z.half) / CELL; gx = clamp(gx, 0, Z.N - .001); gz = clamp(gz, 0, Z.N - .001); const ix = gx | 0, iz = gz | 0, fx = gx - ix, fz = gz - iz, W = Z.N + 1, H = Z.H, a = H[iz * W + ix], c = H[iz * W + ix + 1], b = H[(iz + 1) * W + ix], d = H[(iz + 1) * W + ix + 1]; return fx + fz < 1 ? a + (c - a) * fx + (b - a) * fz : d + (b - d) * (1 - fx) + (c - d) * (1 - fz); }
  let gx = (x + HALF) / CELL, gz = (z + HALF) / CELL;
  gx = clamp(gx, 0, N - .001); gz = clamp(gz, 0, N - .001);
  const ix = gx | 0, iz = gz | 0, fx = gx - ix, fz = gz - iz, W = N + 1;
  const a = H[iz * W + ix], c = H[iz * W + ix + 1], b = H[(iz + 1) * W + ix], d = H[(iz + 1) * W + ix + 1];
  return fx + fz < 1 ? a + (c - a) * fx + (b - a) * fz : d + (b - d) * (1 - fx) + (c - d) * (1 - fz);
}
export function regionBase(x, z) {
  if (x > 1000) { const Z = ZB[Math.round(x / 2000)]; return Z ? Z.id : 'campos'; }
  const w = (noise(x * .03, z * .03) - .5) * 16;
  if (Math.hypot(x - 118, z - 8) < 62 + w * .4) return 'pedreira';
  if (z + w < -90 && x > -100 + w) return 'neve';
  if (z + w > 94) return 'brejo';
  if (x + w < -56) return 'bosque';
  return 'campos';
}
export function regionAt(x, z) {
  if (x > 1000) return regionBase(x, z);
  for (const k of ['vila', 'acamp', 'ninho', 'trono']) { const p = PLACES[k]; if (Math.hypot(x - p.x, z - p.z) < p.r + 4) return k; }
  return regionBase(x, z);
}

/* ---------- colisores ---------- */
const HC = 8; const hash = new Map();
const hk = (i, j) => (i + 512) * 2048 + (j + 512);
export const colliders = [];
export function addCol(c) {
  c.on = true; colliders.push(c);
  const r = c.r !== undefined ? c.r : Math.hypot(c.hx, c.hz);
  for (let i = Math.floor((c.x - r) / HC); i <= Math.floor((c.x + r) / HC); i++)
    for (let j = Math.floor((c.z - r) / HC); j <= Math.floor((c.z + r) / HC); j++) { const k = hk(i, j); let a = hash.get(k); if (!a) hash.set(k, a = []); a.push(c); }
  return c;
}
const boxCol = (x, z, sx, sz, ry, bottom, top, o) => addCol({ x, z, hx: sx / 2, hz: sz / 2, c: Math.cos(ry), s: Math.sin(ry), bottom, top, ...o });
const cirCol = (x, z, r, bottom, top, o) => addCol({ x, z, r, bottom, top, ...o });
const EMPTY = [];
const near = (x, z) => hash.get(hk(Math.floor(x / HC), Math.floor(z / HC))) || EMPTY;
const seen = [];
function gather(x, z, r) {
  seen.length = 0;
  const i0 = Math.floor((x - r) / HC), i1 = Math.floor((x + r) / HC), j0 = Math.floor((z - r) / HC), j1 = Math.floor((z + r) / HC);
  for (let i = i0; i <= i1; i++) for (let j = j0; j <= j1; j++) { const a = hash.get(hk(i, j)); if (a) for (const c of a) if (c.on && !seen.includes(c)) seen.push(c); }
  return seen;
}
export function groundAt(x, z, y, step = .55) {
  let g = heightAt(x, z);
  for (const c of near(x, z)) {
    if (!c.on || c.top > y + step || c.top <= g || c.noStand) continue;
    if (c.r !== undefined) { if (Math.hypot(x - c.x, z - c.z) < c.r) g = c.top; }
    else { const dx = x - c.x, dz = z - c.z; const lx = dx * c.c - dz * c.s, lz = dx * c.s + dz * c.c; if (Math.abs(lx) < c.hx && Math.abs(lz) < c.hz) g = c.top; }
  }
  return g;
}
// empurra um cilindro (raio r) para fora dos obstáculos; altera p.x/p.z
export function pushOut(p, r, height = 1.7, step = .55) {
  let hit = false;
  for (const c of gather(p.x, p.z, r)) {
    if (p.y + step >= c.top && !c.noStand) continue;
    if (p.y >= c.top || p.y + height < c.bottom) continue;
    if (c.r !== undefined) {
      const dx = p.x - c.x, dz = p.z - c.z, d = Math.hypot(dx, dz), R = c.r + r;
      if (d < R) { const k = d > .0001 ? R / d : 1; p.x = c.x + (d > .0001 ? dx * k : R); p.z = c.z + dz * k; hit = true; }
    } else {
      const dx = p.x - c.x, dz = p.z - c.z; let lx = dx * c.c - dz * c.s, lz = dx * c.s + dz * c.c;
      const cx = clamp(lx, -c.hx, c.hx), cz = clamp(lz, -c.hz, c.hz); const ox = lx - cx, oz = lz - cz, d = Math.hypot(ox, oz);
      if (d >= r) continue;
      if (d > .0001) { lx = cx + ox / d * r; lz = cz + oz / d * r; }
      else { const px = c.hx + r - Math.abs(lx), pz = c.hz + r - Math.abs(lz); if (px < pz) lx += Math.sign(lx || 1) * px; else lz += Math.sign(lz || 1) * pz; }
      p.x = c.x + lx * c.c + lz * c.s; p.z = c.z - lx * c.s + lz * c.c; hit = true;
    }
  }
  return hit;
}
export function blocked(x, y, z, pad = .25) {
  if (y < heightAt(x, z) + .2) return true;
  for (const c of near(x, z)) {
    if (!c.on || c.thin || y > c.top + pad || y < c.bottom - pad) continue;
    if (c.r !== undefined) { if (c.r > .8 && Math.hypot(x - c.x, z - c.z) < c.r + pad) return true; }
    else { const dx = x - c.x, dz = z - c.z; const lx = dx * c.c - dz * c.s, lz = dx * c.s + dz * c.c; if (Math.abs(lx) < c.hx + pad && Math.abs(lz) < c.hz + pad) return true; }
  }
  return false;
}

/* ---------- construção ---------- */
export const W = { novosPontos: [], passagens: [], nodes: [], chests: [], npcSpots: {}, fires: [], lamps: [], spawns: [], gates: {}, inst: [], solidMat: null };
const cols = {
  campos: ['#7fa35a', '#73964f', '#8aa95c'], bosque: ['#93703a', '#a67a38', '#7d6a3a'], pedreira: ['#9c8d77', '#8b7d6a', '#a99a80'],
  brejo: ['#5a6844', '#4d5a3f', '#65704a'], neve: ['#dfeaee', '#cfdfe6', '#ecf3f4'],
};
const ROCK = ['#6f7f82', '#64767a', '#7c8b8c'], SAND = '#d2c08e', DIRT = '#8d7350';

export function buildWorld(scene) {
  const R = rng(7717);
  const WW = N + 1;
  for (let j = 0; j <= N; j++) for (let i = 0; i <= N; i++) H[j * WW + i] = rawH(i * CELL - HALF, j * CELL - HALF);
  const chunks = []; for (let i = 0; i < NC * NC; i++) chunks.push(new GeoB());
  const chunkOf = (x, z) => chunks[clamp(Math.floor((z + HALF) / (CH * CELL)), 0, NC - 1) * NC + clamp(Math.floor((x + HALF) / (CH * CELL)), 0, NC - 1)];
  const glow = new GeoB();
  const tmp = new THREE.Color();
  // terreno
  const triCol = (x, z, h, ny, i, j, k) => {
    const reg = regionBase(x, z); const pal = cols[reg]; const v = hash2(i * 2 + k, j * 7 + 3);
    tmp.copy(C(pal[(v * pal.length) | 0]));
    const n = .93 + v * .12; tmp.multiplyScalar(n);
    if (ny < .8 && reg !== 'neve') tmp.lerp(C(ROCK[(v * 3) | 0]), .75); else if (ny < .72) tmp.lerp(C('#8fa3ad'), .7);
    if (h < 1 && reg !== 'brejo') tmp.lerp(C(SAND), smooth(1.15, .55, h));
    if (h < -.2) tmp.lerp(C('#4a6a62'), .5);
    const pd = pathDist(x, z); const pw = smooth(3.6 + v * 1.2, 1.6, pd); if (pw > 0) tmp.lerp(C(reg === 'neve' ? '#b9b0a2' : DIRT), pw * .85);
    const vd = Math.hypot(x, z); if (vd < 17 + v * 4) tmp.lerp(C(v > .5 ? '#98907c' : '#8b8472'), .8);
    for (const kk of ['acamp', 'ninho', 'trono']) { const p = PLACES[kk]; if (Math.hypot(x - p.x, z - p.z) < p.r - 1 + v * 3) tmp.lerp(C(kk === 'trono' ? '#a9c6d6' : kk === 'ninho' ? '#7a7468' : DIRT), .65); }
    return tmp.clone();
  };
  if (NOVO) chao({ N, CELL, H, half: HALF, area: 17, scene, blocos: 6, cor: (x, z, h, ny, i, j) => triCol(x, z, h, ny, i, j, 0), peso: (x, z, h, ny) => { const r = regionBase(x, z), pd = pathDist(x, z), n1 = noise(x * .11, z * .11), pw = smooth(4.2 + n1 * 2, 1.4, pd), vd = Math.hypot(x, z), pr = smooth(.9, .74, ny) + (r === 'pedreira' ? .35 : 0); let q = r === 'neve' ? [.05, 0, 0, 1] : r === 'pedreira' ? [.1, .8, .3, 0] : r === 'brejo' ? [.75, .35, 0, 0] : r === 'bosque' ? [.8, .3, 0, 0] : [1, .08, 0, 0]; if (h < 1.1 && r !== 'brejo') q = [0, 1, .1, 0]; for (const k of ['acamp', 'ninho', 'trono']) { const p = PLACES[k]; if (Math.hypot(x - p.x, z - p.z) < p.r) q = k === 'trono' ? [0, 0, .5, .7] : [.15, .8, .3, 0]; } if (vd < 19) q = [.15, .5, .55, 0]; return [q[0] * (1 - pw), q[1] + pw, q[2] + Math.max(0, pr), q[3] * (1 - pw * .8)]; } });
  else for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) {
    const x0 = i * CELL - HALF, z0 = j * CELL - HALF, x1 = x0 + CELL, z1 = z0 + CELL;
    const a = H[j * WW + i], c = H[j * WW + i + 1], b = H[(j + 1) * WW + i], d = H[(j + 1) * WW + i + 1];
    if (Math.max(a, b, c, d) < -5.5) continue;
    const g = chunkOf(x0 + 2, z0 + 2);
    const n1 = 1 / Math.hypot((c - a) / CELL, 1, (b - a) / CELL), n2 = 1 / Math.hypot((d - b) / CELL, 1, (d - c) / CELL);
    g.tri([x0, a, z0], [x0, b, z1], [x1, c, z0], triCol(x0 + 1.3, z0 + 1.3, (a + b + c) / 3, n1, i, j, 0));
    g.tri([x1, d, z1], [x1, c, z0], [x0, b, z1], triCol(x1 - 1.3, z1 - 1.3, (d + b + c) / 3, n2, i, j, 1));
  }
  const h = heightAt;
  const B = (x, y, z, sx, sy, sz, col, o) => chunkOf(x, z).box(x, y, z, sx, sy, sz, col, o);
  const G = (x, y, z, sx, sy, sz, col, o) => glow.box(x, y, z, sx, sy, sz, col, { grad: 1, bottom: true, ...o });
  const off = (x, z, ry, lx, lz) => [x + lx * Math.cos(ry) + lz * Math.sin(ry), z - lx * Math.sin(ry) + lz * Math.cos(ry)];

  /* montanhas em blocos */
  const mountain = (x, z, w, ht, n, kind) => {
    const snow = kind === 'neve', am = kind === 'bosque';
    const pal = snow ? ['#8fa9b5', '#9db5bf', '#84a0ad'] : am ? ['#7a7466', '#6d6a60', '#857c6b'] : kind === 'pedreira' ? ['#a08c70', '#917f66', '#ae9a7c'] : ROCK;
    for (let i = 0; i < n; i++) {
      const a = R() * TAU, d = i === 0 ? 0 : Math.sqrt(R()) * w * .75; const f = i === 0 ? 1 : 1 - d / w * .75;
      const bx = x + Math.cos(a) * d, bz = z + Math.sin(a) * d, sx = w * (.45 + R() * .45), sz = w * (.45 + R() * .45), bh = ht * f * (.75 + R() * .35), ry = (R() - .5) * .9;
      const g0 = h(bx, bz) - 4;
      if (pathDist(bx, bz) < Math.max(sx, sz) * .7 + 4) continue;
      let bad = false; for (const k in PLACES) { const p = PLACES[k]; if (Math.hypot(bx - p.x, bz - p.z) < p.r + Math.max(sx, sz) * .7 + (k === 'pedreira' ? 14 : 2)) bad = true; } for (const p of PASSAGENS) if (Math.hypot(bx - p.x, bz - p.z) < 8 + Math.max(sx, sz) * .7) bad = true; if (bad) continue;
      B(bx, g0 + (bh + 4) / 2, bz, sx, bh + 4, sz, pal[(R() * 3) | 0], { ry, taper: .86, grad: .62, topo: snow ? '#eef5f6' : am ? '#a9742f' : kind === 'pedreira' ? '#b8a585' : '#7d9f63' });
      const top = g0 + bh + 4;
      if (!NOVO) B(bx, top + .25, bz, sx * .88, .7, sz * .88, snow ? '#eef5f6' : am ? '#a9742f' : kind === 'pedreira' ? '#b8a585' : '#7d9f63', { ry, taper: .92 });
      boxCol(bx, bz, sx * .95, sz * .95, ry, g0, top + .5);
    }
  };
  const M = [
    [-34, -84, 15, 24, 7, 'neve'], [-60, -92, 16, 30, 7, 'neve'], [36, -82, 16, 26, 7, 'neve'], [66, -92, 18, 32, 8, 'neve'], [98, -88, 16, 24, 6, 'neve'], [-86, -98, 15, 26, 6, 'bosque'],
    [-100, -128, 17, 34, 7, 'neve'], [-72, -150, 16, 30, 6, 'neve'], [-44, -186, 18, 36, 7, 'neve'], [6, -200, 17, 38, 7, 'neve'], [104, -160, 18, 40, 8, 'neve'], [98, -196, 15, 30, 5, 'neve'], [34, -206, 14, 30, 5, 'neve'],
    [-186, -120, 15, 28, 6, 'bosque'], [-176, -148, 14, 26, 5, 'bosque'], [-120, -146, 14, 28, 6, 'bosque'], [-178, -62, 14, 22, 5, 'bosque'], [-168, 30, 15, 24, 6, 'bosque'], [-128, 62, 14, 20, 6, 'bosque'], [-76, -58, 11, 15, 5, 'bosque'],
    [166, -34, 16, 26, 7, 'pedreira'], [176, 20, 16, 30, 7, 'pedreira'], [152, 58, 15, 22, 6, 'pedreira'], [118, 68, 13, 18, 5, 'pedreira'], [112, -56, 14, 20, 5, 'pedreira'], [150, -62, 13, 20, 5, 'pedreira'],
    [66, 76, 11, 14, 5, 'campos'], [-52, 72, 12, 16, 5, 'campos'], [50, -46, 9, 11, 4, 'campos'], [-106, 128, 13, 16, 5, 'campos'], [94, 130, 12, 16, 5, 'campos'], [-60, 176, 11, 14, 4, 'campos'],
  ];
  for (const m of M) mountain(...m);
  // ilhotas ao longe, só cenário
  for (let i = 0; i < 9; i++) { const a = i / 9 * TAU + .3, d = 300 + R() * 60; const x = Math.cos(a) * d, z = Math.sin(a) * d; for (let k = 0; k < 4; k++) B(x + (R() - .5) * 26, 4 + R() * 8, z + (R() - .5) * 26, 10 + R() * 14, 20 + R() * 26, 10 + R() * 14, ROCK[k % 3], { ry: R(), taper: .85 }); }

  /* peças reutilizáveis */
  const lamp = (x, z, lx = 0) => { const y = h(x, z); B(x, y + 1.3, z, .18, 2.8, .18, '#4a3628'); B(x, y + 2.72, z, .5, .1, .5, '#33454a'); G(x, y + 2.45, z, .26, .4, .26, '#ffc65a'); B(x, y + 2.2, z, .42, .08, .42, '#33454a'); cirCol(x, z, .16, y - 1, y + 2.8, { thin: 1, noStand: 1 }); W.lamps.push(new THREE.Vector3(x, y + 2.5, z)); };
  const fence = (x1, z1, x2, z2, col = '#6d4d35') => {
    const L = Math.hypot(x2 - x1, z2 - z1), n = Math.max(1, Math.round(L / 2.4)), ry = Math.atan2(-(z2 - z1), x2 - x1);
    for (let i = 0; i <= n; i++) { const x = lerp(x1, x2, i / n), z = lerp(z1, z2, i / n); B(x, h(x, z) + .55, z, .2, 1.3, .2, '#55392a', { rz: (R() - .5) * .08 }); }
    for (let i = 0; i < n; i++) { const x = lerp(x1, x2, (i + .5) / n), z = lerp(z1, z2, (i + .5) / n), y = h(x, z); B(x, y + .45, z, L / n + .1, .12, .08, col, { ry, bottom: true }); B(x, y + .92, z, L / n + .1, .12, .08, col, { ry, bottom: true, rz: (R() - .5) * .04 }); }
    const mx = (x1 + x2) / 2, mz = (z1 + z2) / 2, y = h(mx, mz); boxCol(mx, mz, L, .25, ry, y - 2, y + 1.25, { thin: 1, noStand: 1 });
  };
  const crate = (x, z, s = .9, ry = R(), y0) => { const y = y0 ?? h(x, z); B(x, y + s / 2, z, s, s, s, '#8a6340', { ry }); B(x, y + s / 2, z, s * 1.03, s * .16, s * 1.03, '#5f422c', { ry }); boxCol(x, z, s, s, ry, y - 1, y + s); return y + s; };
  const barrel = (x, z) => { const y = h(x, z); B(x, y + .5, z, .72, 1, .72, '#7a5334', { taper: .92 }); B(x, y + .5, z, .72, 1, .72, '#7a5334', { ry: .785, taper: .92 }); B(x, y + .72, z, .78, .09, .78, '#3c4a4d', { ry: .4 }); B(x, y + .28, z, .8, .09, .8, '#3c4a4d', { ry: .4 }); cirCol(x, z, .42, y - 1, y + 1); };
  const house = (x, z, ry, w, d, ht, roof, wall) => {
    const y = h(x, z), at = (lx, ly, lz, sx, sy, sz, col, o = {}) => { const [a, b] = off(x, z, ry, lx, lz); chunkOf(x, z).box(a, y + ly, b, sx, sy, sz, col, { ry, ...o }); };
    at(0, .15, 0, w + .5, 1.1, d + .5, '#6f7b7b'); at(0, ht / 2 + .5, 0, w, ht, d, wall, { grad: .9 });
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) at(sx * w / 2, ht / 2 + .5, sz * d / 2, .32, ht, .32, '#533a2a');
    at(0, ht + .45, d / 2, w + .1, .26, .3, '#533a2a'); at(0, ht + .45, -d / 2, w + .1, .26, .3, '#533a2a'); at(0, ht * .52 + .5, d / 2, w, .18, .24, '#533a2a');
    at(-w * .22, 1.55, d / 2 + .06, 1.15, 2.1, .16, '#6b4329'); at(-w * .22 + .36, 1.5, d / 2 + .18, .12, .12, .1, '#d9a441'); at(-w * .22, .35, d / 2 + .6, 1.6, .35, .9, '#7d8988');
    const [gx, gz] = off(x, z, ry, w * .24, d / 2 + .05); G(gx, y + 1.95, gz, .95, .8, .12, '#ffcf6e', { ry });
    at(w * .24, 1.95, d / 2 + .13, .1, .85, .06, '#533a2a'); at(w * .24, 1.95, d / 2 + .13, 1, .1, .06, '#533a2a'); at(w * .24, 1.45, d / 2 + .18, 1.2, .14, .26, '#533a2a');
    const [gx2, gz2] = off(x, z, ry, w / 2 + .04, 0); G(gx2, y + 1.95, gz2, .12, .8, .95, '#ffcf6e', { ry }); at(w / 2 + .1, 1.95, 0, .06, .85, .1, '#533a2a');
    const rh = w * .62; chunkOf(x, z).prism(x, y + ht + .45, z, w + 1.3, rh, d + 1.2, roof, { ry, end: '#8f7a5e' });
    at(0, ht + .45 + rh, 0, .5, .3, d + 1.4, '#3a4a4c'); // cumeeira
    at(w * .26, ht + rh * .75, -d * .22, .8, 1.9, .8, '#7b8582'); at(w * .26, ht + rh * .75 + 1, -d * .22, 1, .22, 1, '#5c6867');
    boxCol(x, z, w + .3, d + .3, ry, y - 2, y + ht + .5); const [cx, cz] = off(x, z, ry, 0, 0); boxCol(cx, cz, w * .4, d, ry, y + ht, y + ht + rh * .8);
  };
  const campfire = (x, z, id, nome) => {
    const y = h(x, z); for (let i = 0; i < 8; i++) { const a = i / 8 * TAU; B(x + Math.cos(a) * .85, y + .12, z + Math.sin(a) * .85, .42, .34, .34, ROCK[i % 3], { ry: -a }); }
    for (let i = 0; i < 4; i++) B(x, y + .22, z, .2, .2, 1.3, '#4d3323', { ry: i * .785, rx: .16, bottom: true });
    B(x + 1.9, y + .22, z + .6, .5, .5, 1.7, '#5f4330', { ry: .3 }); cirCol(x, z, .8, y - 1, y + .4, { thin: 1 });
    W.fires.push({ id, nome, x, y, z });
  };
  const tent = (x, z, ry, s, col) => { const y = h(x, z); chunkOf(x, z).prism(x, y - .05, z, 3.4 * s, 2.5 * s, 3.8 * s, col, { ry, end: '#3a2d28' }); const [a, b] = off(x, z, ry, 0, 2 * s); B(a, y + 1.3 * s, b, .14, 2.9 * s, .14, '#5b412e'); boxCol(x, z, 2.7 * s, 3.8 * s, ry, y - 1, y + 2.2 * s); };
  const rubble = (x, z, n, sp, pal) => { for (let i = 0; i < n; i++) { const a = R() * TAU, d = R() * sp, s = .3 + R() * .8, bx = x + Math.cos(a) * d, bz = z + Math.sin(a) * d; B(bx, h(bx, bz) + s * .25, bz, s, s * .8, s * (.7 + R() * .6), pal[(R() * pal.length) | 0], { ry: R() * 3, rx: R() * .4, rz: R() * .4 }); } };
  const chest = (id, x, z, y0) => { const y = y0 ?? groundAt(x, z, 1e3, 0); W.chests.push({ id, x, y, z, ry: Math.atan2(-x, -z) }); cirCol(x, z, .6, y - .5, y + .8, { thin: 1 }); };
  const ringWall = (cx, cz, r, gapA, gapW, pal, cap, hmin, hmax, n = 22) => {
    const y = h(cx, cz);
    for (let i = 0; i < n; i++) {
      const a = i / n * TAU; let da = Math.abs(((a - gapA + Math.PI * 3) % TAU) - Math.PI); if (da < gapW) continue;
      const x = cx + Math.cos(a) * r, z = cz + Math.sin(a) * r, w = TAU * r / n + .5, ht = hmin + R() * (hmax - hmin), ry = -a + Math.PI / 2;
      B(x, y + ht / 2 - 1, z, w, ht + 2, 2.2, pal[(R() * pal.length) | 0], { ry, taper: .94, grad: .68 });
      if (R() < .75) B(x, y + ht + .12, z, w * .96, .5, 2.4, cap, { ry }); else rubble(x - Math.cos(a) * 2.4, z - Math.sin(a) * 2.4, 4, 1.4, pal);
      boxCol(x, z, w, 2.2, ry, y - 3, y + 14);
    }
    for (const s of [-1, 1]) { const a = gapA + s * gapW, x = cx + Math.cos(a) * r, z = cz + Math.sin(a) * r; B(x, y + 3, z, 2.2, 8, 2.2, pal[0], { ry: -a, taper: .9, grad: .68 }); B(x, y + 7.2, z, 2.7, .6, 2.7, cap, { ry: -a }); boxCol(x, z, 2.2, 2.2, -a, y - 3, y + 12); }
  };

  /* Vila Candeia */
  const vy = 3.2;
  for (let i = 0; i < 3; i++) { const s = 9 - i * 2.2; B(0, vy + .2 + i * .42, 0, s, .5, s, ['#7d8988', '#8b9694', '#9aa39f'][i], { grad: .8 }); boxCol(0, 0, s, s, 0, vy - 1, vy + .45 + i * .42); }
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
    B(sx * 1.7, vy + 3.2, sz * 1.7, .62, 4.6, .62, '#6c7a7a', { rx: -sz * .1, rz: sx * .1, taper: .8 }); B(sx * 1.62, vy + 6.1, sz * 1.62, .5, 2, .5, '#5e6c6d', { rx: -sz * .26, rz: sx * .26, taper: .7 });
    boxCol(sx * 1.8, sz * 1.8, .8, .8, 0, vy, vy + 6, { thin: 1 });
  }
  B(0, vy + 7.35, 0, 3.3, .45, 3.3, '#33484d'); B(0, vy + 7.8, 0, 2.3, .55, 2.3, '#3f575c', { taper: .5 }); B(0, vy + 8.4, 0, .4, .9, .4, '#33484d', { taper: .4 });
  B(0, vy + 4.05, 0, 2.5, .35, 2.5, '#33484d', { bottom: true });
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) B(sx * 1.05, vy + 5.7, sz * 1.05, .16, 3.2, .16, '#2a3b40', { bottom: true });
  W.candeia = new THREE.Vector3(0, vy + 5.6, 0);
  house(-20, -14, .75, 7, 6, 3.4, '#3f6167', '#cdbb9d'); house(18, -18, -.7, 8, 6.4, 3.8, '#8a4b38', '#c6b496'); house(26, 8, -1.5, 6.4, 6, 3.2, '#4a6a5c', '#d1bf9f');
  house(-26, 10, 1.5, 6.6, 6, 3.4, '#8a4b38', '#c9b595'); house(-13, 25, 2.75, 7, 6, 3.2, '#3f6167', '#cbb797');
  // forja do Tião
  { const x = 19, z = -5, y = vy; for (const [a, b] of [[-2.4, -2], [2.4, -2], [-2.4, 2], [2.4, 2]]) { B(x + a, y + 1.5, z + b, .26, 3.1, .26, '#553b2a'); cirCol(x + a, z + b, .2, y - 1, y + 3, { thin: 1, noStand: 1 }); }
    chunkOf(x, z).prism(x, y + 3, z, 6.2, 1.7, 5.6, '#4c5759', { end: '#6a5140' }); B(x + 1.6, y + .6, z - .8, 1.6, 1.3, 1.6, '#5d6766'); B(x + 1.6, y + 1.9, z - .8, 1, 1.8, 1, '#4d5757', { taper: .7 }); G(x + .78, y + .75, z - .8, .08, .5, .8, '#ff7a2a'); boxCol(x + 1.6, z - .8, 1.7, 1.7, 0, y - 1, y + 3);
    B(x - .9, y + .35, z + .4, .5, .7, .5, '#5a4030'); B(x - .9, y + .82, z + .4, 1.1, .3, .5, '#475256', { taper: 1.05 }); cirCol(x - .9, z + .4, .5, y - 1, y + 1); W.lamps.push(new THREE.Vector3(x + .5, y + 1, z - .8)); W.npcSpots.tiao = { x: x - 2, z: z + 1.6, ry: -1.4 }; }
  // barraca da Mila
  { const x = -17, z = 1, y = vy; B(x, y + .55, z, 1.2, 1.1, 3.8, '#7c5a3c'); B(x, y + 1.15, z, 1.5, .12, 4.1, '#96704a'); boxCol(x, z, 1.3, 3.9, 0, y - 1, y + 1.2); for (const s of [-1.8, 1.8]) for (const q of [-.8, 1.2]) B(x - q, y + 1.4, z + s, .14, 2.9, .14, '#553b2a');
    for (let i = 0; i < 5; i++) B(x - .1, y + 2.85, z - 1.64 + i * .82, 2.9, .12, .82, i % 2 ? '#d8c7a3' : '#a8443a', { rz: -.14, bottom: true });
    for (let i = 0; i < 5; i++) { G(x + .15, y + 1.4, z - 1.4 + i * .7, .2, .34, .2, ['#e0584a', '#5fb0c4', '#e0584a', '#8bc45f', '#c07be0'][i]); B(x + .15, y + 1.62, z - 1.4 + i * .7, .1, .12, .1, '#7a5334'); } W.npcSpots.mila = { x: x - 1.5, z, ry: Math.PI / 2 }; }
  // ateliê da Dona Alinhavo
  { const x = -11.5, z = -19, y = vy; B(x, y + .06, z, 6.4, .2, 5, '#a5764a'); for (const [a, b] of [[-3, -2.3], [3, -2.3], [-3, 2.3], [3, 2.3]]) { B(x + a, y + 1.6, z + b, .2, 3.3, .2, '#553b2a'); cirCol(x + a, z + b, .2, y - 1, y + 3, { thin: 1, noStand: 1 }); } for (let i = 0; i < 6; i++) B(x - 2.75 + i * 1.1, y + 3.3, z, 1.1, .12, 5.6, ['#7f9fc0', '#f2ead8', '#c07b8a'][i % 3], { bottom: true, rx: .06 });
    B(x, y + 1.9, z - 2.3, 6, 3.4, .16, '#c9b595'); const cores = ['#a8443a', '#3f87d9', '#6fa35a', '#ffd45e', '#7c3f58']; for (let i = 0; i < 5; i++) { B(x - 2.2 + i * 1.1, y + 1.7, z - 1.9, .7, 1.2, .24, cores[i], { taper: 1.1 }); B(x - 2.2 + i * 1.1, y + 2.34, z - 1.9, .1, .2, .1, '#33302c'); } B(x, y + 2.5, z - 1.9, 5.6, .07, .07, '#33302c', { bottom: true });
    for (const s of [-1, 1]) { const mx = x + s * 2.2, mz = z + 1.4; B(mx, y + .5, mz, .12, .9, .12, '#553b2a'); B(mx, y + 1.3, mz, .62, .9, .4, s < 0 ? '#c3cdd2' : '#54304a', { taper: 1.14 }); B(mx, y + 1.86, mz, .3, .3, .3, '#e8d8b8'); cirCol(mx, mz, .35, y - 1, y + 2, { thin: 1 }); } B(x + 1.2, y + .6, z - .5, 1.6, .9, .8, '#8a5d3b'); B(x + 1.2, y + 1.14, z - .5, .5, .2, .4, '#f2ead8'); boxCol(x, z - 2.3, 6, .3, 0, y - 1, y + 3.4); boxCol(x + 1.2, z - .5, 1.6, .8, 0, y - 1, y + 1.05); W.lamps.push(new THREE.Vector3(x, y + 2.8, z)); G(x, y + 2.8, z, .3, .34, .3, '#ffcf6e'); W.npcSpots.alinhavo = { x: x - .7, z: z + .2, ry: .35, y: y + .16 }; }
  // pátio de treino
  fence(8, 20, 24, 20); fence(24, 20, 27, 30); fence(8, 20, 5, 30); W.npcSpots.quindim = { x: 9.8, z: 22.4, ry: .9 };
  W.dummies = [[13, 27], [16, 28], [19, 27]]; W.spinner = [22, 24];
  // poço
  { const x = -8, z = 11, y = vy; for (let i = 0; i < 8; i++) { const a = i / 8 * TAU; B(x + Math.cos(a), y + .45, z + Math.sin(a), .5, 1, .8, ROCK[i % 3], { ry: -a }); } B(x, y + .5, z, 1.5, .05, 1.5, '#2d5860'); B(x - 1.05, y + 1.6, z, .16, 2.4, .16, '#553b2a'); B(x + 1.05, y + 1.6, z, .16, 2.4, .16, '#553b2a'); chunkOf(x, z).prism(x, y + 2.7, z, 1.9, .8, 2.9, '#8a4b38', { ry: Math.PI / 2 }); cirCol(x, z, 1.25, y - 1, y + 1); }
  campfire(7, 11.5, 'vila', 'Vila Candeia'); W.npcSpots.candela = { x: 1.2, z: 6.8, ry: .1 };
  for (const [x, z] of [[-9, -9], [10, -10], [-12, 7], [13, 7], [-3, 30], [33, 2], [-34, 3], [3, -30]]) lamp(x, z);
  crate(22.5, -10.5); crate(23.4, -9.7, .7); barrel(15, -13.5); barrel(-15.5, 5); barrel(-21, 5.5); crate(-22, -8); barrel(21.5, 13.5); crate(-9, 20.5, 1); crate(-8, 21, .7);
  fence(-34, -14, -28, -24); fence(-28, -24, -14, -31); fence(-14, -31, -4, -34); fence(8, -34, 24, -28); fence(24, -28, 32, -16); fence(-35, 10, -30, 22); fence(-30, 22, -20, 32); fence(33, 14, 30, 24);
  // canteiros
  for (let i = 0; i < 4; i++) for (let k = 0; k < 4; k++) { const x = 25 + k * 1.5, z = -4 - i * 0 + 0; if (i === 0) { B(x, vy + .06, z + 1, 1.1, .3, 3.6, '#5e4632'); for (let q = 0; q < 4; q++) B(x, vy + .42, z - .4 + q * .9, .4, .5, .4, k % 2 ? '#c8763a' : '#6f9a4a', { ry: q, taper: .5 }); } }

  /* Acampamento */
  { const p = PLACES.acamp, y = p.h; tent(p.x - 9, p.z + 5, 1.9, 1.15, '#7c3f38'); tent(p.x + 3, p.z + 11, 3.3, 1, '#5b5a4a'); tent(p.x - 6, p.z - 9, .7, 1.05, '#7c3f38');
    for (let i = 0; i < 26; i++) { const a = i / 26 * TAU; const x = p.x + Math.cos(a) * 18.5, z = p.z + Math.sin(a) * 18.5; if (pathDist(x, z) < 4.4) continue; const ht = 2.6 + R() * .9; B(x, h(x, z) + ht / 2 - .3, z, .7, ht, .7, '#5b4230', { ry: R(), rz: (R() - .5) * .16, taper: .7 }); const x2 = p.x + Math.cos(a + .12) * 18.5, z2 = p.z + Math.sin(a + .12) * 18.5; B(x2, h(x2, z2) + ht / 2 - .4, z2, .65, ht - .3, .65, '#664b36', { ry: R(), taper: .7 }); boxCol(x, z, 4.7, .9, -a + Math.PI / 2, y - 4, y + 4); }
    crate(p.x + 5, p.z - 6); crate(p.x + 6, p.z - 5.2, .7); crate(p.x + 5.2, p.z - 6, .6, .3, y + .9); barrel(p.x - 3, p.z + 9); campfire(p.x - 1, p.z + 1, null); B(p.x + 8, y + 2.6, p.z + 6, .2, 5.6, .2, '#4a3527'); B(p.x + 8.9, y + 4.6, p.z + 6, 1.7, 1.2, .08, '#23292e', { bottom: true }); G(p.x + 9, y + 4.6, p.z + 6.02, .5, .3, .12, '#d9cfa9'); }
  /* Ninho */
  { const p = PLACES.ninho, y = p.h, gap = Math.atan2(-86 - p.z, -140 - p.x); ringWall(p.x, p.z, p.r + 1, gap, .2, ['#6f6a62', '#7b756b', '#625e58'], '#4b4a4a', 4, 8);
    for (let i = 0; i < 46; i++) { const a = gap + Math.PI + (R() - .5) * 1.7, d = p.r - 4 + R() * 3; B(p.x + Math.cos(a) * d, y + .4 + R() * 2.4, p.z + Math.sin(a) * d, .22, .22, 3.6 + R() * 2, pick3(R, ['#4a382b', '#5a4433', '#3a2d25']), { ry: -a + (R() - .5) * .9, rx: (R() - .5) * .5, bottom: true }); }
    for (let i = 0; i < 9; i++) { const a = gap + Math.PI + (R() - .5) * 1.2, d = p.r - 4 + R() * 2; G(p.x + Math.cos(a) * d, y + 2.4 + R() * .5, p.z + Math.sin(a) * d, .22, .22, .22, ['#ffd45e', '#8fe0e6', '#ff8f6b'][i % 3], { ry: R(), rx: R() }); }
    { const a = gap + Math.PI; boxCol(p.x + Math.cos(a) * (p.r - 2), p.z + Math.sin(a) * (p.r - 2), 20, 4, -a + Math.PI / 2, y - 1, y + 3); }
    for (let i = 0; i < 4; i++) { const a = gap + .8 + i * 1.5; const x = p.x + Math.cos(a) * 14, z = p.z + Math.sin(a) * 14; if (i === 1 || i === 2) continue; const ht = 2.4 + R() * 3; B(x, y + ht / 2 - .3, z, 1.5, ht + .6, 1.5, '#7b756b', { ry: a, taper: .9, grad: .65 }); boxCol(x, z, 1.5, 1.5, a, y - 1, y + ht); }
    const gx = p.x + Math.cos(gap) * (p.r + 1), gz = p.z + Math.sin(gap) * (p.r + 1); W.gates.ninho = { x: gx, y, z: gz, ry: -gap + Math.PI / 2, w: 11, col: boxCol(gx, gz, 12, 1.6, -gap + Math.PI / 2, y - 2, y + 12, { thin: 1, noStand: 1 }) };
    campfire(-129, -70, 'ninho', 'Porta do Ninho'); }
  /* Trono */
  { const p = PLACES.trono, y = p.h, gap = Math.atan2(-160 - p.z, 44 - p.x); ringWall(p.x, p.z, p.r + 1, gap, .2, ['#8db4c8', '#9fc3d3', '#7ea7bd'], '#eef6f8', 4, 10);
    const a = gap + Math.PI, x = p.x + Math.cos(a) * (p.r - 3), z = p.z + Math.sin(a) * (p.r - 3); B(x, y + 1.6, z, 6, 3.4, 4.4, '#86b0c6', { ry: -a + Math.PI / 2 }); B(x + Math.cos(a) * 2, y + 5, z + Math.sin(a) * 2, 6.6, 9, 1.6, '#a7cbd9', { ry: -a + Math.PI / 2, taper: .7 }); boxCol(x, z, 6.4, 5, -a + Math.PI / 2, y - 1, y + 8);
    for (let i = 0; i < 9; i++) { const b = gap + 1 + i * .55, d = p.r - 2.4; B(p.x + Math.cos(b) * d, y + 1.1, p.z + Math.sin(b) * d, .8, 2.6 + R() * 2, .8, '#c5e4ee', { ry: R() * 3, rx: (R() - .5) * .6, rz: (R() - .5) * .6, taper: .15 }); }
    const gx = p.x + Math.cos(gap) * (p.r + 1), gz = p.z + Math.sin(gap) * (p.r + 1); W.gates.trono = { x: gx, y, z: gz, ry: -gap + Math.PI / 2, w: 11, col: boxCol(gx, gz, 12, 1.6, -gap + Math.PI / 2, y - 2, y + 12, { thin: 1, noStand: 1 }) };
    campfire(33, -146, 'trono', 'Subida do Trono'); }
  /* Pedreira */
  { const y = h(118, 8); for (const [x, z] of [[104, 0], [112, 22]]) { const yy = h(x, z); B(x, yy + 3, z, .4, 6.4, .4, '#5a4030'); B(x + 1.6, yy + 6, z, 4.6, .3, .3, '#6d4d35', { bottom: true }); B(x + 3.4, yy + 4.6, z, .06, 2.6, .06, '#3a3a36'); B(x + 3.4, yy + 3.1, z, 1, .8, 1, '#7a5b3e', { bottom: true }); cirCol(x, z, .35, yy - 1, yy + 6); }
    for (let i = 0; i < 12; i++) { const x = 84 + i * 2.4, z = 9.5, yy = h(x, z); B(x, yy + .05, z, .3, .12, 1.7, '#5a4030'); if (i < 11) { B(x + 1.2, yy + .14, z - .55, 2.5, .1, .1, '#59666a'); B(x + 1.2, yy + .14, z + .55, 2.5, .1, .1, '#59666a'); } }
    const cy = h(106, 9.5); B(106, cy + .75, 9.5, 1.9, .9, 1.3, '#59666a', { taper: 1.15 }); B(106, cy + 1.25, 9.5, 1.6, .4, 1.1, '#c9793f'); boxCol(106, 9.5, 2, 1.4, 0, cy - 1, cy + 1.4);
    campfire(80, 21, 'pedreira', 'Boca da Pedreira'); tent(75, 26, 2.2, .9, '#8f7a4a'); crate(78, 27); crate(79, 26.4, .7); lamp(88, 18); }
  /* Brejo e píer */
  { campfire(6, 101, 'brejo', 'Beira do Brejo'); lamp(9, 98);
    const p = PLACES.pier; house(p.x - 3, p.z - 1, 2.9, 5.4, 4.8, 2.8, '#4a6a5c', '#b8a585'); const ang = .55, dx = Math.sin(ang), dz = Math.cos(ang);
    for (let i = 0; i < 16; i++) { const x = p.x + 5 + dx * i * 1.5, z = p.z + 4 + dz * i * 1.5; B(x, 1.72, z, 3, .16, 1.38, i % 2 ? '#7f6044' : '#735539', { ry: ang, bottom: true }); if (i % 4 === 1) for (const s of [-1.3, 1.3]) B(x + dz * s, .2, z - dx * s, .28, 4, .28, '#4f3827', { ry: ang }); }
    boxCol(p.x + 5 + dx * 11.2, p.z + 4 + dz * 11.2, 3, 24, ang, -5, 1.8); W.npcSpots.ze = { x: p.x + 5 + dx * 13, z: p.z + 4 + dz * 13, ry: ang, y: 1.8 };
    const ex = p.x + 5 + dx * 22, ez = p.z + 4 + dz * 22; B(ex + 3.4, .3, ez, 1.7, .8, 4, '#8a4b38', { ry: ang + .2, taper: 1.15 }); barrel(p.x + 3.5, p.z + 3); crate(p.x + 1.6, p.z + 5);
    for (let i = 0; i < 16; i++) { const x = -70 + R() * 120, z = 112 + R() * 70, y = h(x, z); if (y > .9 || y < -2) continue; B(x, y + .3, z, 2 + R() * 2, .5, 1.4 + R(), '#5f7d49', { ry: R() * 3 }); } }
  /* Nilo */
  { const p = PLACES.nilo; campfire(p.x + 1, p.z + 1, 'neve', 'Abrigo do Nilo'); tent(p.x - 5, p.z - 2, 1.2, 1.2, '#6d8f9c'); W.npcSpots.nilo = { x: p.x - 1.4, z: p.z + 2.6, ry: 1.9 }; crate(p.x - 3, p.z + 4.4); lamp(p.x + 5, p.z - 3); }
  // caminho do bosque
  campfire(-76, 5, 'bosque', 'Entrada do Bosque');
  // placas
  const sign = (x, z, ry) => { const y = h(x, z); B(x, y + .8, z, .16, 1.8, .16, '#55392a'); B(x, y + 1.45, z, 1.3, .5, .12, '#8a6340', { ry }); cirCol(x, z, .15, y - 1, y + 1.7, { thin: 1, noStand: 1 }); };
  sign(-38, 5, 1.5); sign(38, 8, 1.6); sign(9, 40, .1); sign(9, -40, .1);

  // ruínas espalhadas (escaláveis)
  const steps = (x, z, id, pal, cap) => { const y = h(x, z); let a = R() * TAU, yy = y; for (let i = 0; i < 5; i++) { const bx = x + Math.cos(a + i * 1.05) * 2.7, bz = z + Math.sin(a + i * 1.05) * 2.7; yy = y + 1.15 * (i + 1); B(bx, yy / 2 + y / 2 - 1, bz, 2.3, yy - y + 2, 2.3, pal[i % pal.length], { ry: a + i, grad: .7 }); B(bx, yy + .02, bz, 2.36, .12, 2.36, cap, { ry: a + i }); boxCol(bx, bz, 2.3, 2.3, a + i, y - 2, yy + .06); } const ty = yy + 1.1; B(x, (ty + y) / 2 - 1, z, 3, ty - y + 2, 3, pal[0], { grad: .65 }); B(x, ty + .02, z, 3.1, .14, 3.1, cap); boxCol(x, z, 3, 3, 0, y - 2, ty + .08); chest(id, x, z, ty + .08); };
  steps(-34, 48, 'campos', ROCK, '#7d9f63'); steps(-138, 20, 'bosque', ['#7a7466', '#857c6b'], '#a9742f'); steps(132, -36, 'pedreira', ['#a08c70', '#ae9a7c'], '#b8a585'); steps(66, -128, 'neve', ['#8fa9b5', '#9db5bf'], '#eef5f6');
  chest('acamp', PLACES.acamp.x - 9.5, PLACES.acamp.z - 2.5); chest('brejo', -46, 146); chest('praia', 118, 118); chest('oeste', -196, 2);

  /* ---------- recursos ---------- */
  const treeGeo = {
    ambar: g => { g.box(0, 1.5, 0, .55, 3.4, .55, '#5d4331', { taper: .75 }); g.box(.5, 2.7, 0, .22, 1.3, .22, '#5d4331', { rz: -.8 }); g.box(0, 3.7, 0, 3, 1.3, 2.8, '#c98230', { ry: .3, taper: .9, bottom: true }); g.box(.35, 4.7, -.2, 2.3, 1.2, 2.3, '#d99636', { ry: .9, taper: .85 }); g.box(-.7, 4.3, .5, 1.5, 1.2, 1.5, '#b96a2b', { ry: 1.4, bottom: true }); g.box(.1, 5.6, 0, 1.3, .9, 1.3, '#e4aa49', { ry: .5, taper: .7 }); },
    verde: g => { g.box(0, 1.3, 0, .5, 3, .5, '#664b38', { taper: .75 }); g.box(0, 3.1, 0, 2.7, 1.5, 2.7, '#5f8f4c', { ry: .4, taper: .88, bottom: true }); g.box(.4, 4.2, .2, 1.9, 1.2, 1.9, '#72a256', { ry: 1, taper: .8 }); g.box(-.8, 3.6, -.4, 1.4, 1.1, 1.4, '#547f45', { ry: .2, bottom: true }); },
    pinho: g => { g.box(0, .9, 0, .5, 2.2, .5, '#55402f'); for (let i = 0; i < 4; i++) { const s = 2.9 - i * .68, y = 1.9 + i * 1.12; g.box(0, y, 0, s, 1.15, s, i % 2 ? '#3d6a66' : '#355e5c', { ry: i * .7, taper: .45, bottom: true }); g.box(0, y + .42, 0, s * .68, .34, s * .68, '#e8f1f3', { ry: i * .7, taper: .75 }); } },
    mangue: g => { g.box(0, 1.6, 0, .6, 3.6, .6, '#4a4437', { taper: .6, rz: .08 }); for (let i = 0; i < 4; i++) g.box(Math.cos(i * 1.6) * .55, .4, Math.sin(i * 1.6) * .55, .24, 1.7, .24, '#4a4437', { rz: Math.cos(i * 1.6) * .6, rx: -Math.sin(i * 1.6) * .6 }); g.box(.1, 3.7, 0, 3.4, .8, 3, '#4e6b42', { ry: .5, taper: .85, bottom: true }); g.box(-.5, 4.3, .3, 1.8, .7, 1.8, '#5d7a4a', { ry: .2, taper: .8 }); for (let i = 0; i < 5; i++) g.box(Math.cos(i * 1.3) * 1.3, 2.8, Math.sin(i * 1.3) * 1.2, .16, 1.3 + (i % 3) * .4, .16, '#6f8a56', { bottom: true }); },
    palmeira: g => { for (let i = 0; i < 5; i++) g.box(.06 * i * i * .5, .6 + i * .95, 0, .42 - i * .03, 1.05, .42 - i * .03, i % 2 ? '#8a6a44' : '#7a5a38', { rz: -.05 * i }); for (let i = 0; i < 7; i++) { const a = i / 7 * TAU; g.box(.6 + Math.cos(a) * .9, 5 - .1, Math.sin(a) * .9, 1.9, .09, .5, i % 2 ? '#5f9a4c' : '#73ae58', { ry: -a, rz: -.28, bottom: true }); g.box(.6 + Math.cos(a) * 2, 4.5, Math.sin(a) * 2, .9, .08, .36, '#5f9a4c', { ry: -a, rz: -.8, bottom: true }); } for (let i = 0; i < 3; i++) g.box(.6 + Math.cos(i * 2.1) * .3, 4.7, Math.sin(i * 2.1) * .3, .28, .28, .28, '#6a4428', { bottom: true }); },
    cactao: g => { g.box(0, 1.7, 0, .7, 3.6, .7, '#6fa35a', { taper: .86 }); g.box(.62, 1.9, 0, .8, .36, .36, '#64984f', { bottom: true }); g.box(.95, 2.5, 0, .36, 1.3, .36, '#6fa35a'); g.box(-.6, 1.4, 0, .7, .34, .34, '#64984f', { bottom: true }); g.box(-.86, 1.9, 0, .34, 1.1, .34, '#6fa35a'); g.box(0, 3.6, 0, .34, .24, .34, '#e07ab0', { taper: .5 }); for (const s of [-1, 0, 1]) g.box(s * .22, 1.7, .36, .05, 3.3, .04, '#55803a'); },
    cogumelao: g => { g.box(0, 2.3, 0, .84, 4.8, .84, '#d8d0b8', { taper: .7 }); g.box(0, 5, 0, 3.6, .8, 3.6, '#5fa88a', { ry: .3, taper: .7, bottom: true }); g.box(0, 5.6, 0, 2.1, .5, 2.1, '#78c4a0', { ry: .3, taper: .5 }); for (let i = 0; i < 6; i++) g.box(Math.cos(i) * 1.05, 5.5, Math.sin(i) * 1.05, .36, .1, .36, '#e8fff0', { ry: i, grad: 1 }); g.box(.7, .6, .3, .3, 1.2, .3, '#d8d0b8'); g.box(.7, 1.3, .3, 1.1, .3, 1.1, '#78c4a0', { taper: .6, bottom: true }); },
    cristalao: g => { for (let i = 0; i < 6; i++) { const a = i * 1.05, r = i ? .7 : 0; g.box(Math.cos(a) * r, (i ? 1.2 : 2), Math.sin(a) * r, i ? .5 : .9, i ? 2.6 : 4.4, i ? .5 : .9, i % 2 ? '#5fa8ff' : '#8fd8ff', { taper: .12, rz: -Math.cos(a) * .3 * (i ? 1 : 0), rx: Math.sin(a) * .3 * (i ? 1 : 0), grad: .55 }); } },
    seco: g => { g.box(0, 1.4, 0, .46, 3.2, .46, '#5a4a42', { taper: .6, rz: .06 }); for (const [x, y, z, r, q] of [[.5, 2.6, 0, -.9, 1.3], [-.5, 2.2, .1, .8, 1.2], [.1, 3.3, .4, .1, 1], [.9, 3.2, 0, -.3, .8]]) g.box(x, y, z, .18, q, .18, '#4a3c36', { rz: r, rx: z, taper: .5, bottom: true }); },
    toco: g => { g.box(0, .25, 0, .7, .6, .7, '#6a4c36', { taper: .85 }); g.box(0, .57, 0, .58, .06, .58, '#c39a68'); },
  };
  const rockG = (a, b, cr, gl) => g => { g.box(0, .45, 0, 1.6, 1.3, 1.4, a, { ry: .3, taper: .75 }); g.box(.6, .25, .4, .9, .8, .9, b, { ry: .9, taper: .8 }); g.box(-.6, .3, -.3, .9, .9, 1, b, { ry: .1, taper: .7 }); if (cr) for (let i = 0; i < 6; i++) { const t = i / 6 * TAU + .3; g.box(Math.cos(t) * .62, .5 + (i % 3) * .28, Math.sin(t) * .56, .3, .3, .3, i % 2 ? cr : gl, { ry: i, rx: i * .7, grad: 1 }); } };
  const nodeGeo = {
    pedra: rockG('#7f8d8f', '#718083'), cobre: rockG('#7b7166', '#6b6258', '#d4804a', '#eba06a'), ferro: rockG('#5f6466', '#53585b', '#c3cdd2', '#e6edf0'),
    cristal: g => { g.box(0, .2, 0, 1.3, .7, 1.2, '#5c6a70', { taper: .8 }); for (const [x, z, s, rz, rx] of [[0, 0, 1.9, .05, 0], [.4, .2, 1.3, -.5, .2], [-.4, .1, 1.4, .45, -.1], [.1, -.4, 1.2, .1, -.5], [-.1, .4, 1, 0, .5]]) g.box(x, .3 + s / 2, z, .36, s, .36, s > 1.5 ? '#9ff2ee' : '#68d3d8', { rz, rx, taper: .3, grad: .7 }); },
    cogumelo: g => { for (const [x, z, s] of [[0, 0, 1], [.28, .16, .7], [-.22, .22, .6]]) { g.box(x, .16 * s, z, .12 * s, .36 * s, .12 * s, '#e6d9bf'); g.box(x, .4 * s, z, .42 * s, .18 * s, .42 * s, '#b5533c', { taper: .6, bottom: true }); } },
    rubra: g => { for (const [x, z, s] of [[0, 0, 1], [.25, -.1, .8], [-.2, .18, .75]]) { g.box(x, .28 * s, z, .06, .6 * s, .06, '#4f7a42'); g.box(x, .62 * s, z, .26 * s, .2 * s, .26 * s, '#e0463c', { ry: .7, bottom: true }); g.box(x, .74 * s, z, .1, .08, .1, '#ffd76a'); } },
  };
  const lists = {}; const put = (kind, x, z, s, ry, extra) => { const y = h(x, z); (lists[kind] = lists[kind] || []).push({ kind, x, y, z, s, ry, ...extra }); };
  const freeSpot = (x, z, r) => { if (pathDist(x, z) < 3.4) return false; for (const p of PASSAGENS) if (Math.hypot(x - p.x, z - p.z) < 7) return false; for (const k in PLACES) { const p = PLACES[k]; if (k !== 'pedreira' && Math.hypot(x - p.x, z - p.z) < p.r + 3) return false; } for (const f of W.fires) if (Math.hypot(x - f.x, z - f.z) < 5) return false; for (const c of W.chests) if (Math.hypot(x - c.x, z - c.z) < 6) return false; for (const c of gather(x, z, r)) { const cr = c.r ?? Math.hypot(c.hx, c.hz); if (c.r !== undefined ? Math.hypot(x - c.x, z - c.z) < cr + r : inObb(c, x, z, r)) return false; } return true; };
  const inObb = (c, x, z, r) => { const dx = x - c.x, dz = z - c.z; return Math.abs(dx * c.c - dz * c.s) < c.hx + r && Math.abs(dx * c.s + dz * c.c) < c.hz + r; };
  const dens = { campos: .11, bosque: .52, pedreira: .02, brejo: .24, neve: .34 };
  const tk = { campos: 'verde', bosque: 'ambar', pedreira: 'verde', brejo: 'mangue', neve: 'pinho' };
  for (let gz = -HALF; gz < HALF; gz += 7.5) for (let gx = -HALF; gx < HALF; gx += 7.5) {
    const x = gx + R() * 7, z = gz + R() * 7, y = h(x, z), r = R(), rr = R(), s = .85 + R() * .4, a = R() * TAU; if (y < .7) continue;
    const reg = regionBase(x, z); if (!freeSpot(x, z, 1.2)) continue;
    if (r < dens[reg]) { const kind = reg === 'campos' && rr < .3 ? 'ambar' : tk[reg]; put(kind, x, z, s, a, { type: 'arvore' }); cirCol(x, z, .42 * s, y - 1, y + 3.4 * s, { thin: 1, noStand: 1 }); lists[kind].at(-1).col = colliders.at(-1); }
    else if (rr < (reg === 'pedreira' ? .4 : .055)) { let k = 'pedra'; const q = R(); if (reg === 'pedreira') k = q < .35 ? 'cobre' : q < .62 ? 'ferro' : q < .7 ? 'cristal' : 'pedra'; else if (reg === 'neve') k = q < .35 ? 'ferro' : q < .55 ? 'cristal' : 'pedra'; else if (reg === 'bosque' || reg === 'campos') k = q < .3 ? 'cobre' : 'pedra'; put(k, x, z, s, a, { type: 'pedra' }); cirCol(x, z, .95 * s, y - 1, y + 1.05 * s, { thin: 1 }); lists[k].at(-1).col = colliders.at(-1); }
    else if (rr > .955 && reg !== 'neve' && reg !== 'pedreira') put(reg === 'brejo' || reg === 'bosque' ? 'cogumelo' : 'rubra', x, z, 1.15, a, { type: 'planta' });
  }
  // garantidos perto da vila para a primeira missão de coleta
  for (const [k, x, z] of [['pedra', 36, -8], ['pedra', 40, 0], ['cobre', 46, 4], ['rubra', -40, 14], ['rubra', -12, 40], ['cogumelo', -66, 12], ['cobre', 100, 18], ['cobre', 108, -6], ['ferro', 126, 16], ['cristal', 128, -2], ['rubra', 18, 44], ['cogumelo', 14, 112]]) { const y = h(x, z); put(k, x, z, 1, x, { type: k === 'rubra' || k === 'cogumelo' ? 'planta' : 'pedra' }); if (k !== 'rubra' && k !== 'cogumelo') { cirCol(x, z, .95, y - 1, y + 1.05, { thin: 1 }); lists[k].at(-1).col = colliders.at(-1); } }

  const mat = NOVO ? matN({ rim: .25 }) : new THREE.MeshLambertMaterial({ vertexColors: true }); W.solidMat = mat;
  W.glowMat = new THREE.MeshBasicMaterial({ vertexColors: true });
  chunks.forEach(g => { if (g.empty) return; const m = new THREE.Mesh(g.build(), mat); m.castShadow = m.receiveShadow = true; m.matrixAutoUpdate = false; scene.add(m); });
  scene.add(new THREE.Mesh(glow.build(), W.glowMat));
  const M4 = new THREE.Matrix4(), Q = new THREE.Quaternion(), E = new THREE.Euler(), P = new THREE.Vector3(), S = new THREE.Vector3();
  W.setInst = (n, scale = 1, wob = 0) => { E.set(wob, n.ry, wob * .6); Q.setFromEuler(E); M4.compose(P.set(n.x, n.y - .08, n.z), Q, S.setScalar(n.s * scale)); n.mesh.setMatrixAt(n.i, M4); n.mesh.instanceMatrix.needsUpdate = true; };
  let id = 0; const col = new THREE.Color();
  const PRE = k => (treeGeo[k] ? 'm:arv_' : k === 'cogumelo' || k === 'rubra' ? 'm:erv_' : 'm:ped_') + k, matF = NOVO ? matN({ duplo: 1, rim: .5 }) : null; W.lod = [];
  if (NOVO) W.setInst = (n, scale = 1, wob = 0) => { E.set(wob, n.ry, wob * .6); Q.setFromEuler(E); M4.compose(P.set(n.x, n.y - .06, n.z), Q, S.setScalar(n.s * scale * (n.type === 'arvore' ? 1.22 : 1.05))); n.mesh.setMatrixAt(n.i, M4); n.mesh.instanceMatrix.needsUpdate = true; };
  W.mkNodes = lists => { for (const kind in lists) {
    if (NOVO && tem(PRE(kind))) { const k0 = PRE(kind), geo = modelo(k0), lo = tem(k0 + '_l') ? modelo(k0 + '_l') : geo, arv = lists[kind][0].type === 'arvore', gr = {}; for (const n of lists[kind]) { const k = Math.floor(n.x / 44) + ',' + Math.floor(n.z / 44); (gr[k] = gr[k] || []).push(n); }
      for (const k in gr) { const arr = gr[k], im = new THREE.InstancedMesh(geo, arv ? matF : mat, arr.length); im.castShadow = arr[0].type !== 'planta'; im.receiveShadow = true; if (arv) im.customDepthMaterial = sombraFolha(); let cx = 0, cz = 0; arr.forEach((n, i) => { n.mesh = im; n.i = i; n.id = id++; n.maxHp = n.type === 'arvore' ? 4 : n.type === 'planta' ? 1 : kind === 'pedra' ? 3 : 4; n.hp = n.maxHp; n.alive = true; n.wob = 0; W.setInst(n); const v = .8 + hash2(n.id, 5) * .4; im.setColorAt(i, col.setRGB(v, v * (.94 + hash2(n.id, 9) * .1), v * .96)); W.nodes.push(n); cx += n.x / arr.length; cz += n.z / arr.length; }); im.computeBoundingSphere(); scene.add(im); W.inst.push(im); W.lod.push({ im, geo, lo, x: cx, z: cz, p: arr[0].type === 'planta' }); }
      continue; }
    const g = new GeoB(); (treeGeo[kind] || nodeGeo[kind])(g); const geo = g.build();
    const groups = {}; for (const n of lists[kind]) { const k = Math.floor((n.x + HALF) / 132) + ',' + Math.floor((n.z + HALF) / 132); (groups[k] = groups[k] || []).push(n); }
    for (const k in groups) {
      const arr = groups[k], im = new THREE.InstancedMesh(geo, kind === 'cristal' ? new THREE.MeshLambertMaterial({ vertexColors: true, emissive: '#1f5a60', emissiveIntensity: .8 }) : mat, arr.length); im.castShadow = arr[0].type !== 'planta'; im.receiveShadow = arr[0].type !== 'planta';
      arr.forEach((n, i) => { n.mesh = im; n.i = i; n.id = id++; n.maxHp = n.type === 'arvore' ? 4 : n.type === 'planta' ? 1 : kind === 'pedra' ? 3 : 4; n.hp = n.maxHp; n.alive = true; n.wob = 0; W.setInst(n); const v = .9 + hash2(n.id, 5) * .2; im.setColorAt(i, col.setRGB(v, v, v)); W.nodes.push(n); });
      im.computeBoundingSphere(); scene.add(im); W.inst.push(im);
    }
  } }; W.mkNodes(lists);
  if (NOVO) { // ruínas góticas pelo caminho
    const Q2 = rng(4242), feitas = []; const alvo = [['torre', 2, 5.4, 46], ['arco', 9, 3.4, 26], ['coluna', 10, 1.8, 14], ['muro', 9, 3.6, 22]]; W.ruinas = [];
    for (const [t, n, raio, dist] of alvo) for (let i = 0, q = 0; q < n && i < 2600; i++) { const x = (Q2() - .5) * 400, z = (Q2() - .5) * 400, y = h(x, z), pd = pathDist(x, z), s = .9 + Q2() * .35, ry = Q2() * TAU; if (y < 1.3 || pd < raio + 2.4 || pd > (t === 'torre' ? 40 : 20) || !freeSpot(x, z, raio)) continue; let ok = 1; for (let k = 0; k < 6; k++) if (Math.abs(h(x + Math.cos(k) * raio, z + Math.sin(k) * raio) - y) > 1.1) ok = 0; for (const f of feitas) if (Math.hypot(f[0] - x, f[1] - z) < dist) ok = 0; if (ok) for (const k of W.nodes) if (k.x < 1000 && Math.hypot(k.x - x, k.z - z) < raio + 1.4) { ok = 0; break; } if (!ok) continue; feitas.push([x, z]); q++; const m = new THREE.Mesh(modelo('m:rui_' + t), mat); m.position.set(x, y - .15, z); m.rotation.y = ry; m.scale.setScalar(s); m.castShadow = m.receiveShadow = true; m.updateMatrix(); m.matrixAutoUpdate = false; scene.add(m); W.ruinas.push(m);
      const [cr, sr] = [Math.cos(ry), Math.sin(ry)], em = (lx, lz) => [x + (lx * cr + lz * sr) * s, z + (-lx * sr + lz * cr) * s], pil = (lx, lz, r, ht) => { const [a, b] = em(lx, lz); cirCol(a, b, r * s, y - 1, y + ht * s, { noStand: 1 }); }; if (t === 'coluna') pil(0, 0, .75, 4.6); if (t === 'arco') { pil(-1.9, 0, .7, 6); pil(1.9, 0, .7, 6); } if (t === 'muro') { const [a, b] = em(-.2, 0); boxCol(a, b, 5.6 * s, 1 * s, ry, y - 1, y + 2.6 * s, { noStand: 1 }); } if (t === 'torre') for (let k = 2; k < 13; k++) { const u = k / 14 * TAU; pil(Math.sin(u) * 3, Math.cos(u) * 3, .75, 6); } }
  }
  W.u = waterU; W.chestsZ = (id, x, z, y, ox) => { const c = { id, x: x + ox, y, z, ry: Math.atan2(-x, 74 - z) }; W.chests.push(c); addCol({ x: c.x, z, r: .6, bottom: y - .5, top: y + .8, thin: 1 }); if (W.onChest) W.onChest(c); }; W.passagem = p => { p.y = p.y ?? heightAt(p.x, p.z); W.passagens.push(p); if (p.tipo !== 'barco') { const k = p.tipo === 'quadro' ? 2.4 : p.tipo === 'porta' ? 1 : 2.1; for (const s of [-1, 1]) addCol({ x: p.x + Math.cos(p.ry) * s * k, z: p.z - Math.sin(p.ry) * s * k, r: .55, bottom: p.y - 1, top: p.y + 5, thin: 1, noStand: 1 }); } if (W.onPassagem) W.onPassagem(p); };
  // tocos
  { const g = NOVO ? { build: () => modelo('m:arv_toco') } : new GeoB(); if (!NOVO) treeGeo.toco(g); const trees = W.nodes.filter(n => n.type === 'arvore'); const im = new THREE.InstancedMesh(g.build(), mat, 40); im.count = 0; im.frustumCulled = false; scene.add(im); W.stumps = { im, list: [] };
    W.refreshStumps = () => { const L = W.nodes.filter(n => n.type === 'arvore' && !n.alive).slice(0, 40); im.count = L.length; L.forEach((n, i) => { M4.compose(P.set(n.x, n.y - .05, n.z), Q.identity(), S.setScalar(n.s)); im.setMatrixAt(i, M4); }); im.instanceMatrix.needsUpdate = true; }; }

  /* ---------- pontos de inimigos ---------- */
  const sp = (type, x, z, o = {}) => W.spawns.push({ type, x, z, ...o });
  // estrada e acampamento
  sp('ladrao', -56, 6); sp('ladrao', -62, -4); sp('ladrao', -86, -12); sp('ladrao', -100, -14); sp('ladrao', -108, -26); sp('atirador', -98, -31); sp('ladrao', -96, -22); sp('bruto', -110, -16); sp('atirador', -112, -34); sp('ladrao', -122, -48); sp('ladrao', -126, -54); sp('bruto', -134, -64);
  sp('ladrao', 52, 34); sp('ladrao', 58, 46); sp('gosma', -30, 60); sp('gosma', 24, 62);
  sp('ladrao', -140, 6); sp('ladrao', -146, 14); sp('atirador', -132, 28); sp('ladrao', -160, -24);
  // brejo
  for (const [x, z] of [[-14, 122], [-22, 134], [-4, 140], [-34, 128], [-44, 142], [-50, 150], [18, 130], [30, 142], [-26, 156], [6, 156]]) sp('gosma', x, z, { big: hash2(x, z) > .7 });
  // pedreira
  for (const [x, z] of [[112, 2], [126, 4], [116, 22], [134, 22], [104, -14], [136, -14]]) sp('pedregulho', x, z); sp('ladrao', 92, 24); sp('atirador', 96, 6);
  // neve
  for (const [x, z] of [[-14, -112], [-18, -118], [22, -132], [28, -128], [-30, -140], [-34, -146], [40, -138], [70, -118], [74, -124], [-10, -160], [-4, -166]]) sp('lobo', x, z); sp('bruto', 18, -162); sp('pedregulho', 56, -140, { gelo: 1 }); sp('pedregulho', -40, -160, { gelo: 1 });

  buildWater(scene); buildGrass(scene);
  return W;
}
const pick3 = (R, a) => a[(R() * a.length) | 0];

/* ---------- água ---------- */
export const waterU = { t: { value: 0 }, fogC: { value: new THREE.Color() }, fogN: { value: 10 }, fogF: { value: 100 }, light: { value: 1 } };
function buildWater(scene) {
  const s = 8, n = 84, half = n * s / 2, pos = [], dep = [], idx = [];
  const row = n + 1;
  for (let j = 0; j <= n; j++) for (let i = 0; i <= n; i++) { const x = i * s - half, z = j * s - half; pos.push(x, 0, z); dep.push(Math.abs(x) < HALF && Math.abs(z) < HALF ? -heightAt(x, z) : 7); }
  for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) { const a = j * row + i, b = a + 1, c = a + row, d = c + 1; if (Math.max(dep[a], dep[b], dep[c], dep[d]) < -.6) continue; idx.push(a, c, b, b, c, d); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('dep', new THREE.Float32BufferAttribute(dep, 1)); g.setIndex(idx);
  const m = new THREE.ShaderMaterial({
    uniforms: NOVO ? Object.assign(waterU, { uTex: ar.tex, uHor: ar.hor, uTopo: ar.topo, uSol: ar.sol, uSolC: ar.solC }) : waterU, transparent: true,
    vertexShader: `attribute float dep; varying float vD; varying vec3 vW; varying float vZ; uniform float t; void main(){ vD=dep; vec3 p=position; p.y=.02+sin(p.x*.12+t*.9)*.05+cos(p.z*.15+t*.7)*.05; vW=p; vec4 mv=viewMatrix*vec4(p,1.); vZ=-mv.z; gl_Position=projectionMatrix*mv; }`,
    fragmentShader: NOVO ? AGUA : `precision highp float; varying float vD; varying vec3 vW; varying float vZ; uniform float t,fogN,fogF,light; uniform vec3 fogC;
      float h(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
      void main(){ vec2 q=floor(vW.xz*1.1+vec2(sin(t*.25+vW.z*.2),cos(t*.2+vW.x*.2))*.6); float n=h(q);
        float d=clamp(vD/5.,0.,1.); vec3 c=mix(vec3(.16,.42,.42),vec3(.035,.15,.20),d); c+=step(.93,n)*.07*(.5+.5*sin(t*1.5+n*90.));
        float foam=smoothstep(.55,.1,vD+sin(t*1.1+vW.x*.4+vW.z*.33)*.16+n*.12); c=mix(c,vec3(.72,.86,.84),foam*.75);
        c*=light; float f=clamp((vZ-fogN)/(fogF-fogN),0.,1.); gl_FragColor=vec4(mix(c,fogC,f),mix(.78,.96,max(d,f)));
        #include <colorspace_fragment>
      }`,
  });
  const mesh = new THREE.Mesh(g, m); mesh.renderOrder = 1; scene.add(mesh);
}
/* ---------- capim que acompanha o jogador ---------- */
export const windU = { value: 0 };
let grass, grassN = 0; const GS = 46;
function buildGrass(scene) {
  const g = new GeoB(); for (const [x, z, a, s] of [[0, 0, 0, 1], [.16, .1, 1.3, .8], [-.13, .12, 2.4, .7], [.02, -.17, .7, .85]]) g.box(x, .22 * s, z, .1, .52 * s, .05, '#ffffff', { ry: a, taper: .2, grad: .55 });
  if (NOVO) { grass = new THREE.InstancedMesh(moita(), matCapim(), 3000); grass.frustumCulled = false; grass.receiveShadow = true; scene.add(grass); grass.setColorAt(0, new THREE.Color(1, 1, 1)); return; }
  const mat = new THREE.MeshLambertMaterial({ vertexColors: true });
  mat.onBeforeCompile = s => { s.uniforms.wt = windU; s.vertexShader = 'uniform float wt;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>\n float wv=sin(wt*1.8+instanceMatrix[3][0]*.35+instanceMatrix[3][2]*.27); transformed.x+=wv*.16*position.y; transformed.z+=wv*.1*position.y;`); };
  grass = new THREE.InstancedMesh(g.build(), mat, 1500); grass.frustumCulled = false; grass.receiveShadow = true; scene.add(grass);
  grass.setColorAt(0, new THREE.Color(1, 1, 1));
}
export function setGrass(n) { grassN = NOVO ? [900, 1700, 2900][n < 300 ? 0 : n < 800 ? 1 : 2] : n; grass.count = 0; lastG = null; grass.visible = n > 0; }
let lastG = null; const gm = new THREE.Matrix4(), gq = new THREE.Quaternion(), gp = new THREE.Vector3(), gs = new THREE.Vector3(), ge = new THREE.Euler(), gc = new THREE.Color();
const gcolN = { campos: ['#a8934a', '#b8a052', '#8a8440'], bosque: ['#b8883a', '#a87a34', '#c89a44'], brejo: ['#6a6e44', '#7a7848', '#5a6240'], neve: ['#a0a8a4', '#8a9490', '#b8bcb4'], pedreira: ['#9a8860', '#8a7a54', '#a8946a'], costa: ['#a8985c', '#98905a', '#b8a868'], raizes: ['#5a7450', '#4a6648', '#6a8458'] };
const gcol = { costa: ['#a9c46a', '#8ab05a', '#c9c47a'], raizes: ['#5f8a5a', '#4f7a5a', '#7fae7a'], campos: ['#8db562', '#7aa453', '#b9b65e'], bosque: ['#c08a3c', '#a88640', '#d29c48'], brejo: ['#6f8a4c', '#8a9a58', '#5d7845'], neve: ['#b9cdd2', '#a7bfc6', '#d5e2e4'], pedreira: ['#b3a27c', '#a4936e', '#a4936e'] };
export function updateGrass(px, pz) {
  if (!grassN) return; const cx = Math.round(px / 6), cz = Math.round(pz / 6), k = cx + ',' + cz; if (k === lastG) return; lastG = k;
  const n = Math.floor(Math.sqrt(grassN)), st = (NOVO ? 31 : GS) * 2 / n; let c = 0; const ox = Math.floor((cx * 6) / st), oz = Math.floor((cz * 6) / st);
  for (let j = -n / 2 | 0; j < n / 2; j++) for (let i = -n / 2 | 0; i < n / 2; i++) {
    const ix = ox + i, iz = oz + j, r = hash2(ix, iz), r2 = hash2(ix + 991, iz - 77), x = (ix + r) * st, z = (iz + r2) * st; const reg = regionBase(x, z);
    if (!gcol[reg]) continue; if ((reg === 'pedreira' && r2 < .8) || (reg === 'neve' && r2 < (NOVO ? .86 : .6))) continue; if (noise(x * .09, z * .09) < (NOVO ? .24 : .36)) continue;
    const y = heightAt(x, z); if (y < .8 || Math.hypot(x, z) < (NOVO ? 16 : 22) || (x > 1000 && noise(x * .06, z * .06) < .55) || pathDist(x, z) < 2.6 || groundAt(x, z, 1e3, 0) > y + .1) continue;
    const s = NOVO ? .8 + r * .5 : .8 + r * .9; gm.compose(gp.set(x, y - .03, z), gq.setFromEuler(ge.set(0, r * 6.28, 0)), gs.set(s, s * (.8 + r2 * .7), s)); grass.setMatrixAt(c, gm); grass.setColorAt(c, NOVO ? gc.copy(C((gcolN[reg] || gcolN.campos)[(r2 * 3) | 0])).multiplyScalar(.75 + r * .4) : gc.copy(C(gcol[reg][(r2 * 3) | 0]))); if (++c >= (NOVO ? 3000 : 1500)) break;
  }
  grass.count = c; grass.instanceMatrix.needsUpdate = true; grass.instanceColor.needsUpdate = true;
}
