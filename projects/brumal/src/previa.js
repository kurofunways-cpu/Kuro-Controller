// Vitrine 3D dos menus: desenha no mesmo WebGL do jogo e copia para uma tela 2D.
import { NOVO, ar } from './estilo.js';
import { jeito } from './jeitos.js';
import * as THREE from 'three';
import { damp, rand } from './util.js';
import { human, poseHuman, weaponMesh, CLIPS } from './rig.js';
import { criar, posar, altura } from './enemies.js';
import { ENEMIES, ITEMS } from './data.js';
import { MOV } from './golpes.js';
const L_ = p => (p.mov ? p.mov.combo.length : 0);
// luz de estúdio: o retrato sai igual de dia, de noite ou numa caverna
const EST = NOVO ? { hor: new THREE.Color(.2, .165, .12), topo: new THREE.Color(.07, .08, .1), chao: new THREE.Color(.05, .042, .032), solC: new THREE.Color(.62, .5, .34), sol: new THREE.Vector3(3, 6, 5).normalize() } : null;
function estudio() { const g = {}; for (const k in EST) { g[k] = ar[k].value.clone(); ar[k].value.copy(EST[k]); } return () => { for (const k in g) ar[k].value.copy(g[k]); }; }
export class Previa {
  constructor(renderer) {
    this.R = renderer; this.sc = new THREE.Scene(); this.sc.add(new THREE.HemisphereLight('#f4fbff', '#6d6a55', NOVO ? 1.25 : 2.3)); const d = new THREE.DirectionalLight('#fff0d0', NOVO ? 2.9 : 2.7); d.position.set(3, 6, 5); this.sc.add(d); const c = new THREE.DirectionalLight(NOVO ? '#ffb070' : '#8fd0e0', NOVO ? 1.6 : 1.3); c.position.set(-4, 3, -5); this.sc.add(c);
    this.cam = new THREE.PerspectiveCamera(30, 1, .1, 200); this.chao = new THREE.Mesh(new THREE.CylinderGeometry(1, 1.08, .12, 28), new THREE.MeshLambertMaterial({ color: NOVO ? '#3a342a' : '#416067' })); this.chao.position.y = -.07; this.sc.add(this.chao); this.preto = new THREE.MeshBasicMaterial({ color: NOVO ? '#51442f' : '#0f1c20' }); this.th = new Map(); this.fila = []; this.cv = null; this.key = null; this.rig = null; this.yaw = .5; this.gi = 0; this.t = 0;
  }
  solta() { if (this.rig) { this.sc.remove(this.rig.mesh); this.rig.dispose(); this.rig = null; } this.arma = null; }
  fecha() { this.cv = null; this.key = null; this.fila = []; this.solta(); }
  // tela grande: criatura (id) ou herói vestido (look, arma)
  mostra(cv, o) {
    if (cv !== this.cv) { this.cv = cv; cv.onpointerdown = e => { this.drag = e.clientX; cv.setPointerCapture(e.pointerId); }; cv.onpointermove = e => { if (this.drag !== undefined) { this.yaw += (e.clientX - this.drag) * .012; this.drag = e.clientX; this.gi = 2.5; } }; cv.onpointerup = cv.onpointercancel = () => { this.drag = undefined; }; }
    if (o.key === this.key) return; const mesmo = this.o && !o.id && !this.o.id && this.rig; this.key = o.key; this.o = o; const rt = this.rig ? this.rig.phase : 0; this.solta(); if (o.id) { this.rig = criar(o.id, 0, {}); this.pose = posar(o.id); this.fic = ENEMIES[o.id]; } else { this.rig = human(o.look); this.pose = poseHuman; this.fic = null; if (o.arma) { const w = ITEMS[o.arma]; const m = weaponMesh(w.tipo, w.pal); this.rig.hold(m); if (/duplas|punho/.test(w.tipo) || o.arma === 'adaga_gemeas') this.rig.bones[this.rig.ix.hL].add(m.clone()); this.tipo = w.tipo; this.mov = MOV[o.arma]; } }
    this.sc.add(this.rig.mesh); this.t = 0; this.atk = null; this.prox = o.golpe ? .5 : 2.6; if (!mesmo) { this.yaw = .5; this.gi = 0; } this.mede(this.rig); for (let i = 0; i < 8; i++) this.passo(1 / 30);
  }
  mede(r) { const h = altura(r), g = r.mesh.geometry.boundingBox, s = r.scale; this.h = h; this.larg = Math.max(g.max.x, -g.min.x, g.max.z * .8, -g.min.z * .8) * s; }
  passo(dt) {
    const r = this.rig; if (!r) return; this.t += dt; if (this.drag === undefined) { this.gi -= dt; if (this.gi < 0) this.yaw += dt * .35; } if (this.pose) { const sP = { fwd: 0, side: 0, ground: 1, vy: 0, yaw: 0, armed: 1, hop: 0, bur: 0, fidget: 1, post: !this.fic && this.mov ? this.mov.p : null, guard: !this.fic && this.o.golpe }; this.pose(r, sP, dt); if (this.fic) jeito(r, this.o.id, sP, 1, this.atk ? 1 : 0); }
    if (!this.o.oculto) { this.prox -= dt; if (!this.atk && this.prox < 0) { let L; if (this.fic) L = this.fic.atk.map(a => a.c).filter(c => CLIPS[c]); else L = this.mov ? [...this.mov.combo.map(m => m.c), this.mov.esp.c] : ['corte1']; if (L.length && (this.fic || this.o.golpe)) { this.vez = ((this.vez ?? -1) + 1) % L.length; this.atk = { c: this.fic ? L[(Math.random() * L.length) | 0] : L[this.vez], p: 0 }; } else this.prox = 3; } if (this.atk) { const a = this.atk; a.p += dt * (a.p < 1 ? 2 : a.p < 2 ? 5 : 2.2); if (a.p >= 3) { this.atk = null; this.prox = this.fic ? rand(1.6, 3.4) : this.vez === L_(this) ? 1.4 : .04; } else r.play(CLIPS[a.c], a.p); } }
    r.finish(this.atk ? 26 : 14, dt);
  }
  olha(c, asp, h, l, yaw, fecho = 1) { const D = Math.max(h * 2.25, l * 2.1 / Math.min(1.3, asp) + l * .6, 1.5) * fecho + .4; c.aspect = asp; c.updateProjectionMatrix(); c.position.set(Math.sin(yaw) * D, h * .5 + D * .2, Math.cos(yaw) * D); c.lookAt(0, h * .47, 0); }
  // desenha num canto do WebGL e copia; roda antes do quadro principal
  copia(cv, fundo, sil) { const R = this.R, gl = R.domElement, pr = R.getPixelRatio(), W = Math.min(cv.width, gl.width), H = Math.min(cv.height, gl.height); const w = W / pr, h = H / pr, sh = R.shadowMap.enabled; R.shadowMap.enabled = false; R.setScissorTest(true); R.setViewport(0, 0, w, h); R.setScissor(0, 0, w, h); const cc = this.cc || (this.cc = new THREE.Color()); R.getClearColor(cc); R.setClearColor(fundo, 1); this.sc.overrideMaterial = sil ? this.preto : null; const ex = R.toneMappingExposure, volta = NOVO ? estudio() : null; if (NOVO) R.toneMappingExposure = 1.02; R.render(this.sc, this.cam); if (volta) volta(); R.toneMappingExposure = ex; this.sc.overrideMaterial = null; const x = cv.getContext('2d'); x.drawImage(gl, 0, gl.height - H, W, H, 0, 0, cv.width, cv.height); R.setClearColor(cc, 1); R.setScissorTest(false); const s = R.getSize(new THREE.Vector2()); R.setViewport(0, 0, s.x, s.y); R.shadowMap.enabled = sh; }
  quadro(dt) {
    let n = 3; while (n-- && this.fila.length) this.miniatura(this.fila.shift()); const cv = this.cv; if (!cv || !this.rig || !cv.isConnected) return; const r = Math.min(2, devicePixelRatio || 1), w = Math.round(cv.clientWidth * r), h = Math.round(cv.clientHeight * r); if (w < 8) return; if (cv.width !== w || cv.height !== h) { cv.width = w; cv.height = h; } this.passo(Math.min(dt, .05)); this.olha(this.cam, w / h, this.h, this.larg, this.yaw); const k = Math.max(.6, Math.min(this.larg * 1.1, this.h * .9)); this.chao.visible = !this.o.oculto; this.chao.scale.set(k, 1, k); this.copia(cv, NOVO ? '#211e19' : '#2a444b', this.o.oculto);
  }
  // miniaturas dos quadradinhos: ficam guardadas depois da primeira vez
  thumb(cv, o) { const c = this.th.get(o.key); if (c) { cv.width = c.width; cv.height = c.height; cv.getContext('2d').drawImage(c, 0, 0); } else this.fila.push({ cv, o }); }
  miniatura({ cv, o }) {
    if (!cv.isConnected) return; let c = this.th.get(o.key); if (!c) { c = document.createElement('canvas'); c.width = c.height = 104; let r, obj, h, l; if (o.arma) { const w = ITEMS[o.arma]; const m = weaponMesh(w.tipo, w.pal); obj = new THREE.Group(); obj.add(m); m.rotation.set(-.75, 0, 0); } else { r = o.id ? criar(o.id, 0, {}) : human(o.look); const p = o.id ? posar(o.id) : poseHuman; for (let i = 0; i < 6; i++) { if (p) p(r, { fwd: 0, side: 0, ground: 1, vy: 0, yaw: 0, armed: 1, hop: 0, bur: 0 }, .1); r.finish(30, .1); } obj = r.mesh; h = altura(r); const g = r.mesh.geometry.boundingBox; l = Math.max(g.max.x, -g.min.x, g.max.z * .7) * r.scale; }
      const vis = this.rig; if (vis) vis.mesh.visible = false; this.chao.visible = false; this.sc.add(obj); if (o.arma) { const b = new THREE.Box3().setFromObject(obj), s = b.getSize(new THREE.Vector3()), q = b.getCenter(new THREE.Vector3()), D = Math.max(s.x, s.y, s.z) * 1.9 + .2; this.cam.aspect = 1; this.cam.updateProjectionMatrix(); this.cam.position.set(q.x - D * .94, q.y + D * .12, q.z + D * .3); this.cam.lookAt(q); } else if (o.look) this.olha(this.cam, 1, o.look.robe ? 2.15 : 2.1, .5, .42, .82); else this.olha(this.cam, 1, h, l, .55, 1.02); this.copia(c, NOVO ? '#2a2620' : '#2f4a50', o.oculto); this.sc.remove(obj); if (vis) vis.mesh.visible = true; if (r) r.dispose(); this.th.set(o.key, c); }
    cv.width = c.width; cv.height = c.height; cv.getContext('2d').drawImage(c, 0, 0);
  }
}
