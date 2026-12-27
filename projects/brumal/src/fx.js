import { NOVO } from './estilo.js';
import * as THREE from 'three';
import { C, clamp01, rand, TAU, damp } from './util.js';
import { heightAt, W } from './world.js';
const MAX = 420; let im, scene, cam, layer; const P = []; let head = 0;
const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), p = new THREE.Vector3(), s = new THREE.Vector3(), v = new THREE.Vector3(), col = new THREE.Color();
export const FX = { shake: 0, nums: true };
const slashes = [], tele = [], nums = [], orbs = [];
export function initFx(sc, camera, el) {
  scene = sc; cam = camera; layer = el;
  im = new THREE.InstancedMesh(NOVO ? new THREE.IcosahedronGeometry(.42, 0) : new THREE.BoxGeometry(1, 1, 1), new THREE.MeshBasicMaterial({ transparent: true, opacity: .96 }), MAX); im.frustumCulled = false; im.setColorAt(0, col.set('#fff')); scene.add(im);
  for (let i = 0; i < MAX; i++) { P.push({ life: 0 }); im.setMatrixAt(i, m4.makeScale(0, 0, 0)); }
  const arc = new THREE.BufferGeometry(), ap = [], au = [], ai = []; const n = 28; for (let i = 0; i <= n; i++) { const a = (i / n - .5) * Math.PI * 1.25; for (const r of [.42, 1]) { ap.push(Math.sin(a) * r, 0, Math.cos(a) * r); au.push(i / n, r > .5 ? 1 : 0); } if (i < n) { const b = i * 2; ai.push(b, b + 1, b + 2, b + 1, b + 3, b + 2); } }
  arc.setAttribute('position', new THREE.Float32BufferAttribute(ap, 3)); arc.setAttribute('uv', new THREE.Float32BufferAttribute(au, 2)); arc.setIndex(ai);
  for (let i = 0; i < 7; i++) {
    const mat = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending, uniforms: { k: { value: 0 }, c: { value: new THREE.Color() }, dir: { value: 1 } }, vertexShader: 'varying vec2 u; void main(){u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'varying vec2 u; uniform float k,dir; uniform vec3 c; void main(){ float x=dir>0.?u.x:1.-u.x; float hd=k*1.7; float a=smoothstep(hd-.75,hd-.05,x)*step(x,hd); a*=u.y*u.y*(1.-smoothstep(.75,1.,k)); a=floor(a*5.+.5)/5.; gl_FragColor=vec4(c*a,a); }' });
    const m = new THREE.Mesh(arc, mat); m.visible = false; m.frustumCulled = false; m.renderOrder = 5; scene.add(m); slashes.push({ m, t: 1, d: 1 });
  }
  const disc = new THREE.CircleGeometry(1, 40); disc.rotateX(-Math.PI / 2); const quad = new THREE.PlaneGeometry(1, 1); quad.rotateX(-Math.PI / 2); quad.translate(0, 0, .5);
  const tm = line => new THREE.ShaderMaterial({ transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -4, polygonOffsetUnits: -4, uniforms: { k: { value: 0 }, c: { value: new THREE.Color('#ff5a3c') }, o: { value: 1 } }, vertexShader: 'varying vec2 u; void main(){u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: line ? 'varying vec2 u; uniform float k,o; uniform vec3 c; void main(){ float d=max(abs(u.x-.5)*2.,0.); float a=.16+step(.9,d)*.55+step(1.-u.y,k)*.25; gl_FragColor=vec4(c,a*o);}' : 'varying vec2 u; uniform float k,o; uniform vec3 c; void main(){ float d=length(u-.5)*2.; float a=.14+smoothstep(.93,.95,d)*.6+step(d,k)*.26; gl_FragColor=vec4(c,a*o);}' });
  for (let i = 0; i < 18; i++) { const line = i > 15; const m = new THREE.Mesh(line ? quad : disc, tm(line)); m.visible = false; m.renderOrder = 3; scene.add(m); tele.push({ m, line, t: 0, d: 0 }); }
  for (let i = 0; i < 22; i++) { const d = document.createElement('div'); d.className = 'num'; layer.appendChild(d); nums.push({ d, t: 9 }); }
}
export function part(x, y, z, o) { const hi = head, a = P[hi]; head = (head + 1) % MAX; a.x = x; a.y = y; a.z = z; a.vx = o.vx || 0; a.vy = o.vy || 0; a.vz = o.vz || 0; a.g = o.g ?? 14; a.life = a.max = o.life || .5; a.s = o.s || .1; a.c = o.c || '#fff'; a.r = Math.random() * 6; a.w = o.w ?? 8; a.floor = o.floor; a.drag = o.drag || 0; im.setColorAt(hi, C(a.c)); im.instanceColor.needsUpdate = true; }
export function burst(x, y, z, n, o = {}) { const sp = o.sp || 4; for (let i = 0; i < n; i++) { const a = Math.random() * TAU, u = Math.random(); part(x, y, z, { ...o, vx: Math.cos(a) * sp * u + (o.dx || 0), vy: (o.up ?? 3) * (.4 + Math.random()), vz: Math.sin(a) * sp * u + (o.dz || 0), s: (o.s || .1) * (.6 + Math.random() * .8), life: (o.life || .5) * (.6 + Math.random() * .7), c: Array.isArray(o.c) ? o.c[(Math.random() * o.c.length) | 0] : o.c }); } }
export const sparks = (x, y, z, c = ['#ffe9a8', '#ffb43c', '#ffffff'], n = 12) => burst(x, y, z, n, { c, sp: 7, up: 4, s: .08, life: .4, g: 16 });
export const dust = (x, y, z, n = 6, c = ['#c9b795', '#b3a283']) => burst(x, y + .1, z, n, { c, sp: 2.4, up: 1.4, s: .16, life: .6, g: 1.5, w: 2 });
export function slash(x, y, z, yaw, r, o = {}) { const a = slashes.find(k => k.t >= k.d) || slashes[0]; a.t = 0; a.d = o.d || .22; a.m.visible = true; a.m.position.set(x, y, z); a.m.rotation.set(o.pitch || 0, yaw, o.roll || 0, 'YXZ'); a.m.scale.setScalar(r); a.m.material.uniforms.c.value.set(o.c || '#dff4f2'); a.m.material.uniforms.dir.value = o.dir || 1; }
export function circle(x, z, r, d, c = '#ff5a3c', y) { const a = tele.find(k => !k.line && !k.m.visible) || tele[0]; a.t = 0; a.d = d; a.m.visible = true; a.m.position.set(x, (y ?? heightAt(x, z)) + .16, z); a.m.rotation.y = 0; a.m.scale.set(r, 1, r); a.m.material.uniforms.c.value.set(c); return a; }
export function line(x, z, yaw, len, w, d, c = '#ffb43c') { const a = tele.find(k => k.line && !k.m.visible) || tele[16]; a.t = 0; a.d = d; a.m.visible = true; a.m.position.set(x, heightAt(x, z) + .16, z); a.m.rotation.y = yaw; a.m.scale.set(w, 1, len); a.m.material.uniforms.c.value.set(c); return a; }
export const endTele = a => { if (a) { a.m.visible = false; a.t = a.d; } };
export function num(x, y, z, txt, cls = '') { if (!FX.nums && cls !== 'word') return; const a = nums.reduce((b, k) => k.t > b.t ? k : b, nums[0]); a.t = 0; a.x = x + rand(-.3, .3); a.y = y; a.z = z + rand(-.3, .3); a.d.textContent = txt; a.d.className = 'num ' + cls; a.word = cls.includes('word'); }
export function orb(x, y, z, c, n = 5) { for (let i = 0; i < n; i++) orbs.push({ x, y, z, vx: rand(-3, 3), vy: rand(3, 6), vz: rand(-3, 3), t: 0, c }); }
const beams = [];
export function beam(x, y, z, yaw, len, wid, dur, c, dy = 0, dist = 8) { const m = new THREE.Mesh(new THREE.BoxGeometry(1, 1, 1), new THREE.MeshBasicMaterial({ color: c, transparent: true, opacity: .85, blending: THREE.AdditiveBlending, depthWrite: false })); const g = new THREE.Group(); m.scale.set(wid * .5, wid * .5, len); m.position.z = len / 2; const k = new THREE.Mesh(m.geometry, new THREE.MeshBasicMaterial({ color: '#ffffff', transparent: true, opacity: .9, depthWrite: false })); k.scale.set(wid * .2, wid * .2, len); k.position.z = len / 2; g.add(m, k); g.position.set(x, y, z); g.rotation.set(-Math.atan2(dy, Math.max(2, dist)), yaw, 0, 'YXZ'); scene.add(g); beams.push({ g, m, k, t: 0, d: dur, w: wid }); }
export function bolt(x, y, z, x2, y2, z2, c = '#ffe35e') { const n = 7; for (let i = 0; i <= n; i++) { const k = i / n; part(x + (x2 - x) * k + rand(-.18, .18), y + (y2 - y) * k + rand(-.18, .18), z + (z2 - z) * k + rand(-.18, .18), { c: i % 2 ? c : '#ffffff', s: .16, life: .2, g: 0 }); } }
export function tickFx(dt, player, time) {
  FX.shake = Math.max(0, FX.shake - dt * 2.6);
  for (let i = 0; i < MAX; i++) {
    const a = P[i]; if (a.life <= 0) { if (a.life > -1) { a.life = -2; im.setMatrixAt(i, m4.makeScale(0, 0, 0)); } continue; }
    a.life -= dt; a.vy -= a.g * dt; if (a.drag) { const k = Math.exp(-a.drag * dt); a.vx *= k; a.vz *= k; a.vy *= k; } a.x += a.vx * dt; a.y += a.vy * dt; a.z += a.vz * dt; if (a.floor !== undefined && a.y < a.floor) { a.y = a.floor; a.vy *= -.3; a.vx *= .6; a.vz *= .6; }
    const k = clamp01(a.life / a.max), z = a.s * (k < .5 ? k * 2 : 1); a.r += a.w * dt; im.setMatrixAt(i, m4.compose(p.set(a.x, a.y, a.z), q.setFromEuler(e.set(a.r, a.r * .7, 0)), s.setScalar(Math.abs(a.x - cam.position.x) + Math.abs(a.y - cam.position.y) + Math.abs(a.z - cam.position.z) < 1.9 ? .0001 : Math.max(.0001, z))));
  }
  im.instanceMatrix.needsUpdate = true;
  for (const a of slashes) if (a.m.visible) { a.t += dt; a.m.material.uniforms.k.value = a.t / a.d; if (a.t >= a.d) a.m.visible = false; }
  for (const a of tele) if (a.m.visible) { a.t += dt; a.m.material.uniforms.k.value = clamp01(a.t / a.d); if (a.t >= a.d + .08) a.m.visible = false; }
  for (let i = beams.length - 1; i >= 0; i--) { const b = beams[i]; b.t += dt; const k = Math.max(0, 1 - b.t / b.d); b.m.scale.x = b.m.scale.y = b.w * .5 * (.4 + k * .8); b.m.material.opacity = k * .85; b.k.material.opacity = k; if (b.t >= b.d) { b.g.removeFromParent(); b.m.geometry.dispose(); b.m.material.dispose(); b.k.material.dispose(); beams.splice(i, 1); } }
  const w = layer.clientWidth, h = layer.clientHeight;
  for (const a of nums) { if (a.t > 1.1) { if (a.t < 5) { a.d.style.opacity = 0; a.t = 9; } continue; } a.t += dt; p.set(a.x, a.y + .3 + (1 - Math.pow(1 - Math.min(1, a.t), 3)) * 1, a.z).project(cam); if (p.z > 1) { a.d.style.opacity = 0; continue; } a.d.style.transform = `translate(${((p.x * .5 + .5) * w).toFixed(1)}px,${((-p.y * .5 + .5) * h).toFixed(1)}px) translate(-50%,-50%) scale(${(a.t < .12 ? 1.6 - a.t * 5 : 1).toFixed(2)})`; a.d.style.opacity = a.t < .7 ? 1 : (1.1 - a.t) / .4; }
  for (let i = orbs.length - 1; i >= 0; i--) { const o = orbs[i]; o.t += dt; const tx = player.x - o.x, ty = player.y + 1 - o.y, tz = player.z - o.z, d = Math.hypot(tx, ty, tz); if (o.t < .35) { o.vy -= 14 * dt; } else { const f = 16 + o.t * 14; o.vx = damp(o.vx, tx / d * f, 8, dt); o.vy = damp(o.vy, ty / d * f, 8, dt); o.vz = damp(o.vz, tz / d * f, 8, dt); } o.x += o.vx * dt; o.y += o.vy * dt; o.z += o.vz * dt; part(o.x, o.y, o.z, { c: o.c, s: .13, life: .22, g: 0 }); if ((o.t > .35 && d < .7) || o.t > 3) orbs.splice(i, 1); }
}
export const toScreen = (x, y, z, out) => { p.set(x, y, z).project(cam); out.x = (p.x * .5 + .5) * layer.clientWidth; out.y = (-p.y * .5 + .5) * layer.clientHeight; out.v = p.z < 1; return out; };
