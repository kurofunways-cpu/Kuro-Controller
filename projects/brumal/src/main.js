import * as THREE from 'three';
import { clamp, clamp01, damp, lerp, smooth, C, dampA, wrapA, GeoB, rng, TAU } from './util.js';
import { buildWorld, W, waterU, windU, setGrass, updateGrass, regionAt, regionBase, REGIONS, PLACES, heightAt, addCol, colliders, groundAt } from './world.js';
import { human, poseHuman, CLIPS } from './rig.js';
import { Player } from './player.js';
import { Enemies } from './enemies.js';
import { Game, settings, saveCfg } from './game.js';
import { UI } from './ui.js';
import { I, press, pollInput, clearInput, bindTouch, bindMouse, setDev, readPad } from './input.js';
import { NPCS } from './data.js';
import * as fx from './fx.js';
import { unlock, suspend, tickMusic, Snd, play, _S } from './audio.js';

const cv = document.getElementById('c'); let renderer;
try { renderer = new THREE.WebGLRenderer({ canvas: cv, antialias: true, powerPreference: 'high-performance' }); } catch (e) { document.querySelector('#load p').textContent = 'Este aparelho não conseguiu abrir o 3D. Atualize o "Android System WebView" ou o navegador.'; throw e; }
renderer.shadowMap.type = THREE.PCFShadowMap; renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.12;
const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(58, 1, .15, 400); scene.fog = new THREE.Fog('#9fc4c4', 14, 95);
const sun = new THREE.DirectionalLight('#fff0d0', 3); sun.shadow.camera.near = 5; sun.shadow.camera.far = 130; const SB = 34; Object.assign(sun.shadow.camera, { left: -SB, right: SB, top: SB, bottom: -SB }); sun.shadow.bias = -.0006; sun.shadow.normalBias = .05; scene.add(sun, sun.target);
const hemi = new THREE.HemisphereLight('#cfe9ea', '#7a7458', 1.7); scene.add(hemi); const pts = [0, 1].map(() => { const l = new THREE.PointLight('#ffa04a', 0, 17, 1.4); scene.add(l); return l; });

/* céu */
const skyU = { top: { value: new THREE.Color() }, hor: { value: new THREE.Color() }, sd: { value: new THREE.Vector3(0, 1, 0) }, sc: { value: new THREE.Color() }, nt: { value: 0 } };
const sky = new THREE.Mesh(new THREE.SphereGeometry(300, 20, 12), new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, fog: false, uniforms: skyU, vertexShader: 'varying vec3 d; void main(){ d=position; vec4 p=projectionMatrix*mat4(mat3(modelViewMatrix))*vec4(position,1.); gl_Position=p.xyww; }', fragmentShader: `varying vec3 d; uniform vec3 top,hor,sd,sc; uniform float nt; float h(vec3 p){return fract(sin(dot(p,vec3(12.98,78.23,37.7)))*43758.5);} void main(){ vec3 n=normalize(d); float y=clamp(n.y,0.,1.); vec3 c=mix(hor,top,smoothstep(.02,.62,y)); float s=max(dot(n,sd),0.); c+=sc*(pow(s,8.)*.16+smoothstep(.9965,.998,s)*.9); vec3 q=floor(n*90.); c+=step(.9965,h(q))*nt*smoothstep(.12,.4,y)*.8; gl_FragColor=vec4(c,1.);
#include <colorspace_fragment>
}` })); sky.renderOrder = -10; sky.frustumCulled = false; scene.add(sky);
const clouds = (() => { const g = new GeoB(), R = rng(5); for (let i = 0; i < 22; i++) { const a = R() * TAU, d = 90 + R() * 190, x = Math.cos(a) * d, z = Math.sin(a) * d, y = 66 + R() * 34; for (let k = 0; k < 4; k++) g.box(x + (R() - .5) * 26, y + R() * 5, z + (R() - .5) * 18, 14 + R() * 18, 4 + R() * 5, 10 + R() * 12, '#ffffff', { ry: R() * .6, bottom: true, grad: .86 }); } const m = new THREE.Mesh(g.build(), new THREE.MeshBasicMaterial({ vertexColors: true, transparent: true, opacity: .55, fog: false, depthWrite: false })); m.renderOrder = -5; scene.add(m); return m; })();

const G = new Game(); G.numsOn = v => { fx.FX.nums = v; };
fx.initFx(scene, cam, document.getElementById('nums')); buildWorld(scene);
G.calc(); G.player = new Player(scene, G); G.enemies = new Enemies(scene, G);
/* vila viva */
G.npcs = Object.keys(NPCS).map(id => { const s = W.npcSpots[id], y = s.y ?? heightAt(s.x, s.z), r = human({ ...NPCS[id].look, scale: NPCS[id].sc || 1 }); r.mesh.position.set(s.x, y, s.z); r.mesh.rotation.y = s.ry; scene.add(r.mesh); addCol({ x: s.x, z: s.z, r: .45, bottom: y - 1, top: y + 2, thin: 1, noStand: 1 }); return { id, x: s.x, y, z: s.z, ry: s.ry, yaw: s.ry, rig: r }; });
/* baús */
const chestM = W.chests.map(c => { const g = new GeoB(); g.box(0, .3, 0, 1.1, .6, .7, '#8a5d3b'); for (const x of [-.42, .42]) g.box(x, .31, 0, .12, .64, .74, '#d9a441'); const m = new THREE.Mesh(g.build(), W.solidMat); const l = new GeoB(); l.box(0, .13, .35, 1.12, .26, .72, '#9a6a42', { bottom: true, taper: .92 }); for (const x of [-.42, .42]) l.box(x, .14, .35, .13, .29, .76, '#d9a441', { bottom: true, taper: .92 }); l.box(0, .04, .73, .2, .22, .06, '#ffd45e', { bottom: true }); const L = new THREE.Mesh(l.build(), W.solidMat); L.position.set(0, .58, -.35); m.add(L); m.position.set(c.x, c.y, c.z); m.rotation.y = c.ry; m.castShadow = true; scene.add(m); return { c, m, L, a: 0 }; });
/* névoa dos portões */
const gateM = {}; for (const k in W.gates) { const g = W.gates[k]; const m = new THREE.Mesh(new THREE.PlaneGeometry(g.w + 1, 8), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, uniforms: { t: windU, o: { value: 1 }, c: { value: new THREE.Color(k === 'trono' ? '#c8ecf6' : '#dfeceb') } }, vertexShader: 'varying vec2 u; void main(){u=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'varying vec2 u; uniform float t,o; uniform vec3 c; float h(vec2 p){return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5);} float n(vec2 p){vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);} void main(){ float a=n(vec2(u.x*6.,u.y*4.-t*.5))*.6+n(vec2(u.x*13.+t*.2,u.y*8.-t*.9))*.4; a=smoothstep(.2,.75,a)*.85*smoothstep(0.,.1,u.x)*smoothstep(1.,.9,u.x)*smoothstep(1.,.6,u.y); gl_FragColor=vec4(c,a*o); }' })); m.position.set(g.x, g.y + 3.4, g.z); m.rotation.y = g.ry; m.renderOrder = 4; scene.add(m); gateM[k] = m; }
/* chama da Candeia */
const ember = (() => { const g = new GeoB(); g.box(0, 0, 0, 1, 1.3, 1, '#ffffff', { bottom: true, grad: .9, ry: .78 }); g.box(0, .9, 0, .6, .8, .6, '#ffffff', { taper: .3, ry: .3 }); const m = new THREE.Mesh(g.build(), new THREE.MeshBasicMaterial({ color: '#3b4a4d', vertexColors: true, fog: false })); m.position.copy(W.candeia); scene.add(m); return m; })();

/* sombra redonda para o modo leve */
const blob = new THREE.InstancedMesh(new THREE.CircleGeometry(1, 14).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: '#14282c', transparent: true, opacity: .3, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -3, polygonOffsetUnits: -3 }), 40); blob.frustumCulled = false; blob.count = 0; blob.renderOrder = 2; scene.add(blob); const bM = new THREE.Matrix4();
function blobs() { if (settings.gfx > 0) { blob.count = 0; return; } let n = 0; const put = (x, y, z, r) => { if (n < 40) { bM.makeScale(r, 1, r); bM.setPosition(x, y + .06, z); blob.setMatrixAt(n++, bM); } }; const P = G.player.pos; if (scr === 'jogo') put(P.x, Math.min(P.y, groundAt(P.x, P.z, P.y)), P.z, .5); for (const e of G.enemies.list) if (!e.hidden) put(e.pos.x, e.air ? heightAt(e.pos.x, e.pos.z) : e.pos.y, e.pos.z, e.r * 1.15); for (const k of G.npcs) if (k.rig.mesh.visible) put(k.x, k.y, k.z, .5); blob.count = n; blob.instanceMatrix.needsUpdate = true; }

const ui = new UI(G); G.ui = ui;
bindMouse(cv); bindTouch(document.body, document.getElementById('joy'), document.getElementById('knob'));
/* qualidade */
let prMax = 1.5, dyn = 1; G.gfx = q => { const s = [0, 1024, 2048][q]; renderer.shadowMap.enabled = q > 0; sun.castShadow = q > 0; if (s && sun.shadow.mapSize.x !== s) { sun.shadow.mapSize.set(s, s); if (sun.shadow.map) { sun.shadow.map.dispose(); sun.shadow.map = null; } } prMax = [1, 1.4, 2][q]; setGrass([240, 700, 1400][q]); clouds.visible = q > 0; scene.traverse(o => { if (o.material) { const m = o.material; m.needsUpdate = true; } }); dyn = 1; resize(); };
function resize() { const w = innerWidth, h = innerHeight; renderer.setPixelRatio(Math.min(devicePixelRatio || 1, prMax) * dyn); renderer.setSize(w, h, false); cam.aspect = w / h; cam.fov = w / h > 1.9 ? 54 : w / h < 1 ? 74 : 58; cam.updateProjectionMatrix(); ui.rs(); }
addEventListener('resize', resize); setGrass(700); ui.apply(); resize();

/* ambiente: hora do dia, região e Candeia */
const K = [ // hora, topo, horizonte, sol, força do sol, luz do céu, chão, força
  [0, '#16283f', '#38586b', '#8fb4e0', .75, '#7f9fc0', '#40504c', 1.0], [.2, '#2b4560', '#6f8f98', '#b9c4e0', .7, '#8fb0c4', '#525a50', 1.1], [.27, '#5d8ca3', '#e0b48c', '#ffc48a', 1.9, '#c9c8c0', '#7a6a50', 1.4], [.36, '#4f97b0', '#a9cdcb', '#fff0cf', 3, '#cfe9ea', '#7f785c', 1.75], [.62, '#4d94ae', '#a6cbca', '#fff0d2', 3, '#cfe9ea', '#7f785c', 1.75], [.74, '#5b7f9c', '#eab07c', '#ffb06a', 2.2, '#d9c4ae', '#786348', 1.45], [.82, '#2c4460', '#7a8792', '#c0b4d8', .8, '#94a8c4', '#4c5450', 1.1], [1, '#16283f', '#38586b', '#8fb4e0', .75, '#7f9fc0', '#40504c', 1.0]];
const REG = { campos: ['#9fc9c6', 0], bosque: ['#d8b98a', .42], pedreira: ['#d3bd98', .4], brejo: ['#8fa88a', .5], neve: ['#dcebf0', .55] }; const regC = new THREE.Color('#9fc9c6'); let regW = 0, fogK = 0, night = 0; const cA = new THREE.Color(), cB = new THREE.Color(), hor = new THREE.Color(), tmpV = new THREE.Vector3();
function env(dt, px, pz) {
  const s = G.s; const t = s.day; let i = 0; while (i < K.length - 2 && K[i + 1][0] <= t) i++; const a = K[i], b = K[i + 1], f = (t - a[0]) / (b[0] - a[0]); const mix = (o, n) => o.copy(C(a[n])).lerp(C(b[n]), f);
  night = 1 - smooth(.2, .32, t) * (1 - smooth(.7, .82, t)); const r = regionBase(px, pz), R = REG[r]; regC.lerp(C(R[0]), 1 - Math.exp(-dt * .8)); regW = damp(regW, R[1], .8, dt); const lit = s.candeia; fogK = damp(fogK, lit, .5, dt);
  mix(skyU.top.value, 1); mix(hor, 2); cA.copy(regC).multiplyScalar(lerp(1, .32, night)); hor.lerp(cA, .35 + regW * .5); skyU.hor.value.copy(hor); skyU.nt.value = night; scene.fog.color.copy(hor); const nr = [10, 22, 40], fr = [88, 140, 225], q = clamp(fogK, 0, 2), z = Math.min(1, q | 0), u = q - z; scene.fog.near = lerp(nr[z], nr[z + 1], u) * (r === 'brejo' ? .6 : 1); scene.fog.far = lerp(fr[z], fr[z + 1], u) * (r === 'brejo' ? .82 : 1) * (settings.gfx === 0 ? .85 : 1); cam.far = 330; 
  mix(sun.color, 3); skyU.sc.value.copy(sun.color); sun.intensity = lerp(a[4], b[4], f); mix(hemi.color, 5); mix(hemi.groundColor, 6); hemi.intensity = lerp(a[7], b[7], f) * (1 + regW * .1);
  const day = clamp01((t - .22) / .6), ang = night > .9 ? 1.1 : lerp(.35, Math.PI - .35, day); tmpV.set(-Math.cos(ang) * .8, Math.sin(ang) * .9 + .25, .5).normalize(); skyU.sd.value.copy(tmpV); const tx = SB * 2 / 1024, sx = Math.round(px / tx / 4) * tx * 4, sz = Math.round(pz / tx / 4) * tx * 4, sy = heightAt(px, pz); sun.target.position.set(sx, sy, sz); sun.position.set(sx + tmpV.x * 65, sy + tmpV.y * 65, sz + tmpV.z * 65); sun.target.updateMatrixWorld();
  waterU.fogC.value.copy(hor); waterU.fogN.value = scene.fog.near; waterU.fogF.value = scene.fog.far; waterU.light.value = lerp(1, .42, night); W.glowMat.color.setScalar(lerp(.82, 1.35, night)); clouds.material.color.copy(hor).lerp(C('#ffffff'), .5 * (1 - night * .8)); clouds.material.opacity = .5 * (1 - night * .5) * (.35 + .65 * clamp01(fogK + .3)); clouds.rotation.y += dt * .004; renderer.setClearColor(hor);
  // só as duas luzes de fogo mais próximas acendem de verdade
  let n0 = null, n1 = null, d0 = 1e9, d1 = 1e9; const cons = (v, on) => { if (!on) return; const d = (v.x - px) ** 2 + (v.z - pz) ** 2; if (d < d0) { n1 = n0; d1 = d0; n0 = v; d0 = d; } else if (d < d1) { n1 = v; d1 = d; } }; for (const f of W.fires) cons(f, !f.id || s.fires[f.id]); if (night > .15) for (const l of W.lamps) cons(l, 1);
  [n0, n1].forEach((n, k) => { const l = pts[k]; if (!n || (k ? d1 : d0) > 1500) { l.intensity = 0; return; } const fire = n.id !== undefined; l.position.set(n.x, n.y + (fire ? 1.1 : 0), n.z); l.intensity = (fire ? 16 : 11) * (.25 + night * .9) * (1 + Math.sin(time * 11 + k * 2) * .06 + Math.sin(time * 17.3) * .05); });
}
const EM = [new THREE.Color('#3b4a4d'), new THREE.Color('#ff9a3c'), new THREE.Color('#ffe9b8')], EB = new THREE.Color('#9fe6ff');
let time = 0, last = 0, regionK = null, regT = 0, saveT = 0, gwT = 0, scr = 'load', fAcc = 0, fN = 0; const setScr = s => { scr = s; document.body.dataset.scr = s; }; const visF = new THREE.Vector3();
function ambient(dt) {
  windU.value = time; waterU.t.value = time; const P = scr === 'jogo' ? G.player.pos : cam.position;
  for (const f of W.fires) { if (f.id && !G.s.fires[f.id]) continue; const d = Math.hypot(f.x - P.x, f.z - P.z); if (d > 60) continue; if (Math.random() < dt * 26) { const a = Math.random() * TAU, r = Math.random() * .3; fx.part(f.x + Math.cos(a) * r, f.y + .35, f.z + Math.sin(a) * r, { c: ['#ffcf5a', '#ff9a3c', '#ff6a2a', '#fff1b8'][(Math.random() * 4) | 0], s: .2 + Math.random() * .24, vy: 1.6 + Math.random() * 1.6, g: -1, life: .5 + Math.random() * .4, w: 4 }); } }
  if (Math.random() < dt * 5) { const r = regionBase(P.x, P.z), a = Math.random() * TAU, d = 4 + Math.random() * 16, x = P.x + Math.cos(a) * d, z = P.z + Math.sin(a) * d, y = heightAt(x, z); if (r === 'bosque') fx.part(x, y + 5, z, { c: ['#d99636', '#e4aa49', '#b96a2b'][(Math.random() * 3) | 0], s: .15, vx: .8, vy: -.4, g: .3, life: 4, w: 2, floor: y + .05 }); if (r === 'neve') for (let i = 0; i < 4; i++) fx.part(x + Math.random() * 6, y + 6, z + Math.random() * 6, { c: '#ffffff', s: .09, vx: 1.2, vy: -1.4, g: .1, life: 4, w: 1, floor: y }); if (r === 'brejo' && night > .3) fx.part(x, y + 1, z, { c: '#d6ff8a', s: .08, vx: Math.random() - .5, vy: .3, g: 0, life: 3, w: 1 }); if (r === 'campos' && night < .5) fx.part(x, y + 1.4, z, { c: '#f4f7e8', s: .06, vx: .7, vy: .1, g: 0, life: 3.4, w: 1 }); }
  const lit = G.s.candeia; ember.rotation.y += dt * .7; ember.position.y = W.candeia.y - .35 + Math.sin(time * 1.4) * .12; ember.scale.setScalar(lit ? 1 + Math.sin(time * 9) * .04 : .7); cA.copy(EM[lit]); if (lit === 2) cA.lerp(EB, .5 + .5 * Math.sin(time * 1.2)); ember.material.color.lerp(cA, 1 - Math.exp(-dt * 2)); if (lit && Math.random() < dt * 16) fx.part(W.candeia.x + (Math.random() - .5) * .8, W.candeia.y + .2, W.candeia.z + (Math.random() - .5) * .8, { c: lit === 2 && Math.random() < .5 ? '#9fe6ff' : '#ffc65a', s: .16, vy: 1.4, g: -.8, life: .9 });
  for (const c of chestM) { const o = G.s.chests[c.c.id]; c.a = damp(c.a, o ? 1 : 0, 6, dt); c.L.rotation.x = -c.a * 1.9; } for (const k in gateM) { const m = gateM[k]; m.material.uniforms.o.value = damp(m.material.uniforms.o.value, W.gates[k].col.on ? 1 : 0, 3, dt); m.visible = m.material.uniforms.o.value > .02; }
  for (const n of W.nodes) if (n.wob > 0) { n.wob = Math.max(0, n.wob - dt * 3.4); if (n.alive) W.setInst(n, 1, Math.sin(n.wob * 22) * .07 * n.wob); }
  for (const n of G.npcs) { const d = Math.hypot(n.x - P.x, n.z - P.z); n.rig.mesh.visible = d < 60; if (d > 60) continue; const near = scr === 'jogo' && d < 6; n.yaw = dampA(n.yaw, near ? Math.atan2(P.x - n.x, P.z - n.z) : n.ry, 4, dt); n.rig.mesh.rotation.y = n.yaw; poseHuman(n.rig, { fwd: 0, side: 0, ground: 1, vy: 0, talk: G.talking === n.id, sit: n.id === 'ze' }, dt); if (n.id === 'tiao' && !near) { const k = Math.sin(time * 3.2); n.rig.r('aR', -70 - k * 40); n.rig.r('fR', -40); } if (n.id === 'nilo') n.rig.r('to', Math.sin(time * 30) * 1.4); n.rig.finish(10, dt); }
  updateGrass(P.x, P.z); blobs();
}
function tick(dt) { // um passo do jogo
  if (G.slowT > 0) { G.slowT -= dt; dt *= G.slowK; } time += dt; const P = G.player;
  if (scr === 'jogo') {
    if (ui.scr) { ui.input(); if (ui.scr && ui.scr !== 'dlg') { ui.tick(0, cam); return; } }
    else if (!G.cine && P.st !== 'morto') { if (I.hit.menu) { ui.menu(ui.tab === 'mapa' ? 'mochila' : ui.tab || 'mochila'); play('ui'); } else if (I.hit.map) { ui.menu('mapa'); play('ui'); } }
    G.s.time += dt; G.s.day = (G.s.day + dt / 900) % 1; const p = ui.scr ? null : G.prompt; G.promptJump = I.dev === 'pad' && p && p.t !== 'fechado' ? 1 : 0;
    if (p && (I.hit.use || (G.promptJump && I.hit.jump))) { I.hit.jump = false; G.use(p); }
    if (ui.scr) { I.mx = I.my = I.lx = I.ly = 0; I.hit = {}; I.down = {}; }
    P.update(dt); if (!ui.scr) { G.enemies.update(dt); G.bossTick(); } P.camera(cam, dt, time);
    G.prompt = ui.scr ? null : G.findPrompt(); ui.prompt(G.prompt); if (G.prompt && G.prompt.t === 'npc') ui.tip('falar', I.dev === 'touch' ? 'Toque no botão que apareceu para falar.' : 'Aperte o botão indicado para falar.');
    if ((regT -= dt) < 0) { regT = .4; G.regrow(); G.reveal(); const r = regionAt(P.pos.x, P.pos.z); if (r !== regionK) { regionK = r; Snd.mode = r; if (!G.boss && !G.cine && !G.enemies.threat(P.pos, 10)) { const first = !G.s.seen[r]; G.s.seen[r] = 1; if (first || time - (G.lastReg || -99) > 25) { ui.region(REGIONS[r].nome, REGIONS[r].sub); G.lastReg = time; } } } Snd.combat = G.boss || G.enemies.threat(P.pos, 16) ? 1 : 0; hints(P); ui.lvl(); }
    if ((saveT += dt) > 25) { saveT = 0; if (!Snd.combat) G.save(); } if (G.cine) ceremony(dt); ui.tick(dt, cam);
  } else if (scr === 'titulo') { ui.input(); if (!G.s.shot) { const a = time * .035 + 2.5; cam.position.set(Math.sin(a) * 19, 8.4 + Math.sin(time * .1) * .8, Math.cos(a) * 19); cam.lookAt(Math.cos(a) * -4, 6.3, Math.sin(a) * 4); } }
  ambient(dt); fx.tickFx(dt, P.pos, time); const q = scr === 'jogo' && !G.cine ? P.pos : cam.position; env(dt, scr === 'titulo' ? 0 : q.x, scr === 'titulo' ? 0 : q.z); sky.position.copy(cam.position); clouds.position.set(cam.position.x * .8, 0, cam.position.z * .8);
}
function hints(P) { // dicas curtas, uma vez cada
  if (G.s.time > 2.5) ui.tip('andar', I.dev === 'touch' ? 'Arraste à esquerda para andar e à direita para girar a câmera.' : I.dev === 'pad' ? 'Analógico esquerdo anda. Aperte L3 para correr.' : 'W A S D anda, Shift corre, o mouse gira a câmera.'); const t = G.enemies.nearestThreat(P.pos, 12); if (t && !t.c.fixed) ui.tip('luta', 'Brilho amarelo: aperte o bloqueio na hora. Brilho vermelho: esquive.'); else if (P.nodeNear()) ui.tip('coleta', 'Ataque perto de árvore ou rocha para coletar.');
}
function ceremony(dt) { // acender a Candeia
  const c = G.ceremony; if (!c) return; if (!c.t) { document.body.classList.add('cine'); play('porta'); } c.t += dt; const a = c.t * .16 + 2.4, r = 15 - Math.min(4, c.t); cam.position.set(Math.sin(a) * r, 5.4 + c.t * .9, Math.cos(a) * r); cam.lookAt(0, 7 + c.t * .15, 0); if (c.t < 2.4 && Math.random() < .5) { const b = Math.random() * TAU; fx.part(Math.cos(b) * 5, 4, Math.sin(b) * 5, { c: c.n === 2 ? '#9fe6ff' : '#ffb43c', s: .16, vx: -Math.cos(b) * 2.2, vz: -Math.sin(b) * 2.2, vy: 3, g: 0, life: 1.6 }); }
  if (c.t > 2.4 && !c.lit) { c.lit = 1; G.s.candeia = c.n; play('candeia'); fx.burst(0, W.candeia.y, 0, 90, { c: c.n === 2 ? ['#9fe6ff', '#ffffff', '#ffc65a'] : ['#ffc65a', '#ff8a3c', '#fff3c4'], sp: 13, up: 9, g: 4, s: .3, life: 1.8 }); fx.FX.shake = .5; if (c.n === 2) G.s.day = .34; }
  if (c.t > 7.5) { document.body.classList.remove('cine'); G.cine = 0; G.ceremony = null; G.save(); ui.region(c.n === 1 ? 'A névoa recuou' : 'Brumal acordou', c.n === 1 ? 'Metade da Candeia voltou a arder' : 'Obrigado por jogar. A ilha continua aberta.'); }
}
function start(load) { unlock(); ui.fade(() => { ui.close(); G.start(load); setScr('jogo'); regionK = null; G.lastReg = -99; fogK = G.s.candeia; G.save(); }); }
ui.toTitle = () => { ui.close(); ui.e.toasts.innerHTML = ''; setScr('titulo'); G.boss = null; ui.boss(null); for (const e of [...G.enemies.list]) G.enemies.remove(e); G.player.rig.mesh.visible = false; const s = Game.has(); G.s.candeia = s ? s.candeia : 0; G.s.day = s ? s.day : .37; ui.title(start); };
let paused = false; const pause = v => { paused = v; suspend(v); if (v && scr === 'jogo') { G.save(); saveCfg(); if (!ui.scr && !G.cine && G.player.st !== 'morto') ui.menu('mochila'); } last = 0; };
document.addEventListener('visibilitychange', () => pause(document.hidden)); window.brumalPause = pause; window.brumalBack = () => { if (scr !== 'jogo') return ui.scr === 'menu' && ui.onBack ? (ui.onBack(), true) : false; if (ui.scr) { if (ui.onBack) ui.onBack(); } else if (!G.cine) ui.menu('mochila'); return true; };
addEventListener('pointerdown', unlock); addEventListener('touchend', unlock); addEventListener('keydown', unlock); addEventListener('pagehide', () => { if (scr === 'jogo') G.save(); });
function frame(now) {
  if (!window.__stop) requestAnimationFrame(frame); if (paused) return; const raw = last ? (now - last) / 1000 : .016; last = now; const dt = Math.min(raw, .05); pollInput(dt); tick(dt); renderer.render(scene, cam); tickMusic();
  // resolução se ajusta sozinha se o aparelho engasgar
  if (raw < .2) { fAcc += raw; if (++fN >= 90) { const f = fAcc / fN; fAcc = fN = 0; if (scr === 'jogo' && !ui.scr) { if (f > .027 && dyn > .55) { dyn = Math.max(.55, dyn - .12); resize(); } else if (f < .0175 && dyn < 1) { dyn = Math.min(1, dyn + .06); resize(); } } } }
}
setDev(matchMedia('(pointer:coarse)').matches ? 'touch' : 'kb'); document.body.dataset.dev = I.dev;
setTimeout(() => { setScr('titulo'); ui.toTitle(); if (!__DEBUG__ || !window.__noloop) requestAnimationFrame(frame); }, 60);
if (__DEBUG__) window.B = { pose: { poseHuman, CLIPS }, G, ui, I, press, setDev, W, cam, scene, renderer, fx, THREE, PLACES, step: (n = 1, dt = 1 / 60) => { for (let i = 0; i < n; i++) { pollInput(dt); tick(dt); } }, draw: () => renderer.render(scene, cam), start, heightAt, setScr, regionBase, tick, colliders, Game, _S, unlock, tickMusic, env, info: () => renderer.info.render };
