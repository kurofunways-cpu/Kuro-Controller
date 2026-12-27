import { boot } from './run.mjs'; const p = await boot({ w: 1500, h: 900 });
await p.start(); await p.evaluate(() => { B.step(20); document.querySelector('#hud').style.display = document.querySelector('#touch').style.display = 'none'; });
// grade: cada quadro recorta o personagem
const cells = [['corte1', .2], ['corte1', 1], ['corte1', 1.4], ['corte1', 1.8], ['corte2', 1], ['corte2', 1.4], ['corte2', 1.8], ['giro', 1], ['giro', 1.5], ['giro', 1.9], ['esmagar', 1], ['esmagar', 1.4], ['esmagar', 1.8], ['estocada', 1], ['estocada', 1.6], ['minerar', 1], ['minerar', 1.7], ['cortarArvore', 1], ['cortarArvore', 1.7], ['beber', 1.5], ['livre'], ['correr', 0], ['correr', .25], ['guarda'], ['bloqueio'], ['tonto'], ['morto'], ['pular']];
await p.evaluate((cells) => {
  const { THREE, scene, renderer, G } = B; const P = G.player; const sc = new THREE.Scene(); sc.background = new THREE.Color('#9fc4c4'); sc.add(new THREE.HemisphereLight('#fff', '#887', 2)); const d = new THREE.DirectionalLight('#fff', 2.4); d.position.set(3, 6, 5); sc.add(d); sc.add(P.rig.mesh);
  const out = document.createElement('canvas'); out.width = 1500; out.height = 900; const x = out.getContext('2d'); const cam = new THREE.PerspectiveCamera(32, 1, .1, 50); renderer.setSize(214, 225, false); renderer.setPixelRatio(1); renderer.shadowMap.enabled = false;
  window.__cells = { cells, sc, cam, out, x, i: 0 };
}, cells);
await p.evaluate(async () => {
  const { sc, cam, out, x, cells } = window.__cells; const { G, renderer } = B; const P = G.player, R = P.rig; const mod = B.pose;
  for (let i = 0; i < cells.length; i++) { const [c, ph] = cells[i]; R.cur.fill(0); for (let k = 0; k < R.n; k++) for (let q = 6; q < 9; q++) R.cur[k * 9 + q] = 1; for (let f = 0; f < 40; f++) { const st = { fwd: c === 'correr' ? 8 : 0, side: 0, run: c === 'correr', ground: c !== 'pular', vy: 5, guard: c === 'guarda' || c === 'bloqueio', block: c === 'bloqueio', stun: c === 'tonto', dead: c === 'morto', armed: 1 }; if (c === 'correr') R.phase = ph * 6.28; mod.poseHuman(R, st, 0.0001); if (mod.CLIPS[c]) R.play(mod.CLIPS[c], ph); R.finish(20, .05); } R.mesh.position.set(0, 0, 0); R.mesh.rotation.y = 0; R.mesh.visible = true;
    cam.position.set(2.6, 1.9, 4.4); cam.lookAt(0, .95, .3); cam.aspect = 214 / 225; cam.updateProjectionMatrix(); renderer.render(sc, cam); const X = (i % 7) * 214, Y = Math.floor(i / 7) * 225; x.drawImage(renderer.domElement, X, Y); x.fillStyle = '#123'; x.font = '15px sans-serif'; x.fillText(c + ' ' + (ph ?? ''), X + 6, Y + 16); }
  out.style.cssText = 'position:fixed;inset:0;z-index:99'; document.body.appendChild(out);
});
await p.screenshot({ path: 'shots/poses.png' }); await p.done();
